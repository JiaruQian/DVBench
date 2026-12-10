import json
from pathlib import Path
import tempfile
import unittest
import sys
from types import SimpleNamespace
from unittest.mock import patch
ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / 'maintainer/backend'), str(ROOT / 'maintainer'), str(ROOT)]
from common import REPOSITORY, CATALOG_VERSION, catalog_entry, task_for_state, bind_public_result, load
from compiler import flags
from feedback import register
from service import dispatch

class TaskIdentityTests(unittest.TestCase):
    def test_transport_rejects_unversioned_clients_and_adapters(self):
        config = {'adapter_argv': ['/trusted/adapter']}
        request = dict(protocol='dvbench-rpc-1', request_id='control', operation='doctor', payload={})
        with patch('service.subprocess.run') as execute:
            with self.assertRaisesRegex(ValueError, 'Client catalog version mismatch'):
                dispatch(config, request)
            execute.assert_not_called()
        request['catalog_version'] = CATALOG_VERSION
        for version in (None, 'pre-v1.0', CATALOG_VERSION):
            response = dict(request_id='control', result={}, catalog_version=version)
            with patch('service.subprocess.run', return_value=SimpleNamespace(
                    returncode=0, stdout=json.dumps(response).encode())):
                if version == CATALOG_VERSION:
                    self.assertEqual(dispatch(config, request), response)
                else:
                    with self.assertRaisesRegex(ValueError, 'adapter catalog version mismatch'):
                        dispatch(config, request)

    def test_all_public_and_historical_bindings(self):
        catalog = load(REPOSITORY / 'catalog.json')
        self.assertEqual([r['task_id'] for r in catalog], [f'dv-{i:03d}' for i in range(1, 96)])
        self.assertEqual(len({r['runtime_id'] for r in catalog}), 95)
        self.assertEqual([r['level'] for r in catalog], sorted(r['level'] for r in catalog))
        for row in catalog:
            task = REPOSITORY / 'maintainer/tasks' / row['task_id']
            self.assertEqual(load(task / 'task.json')['task_id'], row['runtime_id'])
            self.assertEqual(load(task / 'replay/manifest.json')['task_id'], row['runtime_id'])
            self.assertTrue((REPOSITORY / row['directory'] / 'instruction.md').is_file())
            self.assertEqual(task_for_state({'task_id': row['runtime_id']}), task)
            self.assertEqual(task_for_state(dict(task_id=row['task_id'], runtime_id=row['runtime_id'], catalog_version=CATALOG_VERSION)), task)

    def test_namespace_collision_and_bad_bindings(self):
        old = task_for_state({'task_id': 'dv-031'})
        self.assertEqual(load(old / 'task.json')['dut_top'], 'BRAM_TDP_24w_256d')
        row = catalog_entry('dv-031')
        new = task_for_state(dict(task_id='dv-031', runtime_id=row['runtime_id'], catalog_version=CATALOG_VERSION))
        self.assertNotEqual(old, new)
        with self.assertRaises(ValueError):
            task_for_state(dict(task_id='dv-031', runtime_id='dv-031', catalog_version=CATALOG_VERSION))
        with self.assertRaises(ValueError):
            task_for_state(dict(task_id='dv-031', catalog_version='unrecognized'))

    def test_registration_pins_runtime(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            row = catalog_entry('dv-031', namespace='runtime')
            register({'state_root': str(root / 'state')}, 'identity-check', row['task_id'], root / 'token')
            state = load(root / 'state/runs/identity-check/run.json')
            self.assertEqual(state['runtime_id'], 'dv-031')
            self.assertEqual(state['catalog_version'], CATALOG_VERSION)
            self.assertEqual(task_for_state(state).name, row['task_id'])

    def test_special_flags_follow_design(self):
        row = catalog_entry('dv-031', namespace='runtime')
        self.assertIn('-cm_libs', flags(load(REPOSITORY / 'maintainer/tasks' / row['task_id'] / 'task.json')))
        self.assertNotIn('-cm_libs', flags(load(REPOSITORY / 'maintainer/tasks/dv-031/task.json')))

    def test_result_keeps_both_identities(self):
        row = catalog_entry('dv-029', namespace='runtime')
        task = REPOSITORY / 'maintainer/tasks' / row['task_id']
        before = (task / 'task.json').read_bytes()
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary)
            (output / 'result.json').write_text(json.dumps({'status': 'FINISHED', 'task_id': 'dv-029'}))
            result = bind_public_result(task, output, {'status': 'FINISHED', 'task_id': 'dv-029'})
            self.assertEqual(result['task_id'], row['task_id'])
            self.assertEqual(result['runtime_id'], 'dv-029')
            self.assertEqual(load(output / 'result.json'), result)
        self.assertEqual(before, (task / 'task.json').read_bytes())

if __name__ == '__main__':
    unittest.main()
