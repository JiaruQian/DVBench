"""D comparison using a separately supplied trusted reference replay for validity.
Candidate predictions never define their own comparison mask.
"""
def compare(task_id,history,candidate,trusted):
 ports=history['output_ports'];offsets={};n=0
 for p in ports:offsets[p['name']]=(n,n+p['width']);n+=p['width']
 bad=[];bits=0;raw=0
 for stamp,actual in history['outputs']:
  oracle=trusted.get(stamp);pred=candidate.get(stamp)
  if oracle is None or len(oracle)!=n:raise ValueError('Missing trusted validity replay')
  op={k:oracle[a:b] for k,(a,b) in offsets.items()};mask=[]
  for p in ports:
   name=p['name'];a,b=offsets[name]
   if task_id=='dv-057':enabled=[True]*p['width'] if name=='valid' else [op['valid']=='1']*p['width']
   elif task_id=='dv-059':
    if name=='cipher_o':enabled=[op['cipher_valid_o']=='1']*p['width']
    elif name=='tag_o':enabled=[op['end_o']=='1' and x in '01' for x in op[name]]
    else:enabled=[x in '01' for x in op[name]]
   elif task_id=='dv-095':
    flags={'m_axis_c_tdata':'m_axis_c_tvalid','s_axil_rdata':'s_axil_rvalid'}
    actual_ports={k:actual[a:b] for k,(a,b) in offsets.items()}
    if any(actual_ports[f] not in ['0','1'] for f in flags.values()):raise ValueError('Golden validity flag unknown')
    enabled=[name not in flags or actual_ports[flags[name]]=='1']*p['width']
   else:raise ValueError(task_id)
   mask.extend(enabled)
  bits+=sum(mask);raw+=actual!=pred
  if pred is None or len(pred)!=n or any(m and a!=p for a,p,m in zip(actual,pred,mask)):
   bad.append(dict(time_ps=stamp,actual=actual,predicted=pred))
 return dict(status='EVALUATED',different_points=len(bad),total_points=len(history['outputs']),compared_bits=bits,raw_different_points=raw,first_mismatch=bad[0] if bad else None,validity_source='separate trusted reference replay, never candidate output')
