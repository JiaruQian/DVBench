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
    golden=expected['outputs']
    if not golden or [r[:2] for r in outputs]!=[r[:2] for r in golden]:raise ValueError('Native sample windows differ')
    if {r[0] for r in golden}!={'0','1'}:raise ValueError('Both FTZ profiles required')
    different=0;points=0;first=None;profiles={p:dict(different_points=0,total_points=0,samples=0) for p in ['0','1']}
    for actual,predicted in zip(golden,outputs):
        if len(actual)!=5 or len(predicted)!=5:raise ValueError('Three native output fields required')
        if actual[2] not in ['0','1']:raise ValueError('Golden valid undefined')
        fields=[2]+([3,4] if actual[2]=='1' else [])
        if any(re.search('[xzXZ]',actual[k]) for k in fields):raise ValueError('Golden unknown in defined output window')
        if any(not re.fullmatch('[01xzXZ]',predicted[k]) for k in [2,4]) or not re.fullmatch('[0-9a-fA-FxzXZ]{8}',predicted[3]):raise ValueError('Native prediction width/format mismatch')
        count=sum(actual[k].lower()!=predicted[k].lower() for k in fields);different+=count;points+=len(fields)
        p=profiles[actual[0]];p['different_points']+=count;p['total_points']+=len(fields);p['samples']+=1
        if count and first is None:first=dict(actual=actual,prediction=predicted)
    return dict(status='EVALUATED',different_points=different,total_points=points,total_samples=len(outputs),first_mismatch=first,profiles=profiles,validity_mask_source='GOLDEN',point_unit='one native output field at one qualified sample; FTZ0 and FTZ1 retained separately')
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
with gzip.open(execution / 'simulation-console.log.gz', 'rb') as compressed, (execution / 'simulation-console.log').open('wb') as plain:
    shutil.copyfileobj(compressed, plain)
result = compare(load(trusted / 'expected.json'), *parse(execution))
print(json.dumps(result))
