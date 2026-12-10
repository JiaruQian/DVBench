import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
def readlog(log):
 opener=gzip.open if log.suffix=='.gz' else open
 with opener(log,'rt') as stream:return stream.read()

def assess(config,oracle,log,points):
 actual_text=readlog(oracle);model_text=readlog(log)
 assert '$finish' in actual_text and '$finish' in model_text and model_text.count('D_REPLAY_COMPLETE')==1,'Incomplete simulation'
 actual=re.findall(r'^D_ACTUAL (\d+) ([01xz]+) ([01xz]+)$',actual_text,re.M)
 model=re.findall(r'^D_MODEL (\d+) ([01xz]+)$',model_text,re.M)
 width=sum(p['width'] for p in config['model_interface']['ports'] if p['direction']=='Out')
 assert len(actual)==len(model)==34445,'Full history missing'
 checked=0;different=0;first=None
 for (t,a,mask),(mt,pred) in zip(actual,model):
  assert t==mt and len(pred)==width and len(a)>=width and len(mask)>=width,'Fixed sample alignment changed'
  a=a[-width:];mask=mask[-width:];assert set(mask)<=set('01'),'Invalid trusted mask'
  if '1' in mask:checked+=1
  if any(v=='1' and x!=y for x,y,v in zip(a,pred,mask)):
   different+=1
   if first is None:first=t
 assert checked==points,'Fixed valid-domain denominator changed'
 return dict(status='EVALUATED',different_points=different,total_points=checked,first_mismatch=first,point_definition='One settled output group with any trusted valid bit; simultaneous port differences count once',candidate_cannot_control_mask=True,total_samples=len(actual))
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
result = assess(request['task_config'], trusted / 'oracle.log', execution / 'simulation-console.log.gz', request['history']['total_points'])
print(json.dumps(result))
