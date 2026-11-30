import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
class GoldenError(ValueError):
    pass
def parse(root):
    text=(root/'simulation-console.log').read_text()
    if 'D_ADAPTER_COMPLETED' not in text or '$finish' not in text or re.search(r'UVM_(?:ERROR|FATAL)\s*:\s*[1-9]',text):
        raise ValueError('Model execution did not complete normally')
    inputs={}
    for line in (root/'build/inputs.txt').read_text().splitlines():
        stamp,port,value=line.split();inputs.setdefault(port,[]).append([int(stamp),value.lower()])
    outputs=[]
    for line in (root/'build/outputs.txt').read_text().splitlines():
        stamp,value=line.split();outputs.append([int(stamp),value.lower()])
    return inputs,outputs

def compare(expected,inputs,outputs):
    if inputs!=expected['inputs']:raise ValueError('Input histories changed; no comparable candidate score')
    if [r[0] for r in outputs]!=[r[0] for r in expected['outputs']]:raise ValueError('Sample windows changed')
    if any(len(v)!=37 or set(v)-set('01') for _,v in expected['outputs']):raise ValueError('Golden unknown in defined domain')
    bad=[dict(time_ps=a[0],actual=a[1],prediction=b[1]) for a,b in zip(expected['outputs'],outputs) if a[1]!=b[1]]
    return dict(status='EVALUATED',different_points=len(bad),total_points=len(outputs),first_mismatch=bad[0] if bad else None)
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
with gzip.open(execution / 'simulation-console.log.gz', 'rb') as compressed, (execution / 'simulation-console.log').open('wb') as plain:
    shutil.copyfileobj(compressed, plain)
result = compare(load(trusted / 'expected.json'), *parse(execution))
print(json.dumps(result))
