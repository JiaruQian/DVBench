"""All native 15-bit groups after first synchronous reset; undefined Golden blocks."""
from pathlib import Path
import hashlib,itertools,re
def digest(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def assess(output,oracle,result):
 output=Path(output);oracle=Path(oracle)
 if result.get('status')=='INFRA_FAILURE':return dict(status='INFRA_FAILURE',total_points=None,different_points=None)
 if result.get('compile_exit_code')!=0:return dict(status='MODEL_COMPILE_FAILED',total_points=None,different_points=None)
 if result.get('simulation_exit_code')!=0:return dict(status='MODEL_EXECUTION_FAILED',total_points=None,different_points=None)
 log=(output/'simulation-console.log').read_text()
 if log.count('REPLAY_COMPLETED points=842852')!=1 or '$finish' not in log:return dict(status='MODEL_EXECUTION_FAILED',different_points=None,total_points=None,reason='Native replay did not complete')
 if digest(output/'build/inputs.txt')!=digest(oracle.parent/'inputs.txt'):return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Fixed sample input history differs')
 count=diff=0;last=-1;first=[]
 with oracle.open() as gold,(output/'build/trace.txt').open() as model:
  for g,p in itertools.zip_longest(gold,model):
   gm=re.fullmatch(r'(\d+) ([01xXzZ]{10}) ([01xXzZ]{5})\n',g or '');pm=re.fullmatch(r'(\d+) ([01xXzZ]{10}) ([01xXzZ]{5})\n',p or '')
   if g is None:return dict(status='MODEL_EXECUTION_FAILED',different_points=None,total_points=None,reason='Extra model observation')
   if not gm or int(gm[1])<=last:return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Golden native trace malformed')
   if not pm or pm[1]!=gm[1]:return dict(status='MODEL_EXECUTION_FAILED',different_points=None,total_points=None,reason='Model native observations missing,extra,reordered or malformed')
   last=int(gm[1]);g=(gm[2]+gm[3]).lower();p=(pm[2]+pm[3]).lower()
   if set(g)-set('01'):return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Golden undefined after synchronous reset')
   wrong=g!=p;count+=1;diff+=wrong
   if wrong and len(first)<8:first.append(dict(time_ps=last,actual=p,golden=g))
 if count!=842852:return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Wrong qualified native denominator')
 return dict(status='EVALUATED',different_points=diff,total_points=count,compared_bits=count*15,excluded_points=0,first_mismatches=first,point_unit='all15 native output bits at each original settled sample',comparison='Exact defined equality after first synchronous reset; full counter domain,hold,reset priority,between-edge pulses and seeded tail')
