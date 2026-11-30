import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
from decoder_compare import compare
def history(path):
 with gzip.open(path,'rt') as f:value=json.load(f)
 for kind in ['inputs','outputs']:value[kind]=[(s,sys.intern(bits)) for s,bits in value[kind]]
 return value

def predictions(path):
 values={};complete=False;finish=False
 with gzip.open(path,'rt') as f:
  for line in f:
   complete|='D_REPLAY_COMPLETE' in line;finish|='$finish' in line
   m=re.fullmatch(r'D_OUT\s+(\d+)\s+([01xXzZ]+)\s*',line)
   if m:
    stamp=int(m[1]);assert stamp not in values,'Duplicate model timestamp'
    values[stamp]=sys.intern(m[2].lower())
 if not complete or not finish:raise ValueError('Incomplete native model replay')
 return values
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
result = compare(history(trusted / 'history.json.gz'), predictions(execution / 'simulation-console.log.gz'), predictions(trusted / 'trusted-predictions.log.gz'))
print(json.dumps(result))
