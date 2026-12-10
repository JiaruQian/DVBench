import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
def predictions(path):
 complete=False;finish=False;last=-1
 with gzip.open(path,'rt') as f:
  for line in f:
   complete|='D_REPLAY_COMPLETE' in line;finish|='$finish' in line
   if not line.startswith('D_OUT '):continue
   parts=line.split()
   if len(parts)!=3 or not parts[1].isdigit() or not re.fullmatch('[01xXzZ]+',parts[2]):raise ValueError('Malformed native output')
   stamp=int(parts[1]);bits=parts[2].lower()
   if stamp<=last:raise ValueError('Duplicate or reordered native samples')
   last=stamp;yield stamp,bits
 if not complete or not finish:raise ValueError('Missing native replay completion')

def compare(golden,model,points):
 reference=predictions(golden);candidate=predictions(model);count=bad=0;first=None
 for stamp,bits in reference:
  try:s,value=next(candidate)
  except StopIteration:raise ValueError('Missing model sample')
  if s!=stamp or len(value)!=len(bits):raise ValueError('Timestamp/width mismatch')
  count+=1
  if value!=bits:
   bad+=1
   if first is None:first=stamp
 try:next(candidate);raise ValueError('Extra model sample')
 except StopIteration:pass
 if count!=points:raise ValueError('Full native denominator changed')
 return dict(status='EVALUATED',different_points=bad,total_points=count,first_mismatch_time=first,validity_source='Full raw four-state equality; no masked bits')
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
result = compare(trusted / 'trusted-predictions.log.gz', execution / 'simulation-console.log.gz', request['history']['total_points'])
print(json.dumps(result))
