import gzip,hashlib,json,re,sys
from pathlib import Path
def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()
def compare(golden, model):
    actual = (golden / 'variant0.outputs').read_text().splitlines()
    expected = (model / 'variant0.outputs').read_text().splitlines()
    differences = [dict(sample=index, golden=left, model=right)
                   for index, (left, right) in enumerate(zip(actual, expected))
                   if left != right or re.search('[xz]', right, re.I)]
    return dict(status='PASS' if len(actual) == len(expected) and not differences else 'FAIL',
                different_sampling_points=len(differences), golden_sampling_points=len(actual),
                model_sampling_points=len(expected), first_differences=differences[:12],
                golden_sha256=digest(golden / 'variant0.outputs'), model_sha256=digest(model / 'variant0.outputs'),
                comparison_point='stable full native-output observation under the public validity mask')
request = json.loads(Path(sys.argv[1]).read_text())
trusted = Path(request['trusted'])
execution = Path(request['execution'])
with gzip.open(execution / 'simulation-console.log.gz', 'rt') as stream:
    log = stream.read()
if 'DVBENCH_REPLAY_COMPLETED' not in log or '$finish' not in log:
    raise ValueError('Replay incomplete')
metadata = json.loads((trusted / 'metadata.json').read_text())
result = compare(trusted, execution / 'build')
if result['golden_sampling_points'] != result['model_sampling_points']:
    raise ValueError('Replay length mismatch')
result['total_points'] = result['golden_sampling_points']
result.update(status='EVALUATED', different_points=result['different_sampling_points'])
print(json.dumps(result))
