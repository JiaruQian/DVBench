"""All359 native CSR bits remain defined,including retained invalid payloads."""
from pathlib import Path
import re,itertools
def assess(output,oracle,result):
 output=Path(output);oracle=Path(oracle)
 def fail(status,reason):return dict(status=status,total_points=None,different_points=None,reason=reason)
 if result.get('status')=='INFRA_FAILURE':return fail('INFRA_FAILURE','Worker service failure')
 if result.get('compile_exit_code')!=0:return fail('MODEL_COMPILE_FAILED','Compile failed')
 if result.get('simulation_exit_code')!=0:return fail('MODEL_EXECUTION_FAILED','Runtime failed')
 text=(output/'simulation-console.log').read_text()
 if text.count('D_REPLAY_COMPLETE')!=1 or '$finish' not in text:return fail('MODEL_EXECUTION_FAILED','Replay did not complete')
 model=[line for line in text.splitlines() if line.startswith('D_OUT')];gold=oracle.read_text().splitlines();samples=(oracle.parent/'samples.txt').read_text().splitlines();count=diff=0;first=[]
 for stamp,g,p in itertools.zip_longest(samples,gold,model):
  if stamp is None:return fail('INFRA_FAILURE' if g is not None else 'MODEL_EXECUTION_FAILED','Extra native observation')
  gm=re.fullmatch(r'(\d+) ([01]{359})',g or '');pm=re.fullmatch(r'D_OUT (\d+) ([01xXzZ]{359})',p or '')
  if not gm or gm[1]!=stamp:return fail('INFRA_FAILURE','Golden missing,unknown or malformed')
  if not pm or pm[1]!=stamp:return fail('MODEL_EXECUTION_FAILED','Model missing,extra,reordered or malformed')
  wrong=gm[2]!=pm[2].lower();count+=1;diff+=wrong
  if wrong and len(first)<8:first.append(dict(time_ps=int(stamp),golden=gm[2],actual=pm[2].lower()))
 if count!=17775:return fail('INFRA_FAILURE','Wrong native denominator')
 return dict(status='EVALUATED',different_points=diff,total_points=count,compared_bits=count*359,excluded_points=0,first_mismatches=first,comparison='All359 native bits including retained invalid payload,no masks;candidate X/Z mismatch')
