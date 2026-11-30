import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
from trusted_compare import compare_inout
def assess(config,oracle,log,points):
 actual=[]
 with oracle.open() as stream:
  for line in stream:
   stamp,bits=line.split();assert re.fullmatch('[01xz]+',bits);actual.append((int(stamp),bits))
 assert len(actual)==points and all(a[0]<b[0] for a,b in zip(actual,actual[1:]))
 predictions={};ordered=[];complete=finished=False
 opener=gzip.open if log.suffix=='.gz' else open
 with opener(log,'rt') as stream:
  for line in stream:
   complete|='D_REPLAY_COMPLETE' in line;finished|='$finish' in line
   if not line.startswith('D_OUT '):continue
   _,stamp,bits=line.split();assert stamp.isdigit() and re.fullmatch('[01xz]+',bits)
   t=int(stamp);assert t not in predictions;predictions[t]=bits;ordered.append(t)
 assert complete and finished and ordered==[x[0] for x in actual],'Incomplete, reordered or extra native model observations'
 result=compare_inout(config,dict(outputs=actual),predictions)
 result.update(status='EVALUATED',point_definition='One complete output group at one fixed settled timestamp; simultaneous port mismatches count once',candidate_cannot_control_mask=True)
 return result
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
result = assess(request['task_config'], trusted / 'oracle.txt', execution / 'simulation-console.log.gz', request['history']['total_points'])
print(json.dumps(result))
