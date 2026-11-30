"""Private reviewed D adapter; never lets candidate outputs define validity."""
import re


def predictions(path):
    values = {}
    text = path.read_text()
    if 'D_REPLAY_COMPLETE' not in text or '$finish' not in text:
        raise ValueError('Incomplete model simulation')
    for line in text.splitlines():
        match = re.fullmatch(r'D_OUT\s+(\d+)\s+([01xXzZ]+)', line.strip())
        if match:
            stamp = int(match[1])
            if stamp in values:
                raise ValueError('Duplicate model sample time')
            values[stamp] = match[2].lower()
    return values


def compare(task_id, history, candidate, trusted):
    if task_id not in ['dv-091', 'dv-092', 'dv-093', 'dv-094', 'dv-095']:
        raise ValueError('Unqualified task')
    offsets, width = {}, 0
    for port in history['output_ports']:
        offsets[port['name']] = (width, width + port['width'])
        width += port['width']
    rules = {'m_axis_c_tdata': 'm_axis_c_tvalid', 's_axil_rdata': 's_axil_rvalid'} if task_id == 'dv-095' else {}
    bad, raw, compared_bits = [], 0, 0
    for stamp, actual in history['outputs']:
        actual = actual.lower()
        oracle = trusted.get(stamp)
        pred = candidate.get(stamp)
        if len(actual) != width or oracle is None or len(oracle) != width:
            raise ValueError('Invalid trusted sample shape')
        mask = [True] * width
        for data, valid in rules.items():
            lo, hi = offsets[valid]
            flag, ref_flag = actual[lo:hi], oracle[lo:hi]
            if flag not in ['0', '1'] or ref_flag != flag:
                raise ValueError('Golden validity unknown or disagrees with independent reference')
            if flag == '0':
                lo, hi = offsets[data]
                mask[lo:hi] = [False] * (hi - lo)
        compared_bits += sum(mask)
        raw += actual != pred
        if pred is None or len(pred) != width or any(enabled and a != b for a, b, enabled in zip(actual, pred, mask)):
            bad.append(stamp)
    return dict(status='EVALUATED', different_points=len(bad), total_points=len(history['outputs']),
                compared_bits=compared_bits, raw_different_points=raw, first_mismatch_time=bad[0] if bad else None,
                validity_source='Golden valid flags independently cross-checked against reference; candidate never masks itself',
                four_state_comparison='Exact 0/1/x/z for all enabled output bits')
