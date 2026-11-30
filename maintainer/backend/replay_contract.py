import importlib
import importlib.util
from pathlib import Path
import resource
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
resource.setrlimit(resource.RLIMIT_AS, (8 * 1024 ** 3, 8 * 1024 ** 3))
resource.setrlimit(resource.RLIMIT_CPU, (120, 120))
resource.setrlimit(resource.RLIMIT_NOFILE, (1024, 1024))

from common import load, save
from evaluation_repairs import repair_model_contract
from replay import asset

task, submission, output = (Path(value) for value in sys.argv[1:])
root = task / 'replay'
manifest = load(root / 'manifest.json')
config = load(task / 'task.json')
module = importlib.import_module('model_contract')
if config['task_id'] == 'dv-077':
    validator = output / 'native_contract_077.py'
    validator.write_bytes(asset(root, manifest['contract_validator']))
    types = output / 'public-types'
    types.mkdir()
    (types / 'meta_package.sv').write_bytes(asset(root, manifest['public_sources']['types/meta_package.sv']))
    spec = importlib.util.spec_from_file_location('native_contract_077', validator)
    validator_module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(validator_module)
    contract = validator_module.preflight(submission, config['model_interface'], types, module.slang())
else:
    if config['task_id'] in ('dv-017', 'dv-044', 'dv-046'):
        validator = output / 'profile_contract.py'
        validator.write_bytes(asset(root, manifest['contract_validator']))
        spec = importlib.util.spec_from_file_location('profile_contract', validator)
        validator_module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(validator_module)
        if config['task_id'] == 'dv-044':
            contract = validator_module.preflight(submission, config['model_interface'])
        else:
            contract = repair_model_contract(module, config['task_id'], output)(submission, config['model_interface'])
            if contract['status'] == 'PASS':
                contract = validator_module.check_profiles(submission, config if config['task_id'] == 'dv-017' else manifest['profiles'])
    else:
        contract = repair_model_contract(module, config['task_id'], output)(submission, config['model_interface'])
save(output / 'model-contract.json', contract)
