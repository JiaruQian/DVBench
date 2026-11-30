import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
def assess(output,oracle,result):
 if result.get('status')=='INFRA_FAILURE':return dict(status='INFRA_FAILURE',total_points=None,different_points=None)
 if result.get('compile_exit_code')!=0:return dict(status='MODEL_COMPILE_FAILED',total_points=None,different_points=None)
 if result.get('simulation_exit_code')!=0:return dict(status='MODEL_EXECUTION_FAILED',total_points=None,different_points=None)
 points=diff=unknown=0;first=[];complete_counts=[];finished=False;invalid=None
 with oracle.open() as expected,(output/'simulation-console.log').open() as log:
  for line in log:
   if line.startswith('D_OUTPUT '):
    f=line.split();gold=expected.readline().split()
    if len(f)!=3 or len(gold)!=2 or f[1]!=gold[0] or len(f[2])!=len(gold[1]) or not set(f[2])<=set('01xz'):
     invalid='Missing, extra, reordered or wrong-width observations';break
    points+=1;wrong=f[2]!=gold[1];diff+=int(wrong);unknown+=int(bool(set(gold[1])&set('xz')))
    if wrong and len(first)<10:first.append(dict(tick=int(f[1]),actual=f[2],expected=gold[1]))
   elif line.startswith('D_ISOLATED_COMPLETE '):complete_counts.append(int(line.split('=')[1]))
   if '$finish' in line:finished=True
  remaining=bool(expected.readline())
 if invalid or remaining or complete_counts!=[points] or not finished:
  return dict(status='MODEL_EXECUTION_FAILED',total_points=None,different_points=None,reason=invalid or 'Incomplete output chronology or completion marker',observed_points=points)
 if unknown:return dict(status='INFRA_FAILURE',total_points=None,different_points=None,reason='Golden X/Z in defined domain',unknown_expected_points=unknown)
 return dict(status='EVALUATED',total_points=points,different_points=diff,first_mismatches=first,unknown_expected_points=unknown,point_definition='all 92 public output bits at each clk/rst observation after native 2ns settle; exact four-state equality')
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
with gzip.open(execution / 'simulation-console.log.gz', 'rb') as compressed, (execution / 'simulation-console.log').open('wb') as plain:
    shutil.copyfileobj(compressed, plain)
result = assess(execution, trusted / 'oracle.txt', request['raw'])
print(json.dumps(result))
