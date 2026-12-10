"""Ordered literal four-state D033 observations; no masks and no Golden-driven exclusions."""
from pathlib import Path
import gzip
def observation_log(output):
 p=Path(output)/"simulation-console.log"
 return p.open() if p.exists() else gzip.open(str(p)+".gz","rt")
def assess(output,oracle,result):
 if result.get('status')=='INFRA_FAILURE':return dict(status='INFRA_FAILURE',total_points=None,different_points=None)
 if result.get('compile_exit_code')!=0:return dict(status='MODEL_COMPILE_FAILED',total_points=None,different_points=None)
 if result.get('simulation_exit_code')!=0:return dict(status='MODEL_EXECUTION_FAILED',total_points=None,different_points=None)
 count=diff=unknown=xonly=zpoints=0;first=[];markers=0;finished=False;bad=None;last=-1
 with Path(oracle).open() as gold,observation_log(output) as log:
  expected=next(gold,None)
  for line in log:
   if line.startswith('D_OUT '):
    f=line.split();e=expected.split() if expected else []
    if len(f)!=3 or len(e)!=2 or f[1]!=e[0] or len(f[2])!=415 or len(e[1])!=415 or set(f[2])-set('01xz') or set(e[1])-set('01xz') or int(e[0])<=last:
     bad='Missing, duplicated, reordered or wrong-width native observation';break
    last=int(e[0]);a=f[2];b=e[1];count+=1;wrong=a!=b;diff+=wrong
    unknown+=('x' in b or 'z' in b);xonly+=set(b)<=set('xz');zpoints+='z' in b
    if wrong and len(first)<8:first.append(dict(time_ps=last,actual=a,golden=b))
    expected=next(gold,None)
   elif line.strip()=='D_REPLAY_COMPLETE':markers+=1
   if '$finish' in line:finished=True
 if bad or expected is not None or markers!=1 or not finished or count==0:
  return dict(status='MODEL_EXECUTION_FAILED',different_points=None,total_points=None,observed_points=count,reason=bad or 'Missing normal complete ordered replay')
 return dict(status='EVALUATED',different_points=diff,total_points=count,observed_points=count,literal_unknown_golden_groups=unknown,all_unknown_golden_groups=xonly,literal_Z_golden_groups=zpoints,excluded_points=0,first_mismatches=first,point_unit='one complete native 415-bit output group at one original settled observation',comparison='Exact 0/1/X/Z equality, including specified uninitialized storage and PS2 startup; no observation masked')
