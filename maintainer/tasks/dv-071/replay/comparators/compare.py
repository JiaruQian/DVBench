import gzip, json, re, sys
from pathlib import Path
def compare_inout(config,history,predictions):
    ports=[port for port in config['model_interface']['ports'] if port['direction'] in ('Out','InOut')]
    width=sum(port['width'] for port in ports)
    bad=[]
    bits=0
    for stamp,actual in history['outputs']:
        expected=predictions.get(stamp)
        actual_by_port={}
        offset=0
        for port in ports:
            actual_by_port[port['name']]=actual[offset:offset+port['width']]
            offset+=port['width']
        mask=''
        for port in ports:
            name=port['name']
            valid=True
            if name in config.get('output_validity',{}):
                policy=config['output_validity'][name]
                assert set(policy)=={'valid_port','equals'} and policy['valid_port'] in actual_by_port
                assert policy['equals'] in ('0','1') and len(actual_by_port[policy['valid_port']])==1
                valid=actual_by_port[policy['valid_port']]==policy['equals']
            elif config['dut_top']=='fifo' and name=='rdata': valid=actual_by_port['empty']=='0'
            elif config['dut_top']=='gnn_0_control_s_axi' and name=='RDATA': valid=actual_by_port['RVALID']=='1'
            elif config['dut_top']=='HLS_cdp_ocvt' and name=='chn_data_out_rsc_z': valid=actual_by_port['chn_data_out_rsc_lz']=='1'
            elif config['dut_top']=='decoder_top' and name in ('R_out','G_out','B_out'): valid=actual_by_port['dec_done']=='1'
            if config['dut_top']=='lm32_dcache' and name in ('load_data','refill_address'):
                mask+=''.join('1' if value in '01' else '0' for value in actual_by_port[name])
            else:
                mask+=('1' if valid else '0')*port['width']
        bits+=mask.count('1')
        if expected is None or len(expected)!=width or any(mask_bit=='1' and left!=right for left,right,mask_bit in zip(actual,expected or '',mask)):
            bad.append({'time_ps':stamp,'actual':actual,'predicted':expected})
    return {'different_points':len(bad),'total_points':len(history['outputs']),'compared_bits':bits,'first_mismatch':bad[0] if bad else None,'invalid_output_policy':'Native public validity; exact four-state comparison includes resolved inout hdata with the explicit host peer driver.'}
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
