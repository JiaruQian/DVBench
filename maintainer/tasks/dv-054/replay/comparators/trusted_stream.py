"""Independent public handshake state; no candidate- or golden-controlled mask."""
import json,re
from pathlib import Path

def decode(bits,ports):
    if len(bits)!=sum(p['width'] for p in ports) or re.fullmatch('[01xz]+',bits.lower()) is None:raise ValueError('Malformed observation')
    result={};offset=0
    for p in ports:result[p['name']]=bits[offset:offset+p['width']].lower();offset+=p['width']
    return result

def public_windows(history):
    stage0=stage1=None;previous={};current={};index=0;inputs=history['inputs'];pipelined=history['profile']=='original_pipe2'
    for stamp,bits in history['outputs']:
        while index<len(inputs) and inputs[index][0]<=stamp:
            t,drive=inputs[index];current=decode(drive,history['input_ports'])
            if any(set(v)-set('01') for v in current.values()):raise ValueError('Unknown input outside public domain')
            if int(current['op_i'],2)>3 or int(current['rnd_mode_i'],2)>5:raise ValueError('Unsupported public arithmetic domain')
            if pipelined:
                if current['rst_ni']=='0':stage0=stage1=False
                elif previous.get('clk_i')=='0' and current['clk_i']=='1':
                    if stage0 is None or stage1 is None:raise ValueError('No asynchronous initialization')
                    r1=not stage1 or current['out_ready_i']=='1';r0=not stage0 or r1
                    old=stage0
                    if current['flush_i']=='1':stage0=stage1=False
                    else:
                        if r1:stage1=old
                        if r0:stage0=current['in_valid_i']=='1'
            previous=current;index+=1
        if not current:raise ValueError('Missing preceding input')
        if pipelined:
            if stage0 is None or stage1 is None:raise ValueError('Undefined pipeline startup')
            ready=not stage0 or not stage1 or current['out_ready_i']=='1'
            valid=stage1;busy=stage0 or stage1 or current['in_valid_i']=='1'
        else:ready=current['out_ready_i']=='1';valid=busy=current['in_valid_i']=='1'
        yield dict(in_ready_o=str(int(ready)),out_valid_o=str(int(valid)),busy_o=str(int(busy)),extension_bit_o='1')

def assess(output,oracle,result):
    output=Path(output);oracle=Path(oracle)
    def fail(status,reason):return dict(status=status,different_points=None,total_points=None,reason=reason)
    if result.get('status')=='INFRA_FAILURE':return fail('INFRA_FAILURE','Worker service failure')
    if result.get('compile_exit_code')!=0:return fail('MODEL_COMPILE_FAILED','Compile failure')
    if result.get('simulation_exit_code')!=0:return fail('MODEL_EXECUTION_FAILED','Runtime failure')
    text=(output/'simulation-console.log').read_text()
    if len(re.findall(r'^D_REPLAY_COMPLETE\s*$',text,re.M))!=1 or '$finish' not in text:return fail('MODEL_EXECUTION_FAILED','No unique normal finish')
    history=json.loads((oracle.parent/'history.json').read_text());history['profile']=json.loads((oracle.parent/'profile.json').read_text())['profile'];outputs=history['outputs'];ports=history['output_ports'];lines=[l for l in text.splitlines() if l.startswith('D_OUT')]
    if len(lines)!=len(outputs):return fail('MODEL_EXECUTION_FAILED','Missing/extra observations')
    total=bad=compared=masked=0;first=[]
    try:
        for line,(stamp,bits),expected in zip(lines,outputs,public_windows(history)):
            m=re.fullmatch(r'D_OUT (\d+) ([01xXzZ]+)',line)
            if not m or int(m[1])!=stamp:return fail('MODEL_EXECUTION_FAILED','Malformed/reordered observation')
            try:prediction=decode(m[2],ports)
            except ValueError as e:return fail('MODEL_EXECUTION_FAILED',str(e))
            golden=decode(bits,ports)
            if any(golden[k]!=v for k,v in expected.items()):return fail('INFRA_FAILURE','Public input-derived handshake does not match captured currentRTL')
            wrong=[]
            for p in ports:
                name=p['name'];active=name in expected or expected['out_valid_o']=='1'
                if not active:masked+=p['width'];continue
                if set(golden[name])-set('01'):return fail('INFRA_FAILURE','Unexpected golden X in valid output')
                compared+=p['width']
                if prediction[name]!=golden[name]:wrong.append(name)
            total+=1;bad+=bool(wrong)
            if wrong and len(first)<8:first.append(dict(time_ps=stamp,ports=wrong))
    except ValueError as e:return fail('INFRA_FAILURE',str(e))
    native=40744 if history['profile']=='default_logic' else 40806
    if total!=native:return fail('INFRA_FAILURE','Native denominator drift')
    return dict(status='EVALUATED',different_points=bad,total_points=total,compared_bits=compared,masked_bits=masked,excluded_points=0,first_mismatches=first,comparison='All native groups; public input-only valid/ready/busy state; extension always1. Data/sidebands masked only while input-derived valid0. Candidate X never wildcard.')
