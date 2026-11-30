"""Complete native groups; AXI payload validity comes only from trusted valid bits."""
from pathlib import Path
import gzip
def log_stream(output):
 p=Path(output)/'simulation-console.log';g=Path(output)/'simulation-console.log.gz'
 return gzip.open(g,'rt') if g.exists() else p.open()


def required_mask(bits,ports,task_id):
 if task_id!='dv-080':
  if set(bits)-set('01'):raise ValueError('Golden has undefined required output')
  return '1'*len(bits)
 values={};offset=0
 for p in ports:
  values[p['name']]=bits[offset:offset+p['width']];offset+=p['width']
 mask=[]
 for p in ports:
  name=p['name'];value=values[name]
  if name.endswith(('ready','valid')):m='1'*len(value)
  else:
   prefix=next(x for x in ['s_axi_b','s_axi_r','m_axi_aw','m_axi_w','m_axi_ar'] if name.startswith(x))
   valid=values[prefix+'valid']
   if len(valid)!=4 or set(valid)-set('01') or len(value)%4:raise ValueError('Invalid Golden lane controls')
   m=''.join(v*(len(value)//4) for v in valid)
  if any(b not in '01' for b,k in zip(value,m) if k=='1'):raise ValueError('Golden unknown in required AXI control/active payload')
  mask.append(m)
 return ''.join(mask)

def assess(output,oracle,result,ports,task_id):
 if result.get('status')=='INFRA_FAILURE':return dict(status='INFRA_FAILURE',total_points=None,different_points=None)
 if result.get('compile_exit_code')!=0:return dict(status='MODEL_COMPILE_FAILED',total_points=None,different_points=None)
 if result.get('simulation_exit_code')!=0:return dict(status='MODEL_EXECUTION_FAILED',total_points=None,different_points=None)
 count=diff=masked=0;first=[];markers=0;finished=False;bad=None;last=-1;width=sum(p['width'] for p in ports)
 with Path(oracle).open() as gold,log_stream(output) as log:
  expected=next(gold,None)
  for line in log:
   if line.startswith('D_OUT '):
    f=line.lower().split();e=expected.split() if expected else []
    if len(f)!=3 or len(e)!=2 or f[1]!=e[0] or len(f[2])!=width or len(e[1])!=width or set(f[2]+e[1])-set('01xz') or int(e[0])<=last:
     bad='Missing, duplicated, reordered or wrong-width native observation';break
    last=int(e[0]);a=f[2];b=e[1]
    try:m=required_mask(b,ports,task_id)
    except ValueError as exc:return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason=str(exc),time_ps=last)
    wrong=any(x!=y or x not in '01' for x,y,k in zip(a,b,m) if k=='1');count+=1;diff+=wrong;masked+=m.count('0')
    if wrong and len(first)<8:first.append(dict(time_ps=last,actual=a,golden=b))
    expected=next(gold,None)
   elif line.strip()=='D_REPLAY_COMPLETE':markers+=1
   if '$finish' in line:finished=True
 if bad or expected is not None or markers!=1 or not finished or count==0:
  return dict(status='MODEL_EXECUTION_FAILED',different_points=None,total_points=None,observed_points=count,reason=bad or 'Missing normal complete ordered replay')
 return dict(status='EVALUATED',different_points=diff,total_points=count,observed_points=count,excluded_points=0,masked_invalid_payload_bits=masked,first_mismatches=first,point_unit='one complete native output group at each original observation',comparison='All required bits defined and equal; AXI payload lanes use Golden valid only; candidate valid never shrinks mask')
