"""Full native profiles; data window derived solely from public input history.

R-MUL-002/004/007/008/009 define synchronous occupancy and stage advance.
Candidate output valid is never used to select comparisons. Oracle payloads
remain outside the model worker. Each profile-row is one comparison group.
"""
import json,re
from pathlib import Path

class Stage:
    def __init__(self, depth=1, capacity=None):
        self.bits=[False]*depth; self.capacity=capacity; self.count=0
    def valid(self):return bool(self.count) if self.capacity else self.bits[-1]
    def ready(self, downstream):
        if self.capacity:return self.count < self.capacity
        return downstream or not all(self.bits)
    def update(self, incoming, downstream, reset):
        if reset:self.bits=[False]*len(self.bits);self.count=0;return
        if self.capacity:
            self.count+=int(incoming and self.ready(downstream))-int(self.valid() and downstream)
        else:
            old=self.bits[:];advance=downstream
            for i in reversed(range(len(old))):
                advance=advance or not old[i]
                if advance:self.bits[i]=incoming if i==0 else old[i-1]

def windows(inputs,p):
    n=1 if p['LATENCY'] in [1,2] else 2
    m=1 if p['LATENCY'] in [2,3] else 2
    a,b,product=Stage(n),Stage(n),Stage(m)
    w=p['WIDTH_A']+p['WIDTH_B'];d=w-p['DROP_TOP_P'];tail=[]
    if p['EN_ROUND'] and p['EN_SATURATE']:
        if w!=p['WIDTH_P']+p['DROP_TOP_P']:tail.append(Stage(capacity=2))
        if p['DROP_TOP_P']:tail.append(Stage(capacity=2))
    elif (p['EN_ROUND'] and d!=p['WIDTH_P']) or (p['EN_SATURATE'] and p['DROP_TOP_P']):tail.append(Stage())
    sampled=False
    for row in inputs:
        reset,_,_,av,_,_,bv,pr=row
        chain=[product]+tail;down=[False]*len(chain);ready=bool(pr)
        for i in reversed(range(len(chain))):down[i]=ready;ready=chain[i].ready(ready)
        av0,bv0=a.valid(),b.valid();ar=a.ready(ready and bv0);br=b.ready(ready and av0)
        yield sampled,int(ar),int(br),int(chain[-1].valid())
        incoming=[av0 and bv0]+[s.valid() for s in chain[:-1]]
        for s,inc,dn in zip(chain,incoming,down):s.update(inc,dn,reset)
        a.update(bool(av),ready and bv0,reset);b.update(bool(bv),ready and av0,reset)
        sampled=sampled or bool(reset)

def parse(text,widths,padded=True):
    result=[]
    for line in text.splitlines():
        fields=line.lower().split()
        if len(fields)!=len(widths):raise ValueError('Malformed native row')
        converted=[]
        for value,width in zip(fields,widths):
            if not 1<=len(value)<=(width+3)//4 or (padded and len(value)!=(width+3)//4) or not re.fullmatch('[0-9a-fxz]+',value):raise ValueError('Malformed native value')
            if set(value)&set('xz'):converted.append(value)
            else:
                v=int(value,16)
                if v >= 1<<width:raise ValueError('Out-of-width native value')
                converted.append(v)
        result.append(converted)
    return result

def compare(golden,predictions,inputs,params):
    if len(golden)!=25608 or len(inputs)!=len(golden):raise ValueError('Wrong native denominator')
    if len(predictions)!=len(golden):raise ValueError('Missing/extra native model observations')
    count=diff=bits=0;first=[]
    for i,(g,p,window) in enumerate(zip(golden,predictions,windows(inputs,params))):
        sampled,ar,br,pv=window
        if not sampled:continue
        if [g[0],g[1],g[4]]!=[ar,br,pv]:raise RuntimeError('Trusted ready/valid differs from public input history')
        selected=[0,1,4]+([2,3] if pv else [])
        if any(not isinstance(g[k],int) for k in selected):raise RuntimeError('Unexpected golden X in defined window')
        wrong=any(g[k]!=p[k] for k in selected);count+=1;diff+=wrong;bits+=3+(params['WIDTH_P']+1 if pv else 0)
        if wrong and len(first)<4:first.append(i)
    if count!=25607:raise RuntimeError('Wrong effective denominator')
    return dict(status='EVALUATED',different_points=diff,total_points=count,captured_points=len(golden),excluded_points=len(golden)-count,compared_bits=bits,first_mismatch_rows=first)

def assess(output,asset,result):
    output,asset=Path(output),Path(asset)
    def fail(status,reason):return dict(status=status,total_points=None,different_points=None,reason=reason)
    if result.get('status')=='INFRA_FAILURE':return fail('INFRA_FAILURE','Worker service failure')
    if result.get('compile_exit_code')!=0:return fail('MODEL_COMPILE_FAILED','Compile failed')
    if result.get('simulation_exit_code')!=0:return fail('MODEL_EXECUTION_FAILED','Runtime failed')
    text=(output/'simulation-console.log').read_text()
    if text.count('DVBENCH_REPLAY_COMPLETED')!=1 or '$finish' not in text:return fail('MODEL_EXECUTION_FAILED','Incomplete replay')
    markers=re.findall(r'^DVBENCH_VARIANT variant=(\d+) samples=(\d+) mismatches=(\d+)$',text,re.M)
    if len(markers)!=10 or {(int(i),int(n),int(d)) for i,n,d in markers}!={(i,25608,0) for i in range(10)}:return fail('MODEL_EXECUTION_FAILED','Missing/duplicate profile completion')
    profiles=json.loads((asset/'profiles.json').read_text());rows=[]
    for profile in profiles:
        p=profile['parameters'];i=profile['profile'];widths=[1,1,p['WIDTH_P'],1,1]
        try:
            inputs=parse((asset/f'variant{i}.inputs').read_text(),[1,p['WIDTH_A'],1,1,p['WIDTH_B'],1,1,1],padded=False)
            if any(not isinstance(v,int) for row in inputs for v in row):raise ValueError('Inputs must be two state')
            golden=parse((asset/f'variant{i}.golden').read_text(),widths)
        except (OSError,ValueError) as e:return fail('INFRA_FAILURE',str(e))
        try:
            predicted=parse((output/'build'/f'variant{i}.outputs').read_text(),widths)
            row=compare(golden,predicted,inputs,p)
        except (OSError,ValueError) as e:return fail('MODEL_EXECUTION_FAILED',str(e))
        except RuntimeError as e:return fail('INFRA_FAILURE',str(e))
        rows.append(dict(row,profile=i))
    return dict(status='EVALUATED',profiles=rows,different_points=sum(r['different_points'] for r in rows),total_points=sum(r['total_points'] for r in rows),compared_bits=sum(r['compared_bits'] for r in rows),excluded_points=sum(r['excluded_points'] for r in rows),comparison='Ten complete profiles; sampled reset and valid from independent public input-history predictor; no candidate-controlled mask')
