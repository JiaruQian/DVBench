import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
def decode(bits,fields):
 if len(bits)!=sum(w for n,w in fields):raise ValueError('Native aggregate field width changed')
 values={};offset=0
 for name,width in fields:values[name]=bits[offset:offset+width].lower();offset+=width
 return values

def mismatch(actual,predicted):
 bad=[]
 for name,x in actual.items():
  if name.endswith('_valid'):required=True
  else:
   prefix='lh_ecdsa_hash' if name.startswith('lh_ecdsa_hash') else 'lh_ecdsa' if name.startswith('lh_ecdsa') else 'lh_pp'
   if actual[prefix+'_valid'] not in ['0','1']:raise ValueError('Golden validity unknown')
   required=actual[prefix+'_valid']=='1'
  if not required:continue
  y=predicted[name]
  if name=='lh_pp_hdr_data' and actual['lh_pp_eop']=='1' and actual['lh_pp_meta_data.type1']=='0' and actual['lh_pp_meta_data.type3']=='0':x=x[:-16];y=y[:-16]
  if any(v not in '01' for v in x):raise ValueError('Golden unknown in defined window')
  if x!=y or any(v not in '01' for v in y):bad.append(name)
 return bad

def compare(history,logpath,fields):
 def predictions():
  completed=False;finished=False
  with logpath.open() as f:
   for line in f:
    if 'D_REPLAY_COMPLETE' in line:completed=True
    if '$finish' in line:finished=True
    if line.startswith('D_OUT '):
     marker,stamp,bits=line.split();yield int(stamp),bits.lower()
  if not completed or not finished:raise ValueError('Model replay did not finish normally')
 values=predictions();bad=0;count=0;first=None
 with gzip.open(history/'expected.txt.gz','rt') as f:
  for count,line in enumerate(f,1):
   try:stamp,bits=next(values)
   except StopIteration:raise ValueError('Model sample missing')
   if stamp!=count-1:raise ValueError('Model samples reordered or duplicated')
   ports=mismatch(decode(line.strip(),fields),decode(bits,fields))
   if ports:bad+=1
   if ports and first is None:first=dict(sample=stamp,ports=ports)
 try:next(values);raise ValueError('Extra model sample')
 except StopIteration:pass
 return dict(status='EVALUATED',different_points=bad,total_points=count,first_mismatch=first)
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
with gzip.open(execution / 'simulation-console.log.gz', 'rb') as compressed, (execution / 'simulation-console.log').open('wb') as plain:
    shutil.copyfileobj(compressed, plain)
result = compare(trusted, execution / 'simulation-console.log', request['history']['output_fields'])
print(json.dumps(result))
