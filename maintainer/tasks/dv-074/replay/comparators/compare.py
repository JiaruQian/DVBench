import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
from ordered_compare import compare
def predictions(path):
    text = path.read_text()
    if 'D_REPLAY_COMPLETED' not in text or '$finish' not in text:
        raise ValueError('Model replay did not complete')
    return [(int(t), b.lower()) for t, b in re.findall(r'^D_PRED (\d+) ([01xXzZ]+)$', text, re.M)]

def score(bundle, events, predicted):
    samples = [(tm, bits) for kind, tm, bits in events if kind == 'O']
    if len(predicted) != len(samples) or any(a[0] != b[0] for a, b in zip(samples, predicted)):
        raise ValueError('Prediction count/order does not match fixed samples')
    width = sum(p['width'] for p in bundle['output_ports'])
    if any(len(bits) != width for _, bits in predicted):
        raise ValueError('Prediction width does not match native interface')
    rows = list(compare(bundle['task_id'], events, predicted, bundle['input_ports'], bundle['output_ports']))
    if not rows:
        raise ValueError('No native comparison samples')
    last = rows[-1]
    return dict(status='EVALUATED', different_points=sum(r['different'] for r in rows),
                total_points=len(rows), compared_bits=last['bits_checked'],
                valid_samples=last['valid_samples'], examples=last['examples'],
                mask_controls=last['controls'])
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
with gzip.open(execution / 'simulation-console.log.gz', 'rb') as compressed, (execution / 'simulation-console.log').open('wb') as plain:
    shutil.copyfileobj(compressed, plain)
result = score(load(trusted / 'layout.json'), load(trusted / 'events.json'), predictions(execution / 'simulation-console.log'))
print(json.dumps(result))
