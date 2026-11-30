import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
def assess(config,oracle,log,points):
 from native_compare import read_trace,compare
 golden=oracle.parent.parent;target=log.parent;history=(target/'build/history.txt').read_bytes()
 assert history==(golden/'build/history.txt').read_bytes(),'External drive history changed'
 g=read_trace(golden,history);m=read_trace(target,history);assert g[0]==m[0]==points,'Fixed complete native denominator changed'
 return dict(status='EVALUATED',**compare(g,m,config,history),candidate_cannot_control_mask=True)
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
result = assess(request['task_config'], trusted / 'build/outputs.txt', execution / 'simulation-console.log.gz', request['history']['total_points'])
print(json.dumps(result))
