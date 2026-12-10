import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
def log_stream(output):
 p=Path(output)/'simulation-console.log';g=Path(output)/'simulation-console.log.gz'
 return gzip.open(g,'rt') if g.exists() else p.open()

def assess(output,oracle,result):
 if result.get('status')=='INFRA_FAILURE':return dict(status='INFRA_FAILURE',total_points=None,different_points=None)
 if result.get('compile_exit_code')!=0:return dict(status='MODEL_COMPILE_FAILED',total_points=None,different_points=None)
 if result.get('simulation_exit_code')!=0:return dict(status='MODEL_EXECUTION_FAILED',total_points=None,different_points=None)
 points=diff=observed=skipped=release_points=external_points=0;inputs=None;first=[];complete=[];finished=False;bad=None
 with Path(oracle).open() as history,log_stream(output) as logs:
  def next_output():
   nonlocal inputs
   for line in history:
    f=line.split();assert len(f)==6
    if f[1]=='1':
     if len(f[2])!=62:raise ValueError('D020 input width mismatch')
     inputs=f[2]
    if f[3]=='1':return f
   return None
  expected=next_output()
  for line in logs:
   if line.startswith('D_OUTPUT '):
    p=line.split()
    if expected is None or len(p)!=3 or p[1]!=expected[0] or len(p[2])!=len(expected[4]) or set(p[2])-set('01xz'):
     bad='Missing, duplicate, reordered or wrong-width sample';break
    _,_,_,_,gold,mask=expected
    if len(mask)!=len(gold) or set(mask)-set('01'):raise ValueError('Malformed trusted mask')
    if len(gold)!=55 or inputs is None or inputs[-17] not in '01':raise ValueError('D020 public input/output binding invalid')
    external=inputs[-17]=='1'
    for index,(g,m) in enumerate(zip(gold,mask)):
     if m!='1':continue
     allowed_z=4<=index<20 and not external
     if g not in '01' and not(g=='z' and allowed_z):
      return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Golden unknown outside legal DQ release')
     if 4<=index<20 and external and g!=inputs[-16:][index-4]:
      return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Golden DQ disagrees with independent external drive')
    release_points+=int(any(g=='z' and m=='1' for g,m in zip(gold[4:20],mask[4:20])))
    external_points+=int(external and '1' in mask[4:20])
    observed+=1
    if '1' in mask:
     points+=1;wrong=any(m=='1' and a!=g for a,g,m in zip(p[2],gold,mask));diff+=wrong
     if wrong and len(first)<10:first.append(dict(tick=int(p[1]),group=0,actual=p[2],golden=gold,mask=mask))
    else:skipped+=1
    expected=next_output()
   elif line.startswith('D_ISOLATED_COMPLETE observations='):complete.append(int(line.split('=')[1]))
   if '$finish' in line:finished=True
 if bad or expected is not None or complete!=[observed] or not finished:
  return dict(status='MODEL_EXECUTION_FAILED',different_points=None,total_points=None,reason=bad or 'Incomplete chronology/completion marker',observed_points=observed)
 return dict(status='EVALUATED',different_points=diff,total_points=points,first_mismatches=first,unknown_expected_points=0,legal_dq_release_points=release_points,external_drive_points=external_points,excluded_zero_mask_points=skipped,observed_points=observed)
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
with gzip.open(execution / 'simulation-console.log.gz', 'rb') as compressed, (execution / 'simulation-console.log').open('wb') as plain:
    shutil.copyfileobj(compressed, plain)
result = assess(execution, trusted / 'oracle.txt', request['raw'])
print(json.dumps(result))
