"""D comparison policy for the fixed dv-022 native interface (R03/R05/R06)."""
import bisect
COUNTS=('MAIN_DATA_EN','SG_RX_DATA_EN','SG_TX_DATA_EN')
CONTROLS=COUNTS+tuple(group+'_'+kind for group in ('MAIN','SG_RX','SG_TX') for kind in ('DONE','ERR'))
def unpack(value,ports):
    result={};offset=0
    for p in ports:
        name=p.get('name',p.get('port'));result[name]=value[offset:offset+p['width']];offset+=p['width']
    assert offset==len(value)
    return result
def compare(config,history,predictions):
    ports=history['output_ports'];inputs=history['inputs'];times=[x[0] for x in inputs]
    started=False;bad=[];bits=0;active=0
    event=0;last_clock=None;cycle=0;due=None;reset=False
    for stamp,actual in history['outputs']:
        ap=unpack(actual,ports);expected=predictions.get(stamp)
        ep=unpack(expected,ports) if expected is not None and len(expected)==len(actual) else None
        index=bisect.bisect_right(times,stamp)-1
        assert index>=0
        pin=unpack(inputs[index][1],history['input_ports'])
        while event<len(inputs) and inputs[event][0]<=stamp:
            ip=unpack(inputs[event][1],history['input_ports'])
            if ip['CLK']=='1' and last_clock=='0':
                cycle+=1;reset=ip['RST']=='1'
                if reset:due=None
                elif not started:
                    if ip['VALID']=='1' and int(ip['TAG'],2)==0 and (ip['DONE']=='1' or ip['ERR']=='1'):due=cycle+10
                    if due is not None and cycle>=due:started=True
            last_clock=ip['CLK'];event+=1
        count_text=''.join(ap[n] for n in COUNTS)
        known=set(count_text)<={'0','1'}
        count=sum(int(count_text[n:n+3],2) for n in range(0,len(count_text),3)) if known else None
        if known and count and not reset:active+=1
        mismatch=[]
        for p in ports:
            n=p.get('name',p.get('port'));width=p['width'];mask='1'*width
            if n=='ENG_DATA':
                if count is not None and 0<=count<=4:mask='0'*(width-32*count)+'1'*(32*count)
                elif not started and not reset:mask='0'*width
            elif n in CONTROLS and not started and not reset:mask='0'*width
            bits+=mask.count('1')
            if ep is None or any(m=='1' and a!=e for a,e,m in zip(ap[n],ep[n],mask)):mismatch.append(n)
        if mismatch:bad.append(dict(time_ps=stamp,ports=mismatch))
    return dict(different_points=len(bad),total_points=len(history['outputs']),compared_bits=bits,active_points=active,first_mismatch=bad[0] if bad else None,policy='reorder_queue_native_valid_dw_v2')
