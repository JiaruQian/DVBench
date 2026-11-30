import gzip,hashlib,json,re,sys
from pathlib import Path
def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()
def compare_replays(golden_directory, model_directory, kind, variant_count):
    total=0
    different=0
    first=None
    ports={}
    trace_hashes=[]
    names=['imd_val_d_o','imd_val_we_o','adder_result_o','adder_result_ext_o','result_o','comparison_result_o','is_equal_result_o'] if kind=='alu' else ['a_tready','b_tready','p_tdata','p_tlast','p_tvalid']
    for variant in range(variant_count):
        actual_path=golden_directory/f'variant{variant}.outputs'
        model_path=model_directory/f'variant{variant}.outputs'
        actual_lines=actual_path.read_text().splitlines()
        model_lines=model_path.read_text().splitlines()
        if len(actual_lines)!=len(model_lines): raise ValueError('Replay length mismatch')
        trace_hashes.append({'variant':variant,'golden_sha256':digest(actual_path),'model_sha256':digest(model_path)})
        for sample,(actual_line,model_line) in enumerate(zip(actual_lines,model_lines)):
            if kind=='multiply' and sample==0: continue
            actual=actual_line.split()
            predicted=model_line.split()
            changed=[]
            for index,name in enumerate(names):
                if kind=='multiply' and name in ('p_tdata','p_tlast') and actual[-1]!='1': continue
                if actual[index]!=predicted[index] or re.search('[xz]',predicted[index],re.I):
                    ports[name]=ports.get(name,0)+1
                    changed.append(name)
            total+=1
            if changed:
                different+=1
                if first is None: first={'variant':variant,'sample':sample,'ports':changed,'golden':actual_line,'model':model_line}
    return {'different_sampling_points':different,'total_sampling_points':total,'port_difference_events':ports,'first_difference':first,
            'trace_hashes':trace_hashes,'comparison_point':'one stable observation of all valid outputs for one parameter variant',
            'status':'PASS' if different==0 else 'FAIL'}
request = json.loads(Path(sys.argv[1]).read_text())
trusted = Path(request['trusted'])
execution = Path(request['execution'])
with gzip.open(execution / 'simulation-console.log.gz', 'rt') as stream:
    log = stream.read()
if 'DVBENCH_REPLAY_COMPLETED' not in log or '$finish' not in log:
    raise ValueError('Replay incomplete')
metadata = json.loads((trusted / 'metadata.json').read_text())
result = compare_replays(trusted, execution / 'build', metadata['kind'], metadata['variants'])
result['total_points'] = result['total_sampling_points']
result.update(status='EVALUATED', different_points=result['different_sampling_points'])
print(json.dumps(result))
