import re,gzip
def read_trace(out, expected_history):
    p=out/'simulation-console.log';gz=out/'simulation-console.log.gz'
    log=p.read_text() if p.exists() else gzip.open(gz,'rt').read()
    match=re.search(r'D_REPLAY_COMPLETED samples=(\d+) end_ps=(\d+)',log)
    assert match and '$finish' in log and not re.search(r'(?:Error|Fatal):',log)
    observed=(out/'build/observed-inputs.txt').read_bytes()
    assert observed==expected_history, 'Applied external history differs'
    rows=[]
    for line in (out/'build/outputs.txt').read_text().splitlines():
        index,stamp,value=line.split();index=int(index);stamp=int(stamp)
        assert stamp==index*5000+1000, (index,stamp)
        assert re.fullmatch('[01xz]+',value)
        rows.append((index,value))
    # First sample is 1ns after the first rising edge with reset low (6ns).
    total=int(match[1]);assert rows and rows[0][0]==1 and total>1000000
    assert all(a[0]<z[0] for a,z in zip(rows,rows[1:]))
    return total,rows

def compare(golden, model, cfg, history_data):
    total,g=golden;other,m=model;assert total==other
    ports=[p for p in cfg['model_interface']['ports'] if p['direction'] in ['Out','InOut']]
    widths=[p['width'] for p in ports]
    gi=mi=0;start=1;different=0;counts={p['name']:0 for p in ports};first=None
    # Reset schedule comes only from the shared two-state input actions.
    reset=[(int(line.split()[0]),line.split()[1][-39]) for line in history_data.decode().splitlines()]
    ri=0;resetn='0'
    while start<=total:
        stop=min(g[gi+1][0] if gi+1<len(g) else total+1,m[mi+1][0] if mi+1<len(m) else total+1)
        # Split at sample index following each external reset transition.
        stamp=start*5000+1000
        while ri<len(reset) and reset[ri][0]<=stamp:
            resetn=reset[ri][1];ri+=1
        if ri<len(reset):
            next_index=max(start+1,(reset[ri][0]-1000+4999)//5000)
            stop=min(stop,next_index)
        gv={};mv={};offset=0
        for p,w in zip(ports,widths):
            gv[p['name']]=g[gi][1][offset:offset+w];mv[p['name']]=m[mi][1][offset:offset+w];offset+=w
        bad=[]
        for name in gv:
            if name in ['s_axi_rdata','s_axi_rresp'] and resetn=='1' and gv['s_axi_rvalid']!='1':continue
            if name=='s_axi_bresp' and resetn=='1' and gv['s_axi_bvalid']!='1':continue
            assert not re.search('[xz]',gv[name]), 'Unexpected Golden X/Z in defined domain: '+name
            if gv[name]!=mv[name]:bad.append(name);counts[name]+=stop-start
        if bad:
            different+=stop-start
            if first is None:first=dict(sample_index=start,time_ps=stamp,ports=bad,golden=gv,model=mv)
        start=stop
        if gi+1<len(g) and start==g[gi+1][0]:gi+=1
        if mi+1<len(m) and start==m[mi+1][0]:mi+=1
    return dict(different_points=different,total_points=total,per_port_different_points=counts,first_mismatch=first)
