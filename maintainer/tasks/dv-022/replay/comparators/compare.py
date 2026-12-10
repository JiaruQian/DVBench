import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
def parse(log):
 opener=gzip.open if log.suffix=='.gz' else open
 with opener(log,'rt') as stream:text=stream.read()
 drives=re.findall(r'^D_DRIVE (\d+) (\d+) ([01xz]+)$',text,re.M)
 observations=re.findall(r'^D_OBS (\d+) (PRE|POST) (\d+) ([01xz]+)$',text,re.M)
 assert text.count('D_REPLAY_COMPLETE')==1 and '$finish' in text and len(drives)==5506 and len(observations)==11011
 return drives,observations

def assess(config,oracle,log,points):
 ad,ao=parse(oracle);pd,po=parse(log)
 assert ad==pd and [x[:3] for x in ao]==[x[:3] for x in po],'Model input stream or fixed sample sequence changed'
 assert len(ao)==points and all(re.fullmatch('[01]+',x[3]) for x in ao),'Trusted defined domain incomplete'
 diffs=[a[:3] for a,p in zip(ao,po) if a[3]!=p[3]]
 return dict(status='EVALUATED',different_points=len(diffs),total_points=points,first_mismatch=diffs[0] if diffs else None,point_definition='One entire output group at PRE/POST settled time; simultaneous port differences count once',candidate_cannot_control_mask=True,input_stream_verified=True)
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
result = assess(request['task_config'], trusted / 'oracle.log', execution / 'simulation-console.log.gz', request['history']['total_points'])
print(json.dumps(result))
