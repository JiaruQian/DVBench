import json
from pathlib import Path
import re
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / 'maintainer/backend'), str(ROOT / 'maintainer')]
from native import compile_inputs


class RuntimeDataControls(unittest.TestCase):
    def test_cnn_mount_contains_only_native_initialization_inputs(self):
        task = ROOT / 'maintainer/tasks/dv-057'
        config = json.loads((task / 'task.json').read_text())
        declared = set(config['runtime_data_files'])
        required = set()
        for variant in ('golden', *config['mutants']):
            rtl = task / ('rtl' if variant == 'golden' else 'mutants/' + variant)
            for source in rtl.glob('*.v'):
                required.update(re.findall(r'INIT_FILE\s*(?:=|\()\s*"([^"]+)"', source.read_text()))
            with patch('native.sources', return_value=[]):
                files, ordered, data = compile_inputs(task, task / 'solution/reference', config, variant)
            self.assertEqual(set(data), declared)
            self.assertNotIn('cnn_expected.mem', data)
            self.assertFalse(any('/Test/' in name or '/Out/' in name for name in data))
        self.assertEqual(declared, required)
        self.assertEqual(len(declared), 16)

    def test_undeclared_canary_is_not_mounted(self):
        with tempfile.TemporaryDirectory() as temporary:
            task = Path(temporary)
            (task / 'data').mkdir()
            (task / 'data/program.mem').write_bytes(b'program')
            (task / 'data/oracle.mem').write_bytes(b'hidden answer')
            config = dict(rtl_root='rtl', runtime_data_files=['program.mem'])
            with patch('native.sources', return_value=[]), patch('runtime_policy.ordered_sources', return_value=[]):
                files, ordered, data = compile_inputs(task, task / 'submission', config, 'golden')
            self.assertEqual(data, {'program.mem': b'program'})

    def test_invalid_or_missing_declared_data_is_rejected(self):
        with tempfile.TemporaryDirectory() as temporary:
            task = Path(temporary)
            for names in (['../oracle.mem'], ['missing.mem'], ['same.mem', 'same.mem']):
                config = dict(rtl_root='rtl', runtime_data_files=names)
                with patch('native.sources', return_value=[]), self.assertRaises(ValueError):
                    compile_inputs(task, task / 'submission', config, 'golden')


if __name__ == '__main__':
    unittest.main()
