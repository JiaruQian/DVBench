import gzip, json, re, sys
from pathlib import Path
from reorder_compare import compare as reorder_compare, unpack
def masks(task, history):
    ins=history['inputs'];event=0;prev={};known=False;wp=rp=0;full=False;empty=True;written=[False]*16
    counts=[None,None];reads=[0,0];writes=[0,0];initialized=[[False,False],[False,False]];occupied=None;metadata=False
    for stamp,actual in history['outputs']:
        while event<len(ins) and ins[event][0]<=stamp:
            pin=unpack(ins[event][1],history['input_ports']);event+=1
            rising=lambda n:pin.get(n)=='1' and prev.get(n) in ('0','x','z')
            if task=='dv-023':
                # First reset establishes state; storage initialization persists.
                reset=pin['rst']=='1'
                if reset and prev.get('rst')!='1':wp=rp=0;full=False;empty=True;known=True
                if known:
                    wr=rising('w_clk');rd=rising('r_clk');we=pin['we']=='1';re_=pin['re']=='1'
                    put=we and not full;get=re_ and not empty;nwp=(wp+put)%16;nrp=(rp+get)%16
                    if wr and put:written[wp]=True
                    if reset:wp=rp=0;full=False;empty=True
                    else:
                        if wr:
                            if we and re_:
                                if full:full=False
                                elif empty:empty=False
                            elif we:
                                if put:empty=False
                                if nwp==rp:full=True
                            elif re_:
                                if get:full=False
                                if wp==nrp:empty=True
                            wp=nwp
                        if rd:rp=nrp
            elif task=='dv-024' and rising('clock'):
                for q,iv,ready in [(0,'auto_in_a_valid','auto_out_a_ready'),(1,'auto_out_d_valid','auto_in_d_ready')]:
                    put=counts[q] is not None and counts[q]<2 and pin[iv]=='1'
                    get=counts[q] is not None and counts[q]>0 and pin[ready]=='1'
                    if put:initialized[q][writes[q]]=True
                    if pin['reset']=='1':counts[q]=0;reads[q]=writes[q]=0
                    elif counts[q] is not None:
                        counts[q]+=int(put)-int(get);writes[q]=(writes[q]+put)%2;reads[q]=(reads[q]+get)%2
            elif task=='dv-025' and rising('clock'):
                put=occupied is False and pin['auto_in_a_valid']=='1'
                get=occupied is True and pin['auto_in_d_ready']=='1'
                if put:metadata=True
                if pin['reset']=='1':occupied=False
                elif put:occupied=True
                elif get:occupied=False
            prev=pin
        parts=[]
        for port in history['output_ports']:
            n=port['name'];valid=True
            if task=='dv-023' and n=='rdata':valid=known and not empty and written[rp]
            if task=='dv-024' and n.startswith('auto_out_a_bits_'):valid=initialized[0][reads[0]]
            if task=='dv-024' and n.startswith('auto_in_d_bits_'):valid=initialized[1][reads[1]]
            if task=='dv-025' and n in ('auto_in_d_bits_opcode','auto_in_d_bits_size','auto_in_d_bits_source'):valid=metadata
            parts.append(('1' if valid else '0')*port['width'])
        yield stamp,''.join(parts)
def compare(task,cfg,h,pred):
    if task=='dv-022':return reorder_compare(cfg,h,pred)
    mask_by_time=dict(masks(task,h));bad=[];bits=0
    for stamp,act in h['outputs']:
        mask=mask_by_time[stamp];ex=pred.get(stamp);bits+=mask.count('1')
        if ex is None or len(ex)!=len(act) or any(m=='1' and a!=b for a,b,m in zip(act,ex or '',mask)):bad.append(dict(time_ps=stamp,actual=act,predicted=ex,mask=mask))
    return dict(total_points=len(h['outputs']),different_points=len(bad),compared_bits=bits,first_mismatch=bad[0] if bad else None,policy='input-history-definedness-four-state-v1')
def compare_inout(config, history, predictions):
    return compare(config['task_id'], config, history, predictions)
request = json.loads(Path(sys.argv[1]).read_text())
trusted = Path(request['trusted'])
history = json.loads((trusted / 'history.json').read_text())
with gzip.open(Path(request['execution']) / 'simulation-console.log.gz', 'rt') as stream:
    text = stream.read()
if 'D_REPLAY_COMPLETE' not in text or '$finish' not in text:
    raise ValueError('Replay did not finish')
rows = [(int(stamp), bits.lower()) for stamp, bits in re.findall(r'^D_OUT (\d+) ([01xXzZ]+)$', text, re.M)]
if [stamp for stamp, bits in rows] != [stamp for stamp, bits in history['outputs']]:
    raise ValueError('Missing, extra, duplicated or reordered model observations')
result = dict(status='EVALUATED', **compare_inout(request['task_config'], history, dict(rows)))
print(json.dumps(result))
