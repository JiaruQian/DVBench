import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
from trusted_compare import compare
def predictions(path):
 text=path.read_text()
 if 'D_REPLAY_COMPLETED' not in text or '$finish' not in text:
  raise ValueError('Incomplete model simulation')
 values={}
 for line in text.splitlines():
  m=re.fullmatch(r'D_OUT\s+(\d+)\s+([01xXzZ]+)',line.strip())
  if m:
   stamp=int(m[1])
   if stamp in values:raise ValueError('Duplicate model sample time')
   values[stamp]=m[2].lower()
 return values
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
with gzip.open(execution / 'simulation-console.log.gz', 'rb') as compressed, (execution / 'simulation-console.log').open('wb') as plain:
    shutil.copyfileobj(compressed, plain)
history = load(trusted / 'history.json')
candidate = predictions(execution / 'simulation-console.log')
result = compare(request['task_config']['task_id'], history, candidate, predictions(trusted / 'trusted-predictions.log'))
print(json.dumps(result))
