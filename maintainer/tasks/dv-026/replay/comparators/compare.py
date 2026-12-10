import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
def compare(expected,log):
    if 'D_REPLAY_COMPLETE' not in log or '$finish' not in log:raise ValueError('Replay did not finish normally')
    predictions=[(int(t),bits.lower()) for t,bits in re.findall(r'^D_OUT (\d+) ([01xz]+)$',log,re.M)]
    if [t for t,bits in predictions]!=[r[0] for r in expected['outputs']]:raise ValueError('Missing, duplicated or reordered replay samples')
    bad=[];raw=0;valid_points=0
    for (t,bits),(_,gold,mask) in zip(predictions,expected['outputs']):
        if len(bits)!=len(gold) or len(mask)!=len(gold):raise ValueError('Native output width changed')
        if any(m=='1' and a not in '01' for a,m in zip(gold,mask)):raise ValueError('Golden X/Z in defined domain')
        raw+=bits!=gold;valid_points+=any(m=="1" for m in mask)
        if any(m=='1' and a!=b for a,b,m in zip(gold,bits,mask)):bad.append(dict(time_ps=t,actual=gold,prediction=bits,mask=mask))
    return dict(status='EVALUATED',different_points=len(bad),raw_different_points=raw,total_points=valid_points,observed_points=len(predictions),excluded_pre_first_reset_points=len(predictions)-valid_points,first_mismatch=bad[0] if bad else None)
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
result = compare(load(trusted / 'expected.json'), gzip.open(execution / 'simulation-console.log.gz', 'rt').read())
print(json.dumps(result))
