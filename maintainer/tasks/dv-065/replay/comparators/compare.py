import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
class GoldenError(ValueError):
    pass
def parse(root):
    text=(root/'simulation-console.log').read_text()
    if 'DVBench_COMPLETED' not in text or '$finish' not in text or re.search(r'UVM_(?:ERROR|FATAL)\s*:\s*[1-9]',text):raise ValueError('Native driver did not finish normally')
    return re.findall(r'^D_INPUT (.*)$',text,re.M),[r.split() for r in re.findall(r'^D_OUTPUT (.*)$',text,re.M)]

def compare(expected,inputs,outputs):
    if inputs!=expected['inputs']:raise ValueError('Ordered native input histories differ')
    if [r[:2] for r in outputs]!=[r[:2] for r in expected['outputs']]:raise ValueError('Native sample windows differ')
    different=0;samples=0;first=None
    for actual,predicted in zip(expected['outputs'],outputs):
        if len(actual)!=9 or len(predicted)!=9:raise ValueError('Seven native output fields required')
        if any(len(a)!=len(b) or not re.fullmatch('[0-9a-fA-FxXzZ]+',b) for a,b in zip(actual[2:],predicted[2:])):raise ValueError('Native output field width/format mismatch')
        # R-p8-cvt-001 explicitly requires exact four-state invalid payload too.
        errors=sum(a.lower()!=b.lower() for a,b in zip(actual[2:],predicted[2:]))
        different+=errors;samples+=bool(errors)
        if errors and first is None:first=dict(actual=actual,prediction=predicted)
    return dict(status='EVALUATED',different_points=different,total_points=len(outputs)*7,different_samples=samples,total_samples=len(outputs),first_mismatch=first)
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
with gzip.open(execution / 'simulation-console.log.gz', 'rb') as compressed, (execution / 'simulation-console.log').open('wb') as plain:
    shutil.copyfileobj(compressed, plain)
result = compare(load(trusted / 'expected.json'), *parse(execution))
print(json.dumps(result))
