"""Score a qualified dv-031 replay with an input-only startup validity mask.

This module runs no simulator and cannot generate or modify candidates. It consumes
ordered four-state traces from the separately qualified capture/replay adapter.
Only points with at least one valid output contribute to the score denominator.
"""
import argparse
import hashlib
import json
import re
from pathlib import Path


def decode(bits, ports):
    if len(bits) != sum(p['width'] for p in ports) or re.fullmatch('[01xz]+', bits.lower()) is None:
        raise ValueError('Malformed four-state trace width or value')
    result = {}
    offset = 0
    for port in ports:
        result[port['name']] = bits[offset:offset + port['width']].lower()
        offset += port['width']
    return result


def trace(text):
    rows = []
    for line in text.splitlines():
        stamp, bits = line.split()
        stamp = int(stamp)
        if stamp < 0 or (rows and stamp < rows[-1][0]):
            raise ValueError('Trace timestamps must be nonnegative and ordered')
        rows.append((stamp, bits))
    return rows


def compare(inputs, actual, predictions, ports):
    ins = [p for p in ports if p['direction'] == 'In']
    outs = [p for p in ports if p['direction'] == 'Out']
    if {p['name'] for p in outs} != {'douta', 'doutb', 'rsta_busy', 'rstb_busy'}:
        raise ValueError('Not the dv-031 native output interface')
    if not inputs or not actual or len(actual) != len(predictions):
        raise ValueError('Missing input/output samples or unequal prediction count')
    decoded = [(stamp, decode(bits, ins)) for stamp, bits in inputs]
    idx = 0
    previous = {}
    edges = {'clka': 0, 'clkb': 0}
    valid_points = different_points = raw_different_points = 0
    per_port = {p['name']: {'valid_points': 0, 'different_points': 0} for p in outs}
    examples = []
    for (stamp, bits), (pred_stamp, pred_bits) in zip(actual, predictions):
        if stamp != pred_stamp:
            raise ValueError('Prediction timestamps differ from ordered actual samples')
        while idx < len(decoded) and decoded[idx][0] <= stamp:
            values = decoded[idx][1]
            for clock in edges:
                if previous.get(clock) == '0' and values[clock] == '1':
                    edges[clock] += 1
            previous = values
            idx += 1
        measured = decode(bits, outs)
        predicted = decode(pred_bits, outs)
        mask = {name: edges['clk' + ('a' if name in ['douta', 'rsta_busy'] else 'b')] > 12
                for name in measured}
        bad = [name for name in measured if measured[name] != predicted[name]]
        legal_bad = [name for name in bad if mask[name]]
        raw_different_points += bool(bad)
        valid_points += any(mask.values())
        different_points += bool(legal_bad)
        for name in measured:
            per_port[name]['valid_points'] += mask[name]
            per_port[name]['different_points'] += name in legal_bad
        if legal_bad and len(examples) < 8:
            examples.append({'time_ps': stamp, 'ports': legal_bad})
    return {
        'status': 'EVALUATED' if valid_points else 'NO_VALID_COMPARISON_POINTS',
        'different_points': different_points if valid_points else None,
        'total_points': valid_points if valid_points else None,
        'raw_sampled_points': len(actual),
        'raw_different_points': raw_different_points,
        'excluded_all_invalid_points': len(actual) - valid_points,
        'per_port': per_port,
        'examples': examples,
        'comparison_policy': 'Four-state equality; ordered samples including equal timestamps; each output valid only after its own clock has >12 rising edges; later user reset does not clear edge counts.'
    }


def score(task_json, inputs, actual, prediction_log):
    ports = json.loads(Path(task_json).read_text())['model_interface']['ports']
    log = Path(prediction_log).read_text()
    if not re.search(r'^D_REPLAY_COMPLETE\s*$', log, re.M):
        raise ValueError('Prediction replay did not complete normally')
    predictions = [(int(t), bits) for t, bits in re.findall(r'^D_OUT (\d+) ([01xz]+)$', log, re.M | re.I)]
    result = compare(trace(Path(inputs).read_text()), trace(Path(actual).read_text()), predictions, ports)
    result['inputs'] = {str(Path(p).resolve()): hashlib.sha256(Path(p).read_bytes()).hexdigest()
                        for p in [task_json, inputs, actual, prediction_log]}
    return result


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    for name in ['task-json', 'inputs', 'actual', 'prediction-log', 'output']:
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    result = score(args.task_json, args.inputs, args.actual, args.prediction_log)
    with args.output.open('x') as handle:
        json.dump(result, handle, indent=2)
        handle.write('\n')
