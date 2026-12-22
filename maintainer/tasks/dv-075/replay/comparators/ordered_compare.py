"""Exact fields/compare functions extracted from qualified d_replay.py; trusted side only."""
def fields(bits,ports):
 out={};i=0
 for p in ports:out[p['name']]=bits[i:i+p['width']];i+=p['width']
 assert i==len(bits),(i,len(bits));return out

def compare(t,events,pred,ins,outs):
 mismatches=[];n=0;bits_checked=0;valid_samples=0;v={};prior={};remaining=None;valid=False;age=None;done=False;controls={'ignored_invalid_changes':0,'detected_valid_changes':0}; oi=0; reset_seen=False
 for kind,tm,bits in events:
  if kind=='I':
   v=fields(bits,ins)
   if t=='dv-075' and v['aresetn']=='0':reset_seen=True
   if t=='dv-072':
    if v['rst_n']=='0':remaining=None;valid=False
    elif v['clk']=='1' and prior.get('clk')!='1':
     if remaining is not None:
      remaining-=1
      if remaining==0:remaining=None;valid=True
     elif v['des_encipher_en']=='1' or v['des_decipher_en']=='1':remaining=17 if v['des_encipher_en']=='1' else 32;valid=False
   if t=='dv-074':
    if v['reset']=='0':age=None;done=False
    elif v['clk']=='1' and prior.get('clk')!='1':
     done=False
     if age is None:
      if v['start']=='1':age=0
     else:
      age+=1
      if age==46:done=True;age=None
   prior=v.copy();continue
  actual=fields(bits,outs);pt,pr=pred[oi];oi+=1;assert pt==tm;
  if t=='dv-075' and not reset_seen:continue
  expected=fields(pr,outs);mask={p['name']:'1'*p['width'] for p in outs}
  if t=='dv-072' and not valid:mask['desc_result']='0'*64
  if t=='dv-074' and not done:
   for k in ['sqrt_proNorm_sig','sqrt_proNorm_exp','uf']:mask[k]='0'*len(mask[k])
  if t=='dv-071' and actual['gmii_tx_en']!='1':mask['gmii_txd']='0'*8
  if t=='dv-075':
   # Golden validity controls only the AR payload mask, never the whole sample.
   # ARVALID, valid stream data and stalled valid requests remain checked.
   if v['aresetn']=='0' or actual['axi_m_arvalid']=='0':
    for k in ['axi_m_araddr','axi_m_arlen']:mask[k]='0'*len(mask[k])
   if actual['dout_tvalid']!='1':
    for k in ['dout_tdata','dout_tkeep','dout_tlast']:mask[k]='0'*len(mask[k])
   else:mask['dout_tdata']=''.join('1'*8 if bit=='1' else '0'*8 for bit in actual['dout_tkeep'])
  selected=''.join(mask[p['name']] for p in outs); n+=1;bits_checked+=selected.count('1');valid_samples+=int('0' not in selected)
  diff=[i for i,(a,b,m) in enumerate(zip(bits,pr,selected)) if m=='1' and a!=b]
  if diff and len(mismatches)<10:mismatches.append(dict(time_ps=tm,actual=bits,predicted=pr,mask=selected))
  # Paired controlled perturbations exercise the exact bit selector.
  for want,key in [('1','detected_valid_changes'),('0','ignored_invalid_changes')]:
   if want in selected:
    j=selected.index(want); altered=list(bits);altered[j]='1' if bits[j]!='1' else '0'
    observed=any(a!=b and m=='1' for a,b,m in zip(bits,altered,selected))
    assert observed==(want=='1');controls[key]+=1
  yield dict(different=bool(diff),point=n,bits_checked=bits_checked,valid_samples=valid_samples,examples=mismatches,controls=controls)
