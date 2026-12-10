"""Sampling-aware finite-history port scorer; no reference-period liveness deadline."""
import gzip,json,re
from collections import Counter
from pathlib import Path

SELECT=[format(255^(1<<i),'08b') for i in range(8)]
def split(bits):
    assert re.fullmatch('[01xz]{27}',bits)
    return bits[1:9],bits[0]+bits[9:15],bits[15:26],bits[26]

def glyph_for(digit,glyph):
    assert re.fullmatch('[01xz]{15}',glyph)
    g=lambda n:glyph[14-n]
    if digit==0:return g(0)+'0'+g(3)+g(5)+g(8)+g(10)+g(13)
    if digit in [1,6,7]:return '1111110'
    if digit==2:return '1110001'
    if digit==3:return '0111000'
    if digit==4:return g(1)+g(2)+g(4)+g(6)+'0'+g(11)+'0'
    if digit==5:return '100'+g(7)+g(9)+g(12)+g(14)
    raise AssertionError(digit)

def observations(path):
    finished=False
    with gzip.open(path,'rt') as f:
        for line in f:
            if line.startswith('D_OUT '):
                _,t,b=line.split();yield int(t),b
            if line.strip()=='D_REPLAY_COMPLETE':finished=True
    assert finished,'Missing normal replay completion'

def score(trusted_path,observed,inputs):
    events=[(int(t),b) for t,b in (line.split() for line in Path(inputs).read_text().splitlines())]
    events_index=0;reset_time=None;last_digit=None;epoch=None;epochs=[]
    previous_time=None;previous_reset=None;previous_an=None;witness=[];complete_cycle_witness=False;seen_digits=set()
    total=bad=diagnostic=0;reasons=Counter();first=[];last_time=-1
    with gzip.open(trusted_path,'rt') as f:
        for t,bits in observed:
            assert t>last_time;last_time=t
            raw=next(f,None);assert raw is not None,'Extra candidate samples'
            want=json.loads(raw);assert want['time_ps']==t,'Missing/reordered candidate sample'
            reset_since_previous=False
            while events_index<len(events) and events[events_index][0]<=t:
                et,eb=events[events_index]
                if eb[0]=='0':reset_time=et;reset_since_previous=True
                events_index+=1
            an,seg,led,p=split(bits);wa,ws,wl,wp=split(want['outputs'])
            total+=1;diagnostic+=bits!=want['outputs'];errors=[]
            if led!=wl or any(c not in '01' for c in led):errors.append('controller_led_history')
            if p!='1':errors.append('decimal_point')
            if want['reset_pin']=='0':
                if epoch is not None:epochs.append(epoch);epoch=None
                last_digit=None;witness=[]
                # Scan reset is synchronous; do not grade phase-dependent held output before its first edge.
                assert reset_time is not None
                next_edge=5000+((max(0,reset_time-5000)+9999)//10000)*10000
                if t>=next_edge and (an!='11111111' or seg!='1111111'):errors.append('reset_blanking')
            else:
                if epoch is None:epoch=dict(points=0,bad=0,seen=set(),reference_seen=set(),first_time=t,last_time=t)
                epoch['points']+=1;epoch['last_time']=t
                if wa in SELECT:epoch['reference_seen'].add(SELECT.index(wa))
                if an in SELECT:
                    digit=SELECT.index(an);epoch['seen'].add(digit)
                    seen_digits.add(digit)
                    # Only source-clock edges between observations can advance the scan.
                    # A sparse observation can legitimately skip intermediate digits.
                    if previous_time is not None and previous_reset=='1' and not reset_since_previous:
                        edge_index=lambda tt:max(0,(tt-5000)//10000+1)
                        available_edges=edge_index(t)-edge_index(previous_time)
                        if previous_an in SELECT:
                            prior_digit=SELECT.index(previous_an)
                            if (digit-prior_digit)%8>available_edges:errors.append('cyclic_selection_order')
                        elif previous_an=='11111111' and digit+1>available_edges:
                            errors.append('first_selection')
                    if not witness or digit!=witness[-1]:
                        if witness and digit==(witness[-1]+1)%8:witness.append(digit)
                        else:witness=[digit]
                        if len(witness)>=8:complete_cycle_witness=True
                    last_digit=digit
                    expected=glyph_for(digit,want['registered_glyph_diagnostic'])
                    assert all(c in '01' for c in expected),'Oracle glyph undefined in scored selected digit'
                    if seg!=expected or any(c not in '01' for c in seg):errors.append('selected_digit_glyph')
                elif an=='11111111' and last_digit is None:
                    if seg!='1111111':errors.append('startup_blanking')
                else:errors.append('invalid_or_missing_selection')
            previous_time=t;previous_reset=want['reset_pin'];previous_an=an
            if errors:
                bad+=1;reasons.update(set(errors))
                if epoch is not None:epoch['bad']+=1
                if len(first)<20:first.append(dict(time_ps=t,errors=errors,actual=bits))
        assert next(f,None) is None,'Incomplete candidate history'
    if epoch is not None:epochs.append(epoch)
    # No finite reference scan establishes a candidate-period deadline. A missing
    # complete cyclic witness is an observability gap, never a numeric failure or
    # a pass. Keep all samples and all display obligations; constants cannot earn
    # a perfect score by matching only their permanently selected glyph.
    missing=[]
    if not complete_cycle_witness:
        missing=[dict(reason='NO_COMPLETE_CYCLIC_DISPLAY_WITNESS',missing_digits=sorted(set(range(8))-seen_digits))]
    assert 0<=bad<=total
    return dict(status=('OBSERVABLE_CONTRACT_FAILURE' if bad else 'INCONCLUSIVE_DISPLAY_OBSERVABILITY' if missing else 'SCOPED_OBSERVATIONS_MATCH'),different_points=bad if not missing else None,observed_mismatch_points=bad,total_points=total,score_eligible=not missing,complete_cycle_witness=complete_cycle_witness,
        strict_phase_diagnostic_different_points=diagnostic,errors=dict(reasons),first_differences=first,
        incomplete_scans=missing,epoch_count=len(epochs),D_READY=False,
        sample_policy='All original instants and four-state display requirements retained; selected-digit glyph, reset/LED history and decimal point checked; impossible transitions bounded only by elapsed source-clock edges; complete cyclic display witness has no golden-period deadline; absent witness makes numeric scoring unavailable rather than candidate failure; strict phase/period/count diagnostic only')
