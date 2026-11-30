import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
from score import score, observations
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
result = score(trusted / 'trusted-observations.jsonl.gz', observations(execution / 'simulation-console.log.gz'), trusted / 'inputs.txt')
result['status'] = 'EVALUATED' if result['score_eligible'] else 'OBSERVABILITY_REVIEW_REQUIRED'
result.pop('D_READY', None)
print(json.dumps(result))
