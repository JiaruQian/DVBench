"""D031 full event stream, own-clock startup windows and strict defined-bit checks."""
import json,re
from pathlib import Path
from historical_comparator import trace,decode

def windows(inputs,actual,ports):
    ins=[p for p in ports if p['direction']=='In']
    decoded=[(t,decode(v,ins)) for t,v in inputs]
    index=0;previous={};edges={'a':0,'b':0};last={'a':-1000000,'b':-1000000};recent=[]
    for stamp,bits in actual:
        while index<len(decoded) and decoded[index][0]<=stamp:
            t,values=decoded[index]
            if any(set(v)-set('01') for v in values.values()):raise ValueError('Non-two-state public input')
            for port in ['a','b']:
                if previous.get('clk'+port)=='0' and values['clk'+port]=='1':
                    edges[port]+=1;last[port]=t
                    if t<=110000:raise ValueError('Clock edge before startup release')
                    write=values['we'+port]=='1';address=int(values['addr'+port],2)
                    if edges[port]<=12 and write:raise ValueError('Write during startup')
                    recent=[r for r in recent if t-r[0]<2000]
                    if any(r[1]!=port and r[2]==address and (write or r[3]) for r in recent):raise ValueError('Excluded cross-port collision')
                    recent.append((t,port,address,write))
            previous=values;index+=1
        mask={port:edges[port]>12 for port in edges}
        if any(mask[p] and stamp-last[p]<1000 for p in mask):raise ValueError('Output observed before 1ns settling')
        yield mask

def compare(inputs,actual,predictions,ports):
    outs=[p for p in ports if p['direction']=='Out']
    if not inputs or not actual or len(actual)!=len(predictions):raise ValueError('Missing or extra observations')
    valid=bad=raw=bits_count=0;per_port={p['name']:dict(valid_points=0,different_points=0) for p in outs};first=[]
    for (stamp,bits),(pt,pred),mask in zip(actual,predictions,windows(inputs,actual,ports)):
        if stamp!=pt:raise ValueError('Missing/reordered observation timestamp')
        g=decode(bits,outs);p=decode(pred,outs);wrong=[]
        raw+=any(g[k]!=p[k] for k in g)
        for port in outs:
            name=port['name'];side='a' if name in ['douta','rsta_busy'] else 'b'
            if not mask[side]:continue
            if set(g[name])-set('01'):raise RuntimeError('Unexpected golden X/Z in public-defined window')
            per_port[name]['valid_points']+=1;bits_count+=port['width']
            if g[name]!=p[name]:wrong.append(name);per_port[name]['different_points']+=1
        valid+=any(mask.values());bad+=bool(wrong)
        if wrong and len(first)<8:first.append(dict(time_ps=stamp,ports=wrong))
    return dict(status='EVALUATED' if valid else 'NO_VALID_COMPARISON_POINTS',different_points=bad if valid else None,total_points=valid if valid else None,raw_sampled_points=len(actual),raw_different_points=raw,excluded_all_invalid_points=len(actual)-valid,compared_bits=bits_count,per_port=per_port,first_mismatches=first)

def assess(output,oracle,result):
    output=Path(output);oracle=Path(oracle)
    def fail(status,reason):return dict(status=status,different_points=None,total_points=None,reason=reason)
    if result.get('status')=='INFRA_FAILURE':return fail('INFRA_FAILURE','Worker service failure')
    if result.get('compile_exit_code')!=0:return fail('MODEL_COMPILE_FAILED','Compile failure')
    if result.get('simulation_exit_code')!=0:return fail('MODEL_EXECUTION_FAILED','Runtime failure')
    text=(output/'simulation-console.log').read_text()
    if len(re.findall(r'^D_REPLAY_COMPLETE\s*$',text,re.M))!=1 or '$finish' not in text:return fail('MODEL_EXECUTION_FAILED','No unique normal replay completion')
    lines=[l for l in text.splitlines() if l.startswith('D_OUT')];predictions=[]
    for line in lines:
        m=re.fullmatch(r'D_OUT (\d+) ([01xXzZ]{50})',line)
        if not m:return fail('MODEL_EXECUTION_FAILED','Malformed native observation')
        predictions.append((int(m[1]),m[2].lower()))
    try:
        inputs=trace((oracle.parent/'inputs.txt').read_text());actual=trace(oracle.read_text());ports=json.loads((oracle.parent/'ports.json').read_text())
        if len(actual)!=19606 or [t for t,v in actual]!=[int(t) for t in (oracle.parent/'samples.txt').read_text().splitlines()]:raise ValueError('Native history denominator or sample binding changed')
        list(windows(inputs,actual,ports))
    except (OSError,ValueError) as e:return fail('INFRA_FAILURE',str(e))
    try:r=compare(inputs,actual,predictions,ports)
    except ValueError as e:return fail('MODEL_EXECUTION_FAILED',str(e))
    except RuntimeError as e:return fail('INFRA_FAILURE',str(e))
    if r['total_points']!=19555:return fail('INFRA_FAILURE','Native effective denominator drift')
    return r
