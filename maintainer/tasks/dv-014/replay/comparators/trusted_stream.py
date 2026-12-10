"""All21 native resolved-bus bits; literal four-state equality, no masks."""
from pathlib import Path
import itertools,re,json
def assess(output,oracle,result):
 output=Path(output);oracle=Path(oracle)
 if result.get('status')=='INFRA_FAILURE':return dict(status='INFRA_FAILURE',total_points=None,different_points=None)
 if result.get('compile_exit_code')!=0:return dict(status='MODEL_COMPILE_FAILED',total_points=None,different_points=None)
 if result.get('simulation_exit_code')!=0:return dict(status='MODEL_EXECUTION_FAILED',total_points=None,different_points=None)
 log=(output/'simulation-console.log').read_text()
 if log.count('REPLAY_COMPLETED')!=1 or '$finish' not in log:return dict(status='MODEL_EXECUTION_FAILED',different_points=None,total_points=None,reason='Native replay did not complete')
 samples=json.loads((oracle.parent/'input-history.json').read_text())['samples_ps'];count=diff=unknown=0;first=[]
 with oracle.open() as gold,(output/'build/trace.txt').open() as model:
  for stamp,g,p in itertools.zip_longest(samples,gold,model):
   if stamp is None:
    return dict(status='INFRA_FAILURE' if g is not None else 'MODEL_EXECUTION_FAILED',different_points=None,total_points=None,reason='Extra native observation')
   gm=re.fullmatch(r'(\d+) ([01xXzZ]{21})\n',g or '');pm=re.fullmatch(r'(\d+) ([01xXzZ]{21})\n',p or '')
   if not gm or int(gm[1])!=stamp:return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Golden trace differs from exact sample schedule')
   if not pm or int(pm[1])!=stamp:return dict(status='MODEL_EXECUTION_FAILED',different_points=None,total_points=None,reason='Missing,extra,reordered or malformed model observation')
   a=pm[2].lower();b=gm[2].lower();wrong=a!=b;count+=1;diff+=wrong;unknown+=bool(set(b)-set('01'))
   if wrong and len(first)<8:first.append(dict(time_ps=stamp,actual=a,golden=b))
 if count!=16946:return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Wrong native denominator')
 return dict(status='EVALUATED',different_points=diff,total_points=count,compared_bits=count*21,excluded_points=0,literal_unknown_golden_groups=unknown,first_mismatches=first,comparison='All native21 bits literal0/1/X/Z equality; public R-dv-015-005 includes receive-ACK X; no masking or wildcard')
