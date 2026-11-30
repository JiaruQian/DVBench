import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
class GoldenError(ValueError):
    pass
def parse(log):
    if 'D_COMPLETED' not in log or '$finish' not in log:raise ValueError('Native replay incomplete')
    rows=[r.split() for r in re.findall(r'^D_SAMPLE (.*)$',log,re.M)]
    if len(rows)!=14800 or any(len(r)!=4 for r in rows):raise ValueError('Full 14800 native samples required')
    if [r[:2] for r in rows]!=[[str(k),str(phase)] for k in range(7400) for phase in [0,1]]:raise ValueError('Missing, duplicated or reordered sample')
    if any(not re.fullmatch('[0-9a-fA-FxzXZ]{32}',r[2]) or not re.fullmatch('[01xzXZ]',r[3]) for r in rows):raise ValueError('Native output width/format mismatch')
    return rows

def compare(expected,log):
    predictions=parse(log);gold=expected['outputs']
    if len(gold)!=14800 or [r[:2] for r in gold]!=[r[:2] for r in predictions]:raise GoldenError('Golden sample window changed')
    if any(re.search('[xzXZ]', ''.join(r[2:])) for r in gold):raise GoldenError('Golden X/Z in defined domain; no automatic mask')
    diff=0;groups=0;first=None
    for a,b in zip(gold,predictions):
        n=sum(x.lower()!=y.lower() for x,y in zip(a[2:],b[2:]));diff+=n;groups+=bool(n)
        if n and first is None:first=dict(actual=a,prediction=b)
    return dict(status='EVALUATED',different_points=diff,total_points=29600,different_sample_groups=groups,total_sample_groups=14800,point_unit='one native output port (oBlock or idle) at one sample',first_mismatch=first)
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
with gzip.open(execution / 'simulation-console.log.gz', 'rb') as compressed, (execution / 'simulation-console.log').open('wb') as plain:
    shutil.copyfileobj(compressed, plain)
result = compare(load(trusted / 'expected.json'), (execution / 'simulation-console.log').read_text())
print(json.dumps(result))
