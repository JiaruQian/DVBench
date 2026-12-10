"""Lossless RLE comparison weighted by every native sample; trusted protocol window."""
from pathlib import Path
import hashlib
FIRST=651000
STEP=20000
COUNT=35008032
END=FIRST+STEP*COUNT
RESET_ASSERT=700000640000
RESET_RELEASE=700001280000
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def read_trace(p):
 rows=[]
 for line in Path(p).read_text().splitlines():
  fields=line.split()
  if len(fields)!=2:raise ValueError('Malformed native output record')
  t,value=fields;t=int(t);value=value.lower()
  if len(value)!=20 or set(value)-set('01xz'):raise ValueError('Invalid four-state output word')
  if t<FIRST or t>=END or (t-FIRST)%STEP:raise ValueError('Sample outside original fixed grid')
  if rows and t<=rows[-1][0]:raise ValueError('Duplicate or unordered change record')
  rows.append((t,value))
 if not rows or rows[0][0]!=FIRST:raise ValueError('Missing first native sample')
 return rows
def grid(t):return FIRST+max(0,(t-FIRST+STEP-1)//STEP)*STEP
def compare(golden,model,first_valid):
 boundaries={FIRST,END,grid(first_valid),grid(RESET_ASSERT),grid(RESET_RELEASE)}
 boundaries.update(t for t,_ in golden);boundaries.update(t for t,_ in model)
 boundaries=sorted(t for t in boundaries if FIRST<=t<=END);gi=mi=diff=bits=masked=points=0;first=[]
 for start,stop in zip(boundaries,boundaries[1:]):
  while gi+1<len(golden) and golden[gi+1][0]<=start:gi+=1
  while mi+1<len(model) and model[mi+1][0]<=start:mi+=1
  actual=golden[gi][1];predicted=model[mi][1];n=(stop-start)//STEP
  valid=(first_valid<=start<RESET_RELEASE) or (RESET_ASSERT<=start<RESET_RELEASE)
  width=20 if valid else 12
  if set(actual[:width])-set('01'):return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Golden undefined in required buses/control or valid display',time_ps=start)
  wrong=actual[:width]!=predicted[:width] or bool(set(predicted[:width])-set('01'))
  points+=n;diff+=n if wrong else 0;bits+=width*n;masked+=n if width==12 else 0
  if wrong and len(first)<8:first.append(dict(time_ps=start,actual=predicted,golden=actual,compared_width=width,native_sample_count=n))
 if points!=COUNT:raise ValueError('Native denominator changed')
 return dict(status='EVALUATED',different_points=diff,total_points=points,compared_bits=bits,segment_masked_points=masked,excluded_points=0,first_mismatches=first,point_unit='one full20-bit native group at each original20ns-grid sample',comparison='Always compare SCL/SDA/LED/SEL;SEG valid after trusted ALS publication+exact pipeline and during reset. Candidate never controls validity;Golden X in required bits blocks.')
def assess(output,oracle,result,first_valid):
 output=Path(output);oracle=Path(oracle)
 if result.get('status')=='INFRA_FAILURE':return dict(status='INFRA_FAILURE',total_points=None,different_points=None)
 if result.get('compile_exit_code')!=0:return dict(status='MODEL_COMPILE_FAILED',total_points=None,different_points=None)
 if result.get('simulation_exit_code')!=0:return dict(status='MODEL_EXECUTION_FAILED',total_points=None,different_points=None)
 log=(output/'simulation-console.log').read_text()
 if log.count('REPLAY_COMPLETED samples=35008032')!=1 or '$finish' not in log:return dict(status='MODEL_EXECUTION_FAILED',total_points=None,different_points=None,reason='Missing normal complete native replay')
 if sha(output/'build/drive.txt')!=sha(oracle.parent/'drive.txt'):return dict(status='INFRA_FAILURE',total_points=None,different_points=None,reason='Fixed external sensor driver history differs')
 try:golden=read_trace(oracle)
 except (ValueError,OSError) as e:return dict(status='INFRA_FAILURE',total_points=None,different_points=None,reason=str(e))
 try:model=read_trace(output/'build/trace.txt')
 except (ValueError,OSError) as e:return dict(status='MODEL_EXECUTION_FAILED',total_points=None,different_points=None,reason=str(e))
 return compare(golden,model,first_valid)
