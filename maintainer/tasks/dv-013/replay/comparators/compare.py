import gzip,hashlib,json,re,sys
from pathlib import Path
def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()
def compare_replays(golden_directory,model_directory,kind,variant_count,ports=None):
    total=different=0
    first=None
    port_events={}
    hashes=[]
    for variant in range(variant_count):
        actual_path=golden_directory/f'variant{variant}.outputs'
        model_path=model_directory/f'variant{variant}.outputs'
        actual_lines=actual_path.read_text().splitlines()
        predicted_lines=model_path.read_text().splitlines()
        if len(actual_lines)!=len(predicted_lines): raise ValueError('Replay length mismatch')
        hashes.append({'variant':variant,'golden_sha256':digest(actual_path),'model_sha256':digest(model_path)})
        for sample,(actual,predicted) in enumerate(zip(actual_lines,predicted_lines)):
            changed=[]
            if re.search('[xz]',actual+predicted,re.I): changed=['unknown_output']
            else:
                delta=int(actual,16)^int(predicted,16)
                offset=0
                for port in ports or []:
                    if port['direction']!='output': continue
                    width=32 if port['width']=='Dw' else port['width']
                    if (delta>>offset)&((1<<width)-1): changed.append(port['name'])
                    offset+=width
                if delta and not changed: changed=['packed_output']
            total+=1
            if changed:
                different+=1
                for name in changed: port_events[name]=port_events.get(name,0)+1
                if first is None: first={'variant':variant,'sample':sample,'ports':changed,'golden':actual,'model':predicted}
    return {'status':'PASS' if different==0 else 'FAIL','different_sampling_points':different,'total_sampling_points':total,'port_difference_events':port_events,'first_difference':first,'trace_hashes':hashes,'comparison_point':'all native outputs at one stable before-edge, after-edge, falling-edge, or reset-pulse observation for one parameter variant'}
request = json.loads(Path(sys.argv[1]).read_text())
trusted = Path(request['trusted'])
execution = Path(request['execution'])
with gzip.open(execution / 'simulation-console.log.gz', 'rt') as stream:
    log = stream.read()
if 'DVBENCH_REPLAY_COMPLETED' not in log or '$finish' not in log:
    raise ValueError('Replay incomplete')
metadata = json.loads((trusted / 'metadata.json').read_text())
result = compare_replays(trusted, execution / 'build', metadata['kind'], metadata['variants'], metadata['ports'])
result['total_points'] = result['total_sampling_points']
result.update(status='EVALUATED', different_points=result['different_sampling_points'])
print(json.dumps(result))
