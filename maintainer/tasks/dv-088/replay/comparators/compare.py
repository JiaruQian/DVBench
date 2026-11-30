import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
from decimal import Decimal
VERSION = Path(__file__).resolve().parent
def sample_time(value):
 if value.isdigit():return int(value)
 match=re.fullmatch(r"([0-9]+(?:\.[0-9]+)?)(ps|ns|us|ms|s)",value)
 if not match:raise ValueError('Malformed time')
 result=Decimal(match[1])*{'ps':1,'ns':1000,'us':1000000,'ms':1000000000,'s':1000000000000}[match[2]]
 if result!=result.to_integral_value():raise ValueError('Sub-ps or lossy time not accepted')
 return int(result)

def predictions(path):
 complete=False;finish=False;last=-1
 with gzip.open(path,'rt') as f:
  for line in f:
   complete|='D_REPLAY_COMPLETE' in line;finish|='$finish' in line
   if not line.startswith('D_OUT '):continue
   parts=line.split()
   if len(parts)!=3  or not re.fullmatch('[01xXzZ]+',parts[2]):raise ValueError('Malformed native output')
   stamp=sample_time(parts[1]);bits=parts[2].lower()
   if stamp<=last:raise ValueError('Duplicate or reordered native samples')
   last=stamp;yield stamp,bits
 if not complete or not finish:raise ValueError('Missing native replay completion')

def compare(golden,model,points):
 from definedness import Definedness
 cfg=load(VERSION/'history-index.json');ports=cfg['output_ports'];policy=Definedness(ports)
 reference=predictions(golden);candidate=predictions(model);count=bad=0;first=None
 for stamp,bits in reference:
  try:s,value=next(candidate)
  except StopIteration:raise ValueError('Missing model sample')
  if s!=stamp or len(value)!=len(bits):raise ValueError('Timestamp/width mismatch')
  result=policy.compare(stamp,bits,value,bits);count+=1
  if result['different']:
   bad+=1
   if first is None:first=stamp
 try:next(candidate);raise ValueError('Extra model sample')
 except StopIteration:pass
 if count!=points:raise ValueError('Full native denominator changed')
 summary=policy.summary();assert summary['all_payloads_captured']
 return dict(status='EVALUATED',different_points=bad,total_points=count,first_mismatch_time=first,definedness=summary,validity_source='Frozen trusted original history; candidate cannot define mask; initialized retained payload exact four-state')
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
result = compare(trusted / 'trusted-predictions.log.gz', execution / 'simulation-console.log.gz', request['history']['total_points'])
print(json.dumps(result))
