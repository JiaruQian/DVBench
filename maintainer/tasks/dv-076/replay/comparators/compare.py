import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
from trusted_stream import assess
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
with gzip.open(execution / 'simulation-console.log.gz', 'rb') as compressed, (execution / 'simulation-console.log').open('wb') as plain:
    shutil.copyfileobj(compressed, plain)
result = assess(execution, trusted / 'oracle.txt', request['raw'], request['history']['output_ports'], request['task_config']['task_id'])
print(json.dumps(result))
