"""Every native 33-bit CPU result,including held data while valid=0;all9 programs."""
from pathlib import Path
import itertools,re
PROGRAMS=['isa_0.mem','isa_1.mem','isa_2.mem','isa_3.mem','program.mem','','isa_shifts.mem','isa_boundaries.mem','isa_persistence.mem']
def assess(output,oracle,result):
 output=Path(output);oracle=Path(oracle)
 def failure(status,reason):return dict(status=status,reason=reason,total_points=None,different_points=None)
 if result.get('status')=='INFRA_FAILURE':return failure('INFRA_FAILURE','Worker service error')
 if result.get('compile_exit_code')!=0:return failure('MODEL_COMPILE_FAILED','Model compile failed')
 if result.get('simulation_exit_code')!=0:return failure('MODEL_EXECUTION_FAILED','Model did not terminate normally')
 log=(output/'simulation-console.log').read_text()
 if log.count('D_REPLAY_COMPLETE')!=1 or '$finish' not in log:return failure('MODEL_EXECUTION_FAILED','Native replay did not complete')
 profiles=[dict(profile=i,program_file=p,total_points=0,different_points=0,compared_bits=0,first_mismatch=None) for i,p in enumerate(PROGRAMS)]
 samples=(oracle.parent/'samples.txt').read_text().splitlines();count=0
 with oracle.open() as gold,(output/'build/predicted.txt').open() as model:
  for stamp,g,p in itertools.zip_longest(samples,gold,model):
   if stamp is None:return failure('INFRA_FAILURE' if g is not None else 'MODEL_EXECUTION_FAILED','Extra native observation')
   gm=re.fullmatch(r'(\d+\.\d{3}) ([01]{297})\n',g or '');pm=re.fullmatch(r'(\d+\.\d{3}) ([01xXzZ]{297})\n',p or '')
   if not gm or gm[1]!=stamp:return failure('INFRA_FAILURE','Golden sample missing,unknown or malformed')
   if not pm or pm[1]!=stamp:return failure('MODEL_EXECUTION_FAILED','Model sample missing,extra,reordered or malformed')
   count+=1
   for i,row in enumerate(profiles):
    lo=297-(i+1)*33;aa=gm[2][lo:lo+33];bb=pm[2][lo:lo+33].lower();row['total_points']+=1;row['compared_bits']+=33
    if aa!=bb:
     row['different_points']+=1
     if row['first_mismatch'] is None:row['first_mismatch']=dict(time=stamp,golden=aa,actual=bb)
 if count!=56910:return failure('INFRA_FAILURE','Wrong native sample denominator')
 return dict(status='EVALUATED',profiles=profiles,different_points=sum(r['different_points'] for r in profiles),total_points=count*9,compared_bits=count*297,excluded_points=0,comparison='All33 native result bits per program including valid0 held data,no masks;unknown candidate bits mismatch')
