"""Private dv-056 D comparator. Masks come from input/trusted history only."""
from bisect import bisect_right


def offsets(ports):
    result, width = {}, 0
    for port in ports:
        result[port['name']] = slice(width, width + port['width'])
        width += port['width']
    return result, width


def sample_windows(history, trusted):
    inputs, _ = offsets(history['input_ports'])
    outputs, width = offsets(history['output_ports'])
    times = [row[0] for row in history['inputs']]
    if times != sorted(times) or len(set(times)) != len(times):
        raise ValueError('Input history must have unique ordered timestamps')
    for stamp, actual in history['outputs']:
        index = bisect_right(times, stamp) - 1
        if index < 0:
            raise ValueError('Sample precedes input history')
        oracle = trusted.get(stamp)
        if oracle is None or len(oracle) != width or len(actual) != width:
            raise ValueError('Missing or malformed trusted sample')
        reset = history['inputs'][index][1][inputs['rst_n']] == '0'
        valid = oracle[outputs['dec_done']] == '1'
        yield stamp, actual, reset, valid, outputs, width


def compare(history, candidate, trusted):
    bad, first, bits, reset_count, valid_count = 0, None, 0, 0, 0
    for stamp, actual, reset, valid, ports, width in sample_windows(history, trusted):
        reset_count += reset
        valid_count += valid
        pred = candidate.get(stamp)
        enabled = [s for name, s in ports.items()
                   if name not in ('R_out', 'G_out', 'B_out') or reset or valid]
        bits += sum(s.stop - s.start for s in enabled)
        mismatch = (pred is None or len(pred) != width or
                    any(pred[s] != actual[s] for s in enabled))
        if mismatch:
            bad += 1
            if first is None:
                first = dict(time_ps=stamp, actual=actual, predicted=pred)
    return dict(status='EVALUATED', different_points=bad,
                total_points=len(history['outputs']), compared_bits=bits,
                reset_samples=reset_count, valid_samples=valid_count,
                first_mismatch=first,
                validity_source='rst_n input history and independent trusted dec_done; never candidate outputs')
