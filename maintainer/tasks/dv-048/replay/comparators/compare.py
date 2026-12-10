import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
def observations(path,kind):
 opener=gzip.open if path.suffix=='.gz' else open;finished=0;count=0
 with opener(path,'rt') as stream:
  for line in stream:
   if line.startswith('D_OUT ') and kind=='historical':
    _,t,b=line.split();count+=1;yield int(t),b
   if line.startswith('D_OBS ') and kind=='wrap':
    _,i,t,b,mask=line.split();assert int(i)==count;count+=1;yield int(t),b
   if line.strip()=='D_REPLAY_COMPLETE':finished+=1
 assert finished==1,'Replay did not reach one normal completion marker'

def assess(history,log):
 assets=Path(history['path']);different=total=0;first=[]
 observed=observations(log,history['kind'])
 with gzip.open(assets/'oracle.jsonl.gz','rt') as f:
  for line in f:
   t,want,mask=json.loads(line);actual=next(observed,None)
   assert actual is not None and actual[0]==t,'Missing/reordered sampled group'
   pred=actual[1];assert re.fullmatch('[01xz]{156}',pred) and len(want)==len(mask)==156 and set(mask)<={'0','1'}
   if '1' not in mask:continue
   total+=1
   if any(m=='1' and a!=b for m,a,b in zip(mask,want,pred)):
    different+=1
    if len(first)<10:first.append(t)
 assert next(observed,None) is None,'Unexpected extra samples'
 assert total==history['points'],'Original denominator changed'
 return dict(status='EVALUATED',different_points=different,total_points=total,first_mismatch_times=first,candidate_cannot_control_mask=True)
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
result = assess(dict(request['history'], path=str(trusted), points=request['history']['total_points']), execution / 'simulation-console.log.gz')
print(json.dumps(result))
