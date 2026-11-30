import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
def predictions(path):
 text=path.read_text();values={}
 assert 'D_REPLAY_COMPLETE 66536' in text and '$finish' in text,'Incomplete replay'
 for line in text.splitlines():
  m=re.fullmatch(r'D_OUT\s+(\d+)\s+([01xzXZ]{34})',line.strip())
  if m:
   stamp=int(m[1]);assert stamp not in values,'Duplicate point';values[stamp]=m[2].lower()
 assert set(values)==set(range(66536)),'Missing native points'
 return values

def compare(actual,predicted):
 mismatch=[];bits=0
 for point,a in actual.items():
  if a[:2].strip('01'):raise ValueError('Golden flags unknown')
  mask=34 if a[0]=='0' else 2
  if a[:mask].strip('01'):raise ValueError('Golden defined bits unknown')
  bits+=mask;p=predicted.get(point)
  if p is None or len(p)!=34 or p[:mask]!=a[:mask]:mismatch.append(dict(point=point,actual=a,predicted=p,compared_bits=mask))
 return dict(status='EVALUATED',different_points=len(mismatch),total_points=len(actual),compared_bits=bits,first_mismatch=mismatch[0] if mismatch else None)
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
with gzip.open(execution / 'simulation-console.log.gz', 'rb') as compressed, (execution / 'simulation-console.log').open('wb') as plain:
    shutil.copyfileobj(compressed, plain)
result = compare(predictions(trusted / 'golden.log'), predictions(execution / 'simulation-console.log'))
print(json.dumps(result))
