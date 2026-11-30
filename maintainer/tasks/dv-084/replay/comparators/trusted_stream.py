"""Trusted native 37-bit comparator; candidate validity cannot mask obligations."""
from pathlib import Path
from decimal import Decimal
import itertools,re

def ps(text):
 value=Decimal(text)*1000
 if value!=value.to_integral_value():raise ValueError('Non-integral picosecond')
 return int(value)

def derive_oracle(history,actual):
 # Host acceptance uses active-region pre-NBA inputs at each falling edge.
 events=[];last=-1;reset_written=False;written=set();bus_mask='00000000';software_reset=None
 for line in Path(history).read_text().splitlines():
  stamp,region,pins=line.split();t=ps(stamp)
  if t<last or region not in ['A','P'] or not re.fullmatch('[01xz]{41}',pins):raise ValueError('Malformed native event')
  last=t
  if region=='A' and pins[0]=='0':
   bus_mask='00000000'
   if pins[30]=='1':
    address=int(pins[14:30],2) if set(pins[14:30])<=set('01') else None
    if pins[31:33]=='11':
     if address==0x100c:reset_written=True;software_reset=pins[40]
     if address is not None and address>>8==0x11:written.add(address&255)
    elif pins[31]=='0':
     bus_mask='11111111'
     if address==0x100c and not reset_written:bus_mask='11111110'
     if address is not None and address>>8==0x11 and address&255 not in written:bus_mask='00000000'
   accepted_read=pins[30:32]=='10'
   last_falling=(accepted_read,bus_mask)
  events.append((t,pins,locals().get('last_falling',(False,'00000000')),software_reset,bus_mask))
 index=0;rows=[];prior=-1
 for line in Path(actual).read_text().splitlines():
  stamp,values,oldmask=line.split();t=ps(stamp)
  if t<=prior or not re.fullmatch('[01xz]{37}',values) or not re.fullmatch('[01]{37}',oldmask):raise ValueError('Malformed Golden sample')
  prior=t
  while index+1<len(events) and events[index+1][0]<=t:index+=1
  _,pins,read,soft,old_host=events[index]
  valid=values[26:29]
  if set(valid)-set('01'):raise ValueError('Unknown Golden validity')
  prefix='11'+''.join(v*8 for v in valid)+'111'
  if oldmask!=prefix+old_host:raise ValueError('Capture mask differs from independent input ledger')
  # R001/007/012 define reset-time zero and idle/read Z. Retain those bits.
  host=read[1] if read[0] else '11111111'
  if pins[1]=='1' or soft=='1':host='11111111'
  mask=prefix+host
  if any(k=='1' and v=='x' for k,v in zip(mask,values)):raise ValueError('Undefined Golden value inside public valid domain')
  rows.append((stamp,values,mask))
 if len(rows)!=16449:raise ValueError('Wrong native denominator')
 return rows

def assess(output,oracle,result):
 output=Path(output);oracle=Path(oracle)
 if result.get('status')=='INFRA_FAILURE':return dict(status='INFRA_FAILURE',total_points=None,different_points=None)
 if result.get('compile_exit_code')!=0:return dict(status='MODEL_COMPILE_FAILED',total_points=None,different_points=None)
 if result.get('simulation_exit_code')!=0:return dict(status='MODEL_EXECUTION_FAILED',total_points=None,different_points=None)
 log=(output/'simulation-console.log').read_text()
 if log.count('D_REPLAY_COMPLETE')!=1 or '$finish' not in log:return dict(status='MODEL_EXECUTION_FAILED',different_points=None,total_points=None,reason='Native replay did not complete')
 samples=(oracle.parent/'sample_times.txt').read_text().splitlines();count=diff=bits=zbits=0;first=[]
 with oracle.open() as gold,(output/'build/predicted_history.txt').open() as model:
  for stamp,g,p in itertools.zip_longest(samples,gold,model):
   if stamp is None:return dict(status='INFRA_FAILURE' if g is not None else 'MODEL_EXECUTION_FAILED',different_points=None,total_points=None,reason='Extra native observation')
   gm=re.fullmatch(r'(\d+\.\d{3}) ([01xz]{37}) ([01]{37})\n',g or '')
   pm=re.fullmatch(r'(\d+\.\d{3}) ([01xXzZ]{37})\n',p or '')
   if not gm or gm[1]!=stamp:return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Golden sample schedule malformed')
   if any(k=='1' and v=='x' for k,v in zip(gm[3],gm[2])):return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Golden required bit unknown')
   if not pm or pm[1]!=stamp:return dict(status='MODEL_EXECUTION_FAILED',different_points=None,total_points=None,reason='Missing,extra,reordered or malformed prediction')
   a=pm[2].lower();b=gm[2];mask=gm[3];wrong=any(k=='1' and x!=y for k,x,y in zip(mask,a,b));count+=1;diff+=wrong;bits+=mask.count('1');zbits+=sum(k=='1' and v=='z' for k,v in zip(mask,b))
   if wrong and len(first)<8:first.append(dict(time=stamp,actual=a,golden=b,mask=mask))
 if count!=16449:return dict(status='INFRA_FAILURE',different_points=None,total_points=None,reason='Wrong native denominator')
 return dict(status='EVALUATED',different_points=diff,total_points=count,compared_bits=bits,compared_Z_bits=zbits,excluded_points=0,first_mismatches=first,comparison='All37 native bits;trusted lane validity,host ledger excludes only publicly undefined unwritten storage/reset bit;reset and idle bus retained;literal Z comparison')
