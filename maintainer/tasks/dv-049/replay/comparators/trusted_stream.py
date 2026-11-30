"""D049 known output bits derived by an independent public-contract predictor."""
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
    model=[line for line in text.splitlines() if line.startswith('D_OUT')]
    gold=oracle.read_text().splitlines();samples=(oracle.parent/'samples.txt').read_text().splitlines();masks=(oracle.parent/'masks.txt').read_text().splitlines()
    count=diff=compared=masked=0;first=[]
    for stamp,g,p,mask in itertools.zip_longest(samples,gold,model,masks):
        if stamp is None:return fail('INFRA_FAILURE' if g is not None or mask is not None else 'MODEL_EXECUTION_FAILED','Extra native observation')
        gm=re.fullmatch(r'(\d+) ([01xXzZ]{65})',g or '');pm=re.fullmatch(r'D_OUT (\d+) ([01xXzZ]{65})',p or '')
        if not gm or gm[1]!=stamp or not re.fullmatch(r'[01]{64}1',mask or ''):return fail('INFRA_FAILURE','Malformed trusted history')
        if any(m=='1' and b not in '01' for m,b in zip(mask,gm[2])):return fail('INFRA_FAILURE','Undefined Golden in public defined window')
        if not pm or pm[1]!=stamp:return fail('MODEL_EXECUTION_FAILED','Missing,extra,reordered or malformed model observation')
        wrong=any(m=='1' and a!=b for a,b,m in zip(gm[2].lower(),pm[2].lower(),mask));count+=1;diff+=wrong;compared+=mask.count('1');masked+=mask.count('0')
        if wrong and len(first)<8:first.append(dict(time_ps=int(stamp),golden=gm[2],actual=pm[2].lower(),mask=mask))
    if count!=609:return fail('INFRA_FAILURE','Wrong native denominator')
    return dict(status='EVALUATED',different_points=diff,total_points=count,compared_bits=compared,masked_bits=masked,excluded_points=0,first_mismatches=first,comparison='ready always constrained after effective reset;data knownness computed from independent input-history predictor. Candidate X on known bits is a mismatch. All native samples retained.')
