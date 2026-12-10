import gzip, json, re, sys
from pathlib import Path
"""Public-contract masks for trusted native-oracle D histories.
The candidate never supplies masks. Missing predictions are format failures even
when the public data window is unconstrained. No candidate-X masking is used.
"""
from bisect import bisect_right

def unpack(bits, ports):
 result={};offset=0
 for p in ports:
  result[p['name']]=bits[offset:offset+p['width']].lower();offset+=p['width']
 if offset!=len(bits):raise ValueError('history width mismatch')
 return result

def masks(config,history):
 top=config['dut_top'];ports=[p for p in config['model_interface']['ports'] if p['direction'] in ('Out','InOut')]
 events=[];prev_clk='0';released=0;established=False;reset_seen=False
 for stamp,bits in history.get('inputs',[]):
  vals=unpack(bits,history['input_ports'])
  clk=vals.get('clk',vals.get('clk_i','0'))
  rising=clk=='1' and prev_clk=='0'
  if top=='dpc_5x5':
   if vals['reset_n']=='0':released=0
   elif rising:released+=1
  if top=='Decryption':
   ctr=int(vals['counter'],2);mx=int(vals['maxRound'],2);base=mx if mx in (10,12) else 14
   if rising and ctr<(2*mx)%64:
    if not base<=ctr<=2*base:established=False
    elif ctr==mx:established=True
  if top=='xgmii_pcs_10g_tx' and rising and vals['nreset']=='0':reset_seen=True
  events.append((stamp,vals.copy(),released,established,reset_seen));prev_clk=clk
 times=[v[0] for v in events];result={}
 for stamp,bits in history['outputs']:
  idx=bisect_right(times,stamp)-1
  if idx<0:raise ValueError('output precedes input history')
  _,vals,released,established,reset_seen=events[idx];actual=unpack(bits,ports);mask=''
  for p in ports:
   name=p['name'];active=True;known_only=False
   if top=='fpnew_fma' and name in ('result_o','status_o','tag_o','mask_o','aux_o'):active=actual['out_valid_o']=='1'
   elif top=='Decryption' and name=='out':
    ctr=int(vals['counter'],2);mx=int(vals['maxRound'],2);base=mx if mx in (10,12) else 14
    active=ctr==mx or (established and base<=ctr<=2*base)
   elif top=='dpc_5x5' and name=='o_data':active=released>=16
   elif top=='xgmii_pcs_10g_tx':
    active=reset_seen;known_only=name=='data_o'
   mask+=''.join('1' if active and (not known_only or bit in '01') else '0' for bit in actual[name])
  result[stamp]=mask
 return result

def compare_inout(config,history,predictions):
 mask_by_time=masks(config,history);bad=[];bits=0
 for stamp,actual in history['outputs']:
  actual=actual.lower();expected=predictions.get(stamp);mask=mask_by_time[stamp];bits+=mask.count('1')
  if expected is None or len(expected)!=len(actual) or any(m=='1' and a!=b for a,b,m in zip(actual,(expected or '').lower(),mask)):
   bad.append({'time_ps':stamp,'actual':actual,'predicted':expected,'mask':mask})
 return {'different_points':len(bad),'total_points':len(history['outputs']),'compared_bits':bits,'first_mismatch':bad[0] if bad else None,'invalid_output_policy':'repair85-046-049-public-input-history-v1'}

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
