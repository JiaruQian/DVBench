import json, gzip, re, shutil, sys
from pathlib import Path
def load(path):
    return json.loads(Path(path).read_text())
def readlog(log):
 opener=gzip.open if log.suffix=='.gz' else open
 with opener(log,'rt') as stream:return stream.read()

def assess(config,oracle,log,points):
 from ordered_compare import compare
 events=load(oracle);text=readlog(log)
 assert '$finish' in text and text.count('D_REPLAY_COMPLETED')==1,'Incomplete replay'
 predictions=[(int(t),bits.lower()) for t,bits in re.findall(r'^D_PRED (\d+) ([01xzXZ]+)$',text,re.M)]
 ports=config['model_interface']['ports'];ins=[p for p in ports if p['direction'].lower()=='in'];outs=[p for p in ports if p['direction'].lower()=='out']
 samples=[(tm,bits) for kind,tm,bits in events if kind=='O'];width=sum(p['width'] for p in outs)
 assert len(predictions)==len(samples) and all(t==pt and len(v)==width for (t,_),(pt,v) in zip(samples,predictions)),'Sample count/order/width changed'
 compared=list(compare('dv-071',events,predictions,ins,outs));assert len(compared)==points,'Fixed denominator changed'
 return dict(status='EVALUATED',different_points=sum(r['different'] for r in compared),total_points=len(compared),compared_bits=compared[-1]['bits_checked'],examples=compared[-1]['examples'],mask_controls=compared[-1]['controls'],candidate_cannot_control_mask=True)
request = json.loads(Path(sys.argv[1]).read_text())
execution = Path(request['execution'])
trusted = Path(request['trusted'])
result = assess(request['task_config'], trusted / 'oracle.json', execution / 'simulation-console.log.gz', request['history']['total_points'])
print(json.dumps(result))
