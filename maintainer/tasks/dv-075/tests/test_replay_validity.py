"""Public-contract controls for dv-075; no simulator or candidate rerun needed."""
import gzip
import hashlib
import json
from pathlib import Path
import runpy
import subprocess
import sys
import tempfile
import unittest

TASK = Path(__file__).resolve().parents[1]
COMPARE = runpy.run_path(str(TASK / 'replay/comparators/ordered_compare.py'))
FIELDS = COMPARE['fields']
INPUTS = [dict(name='aresetn', width=1), dict(name='axi_m_arready', width=1)]
OUTPUTS = [dict(name=name, width=width) for name, width in [
    ('axi_m_arvalid', 1), ('axi_m_araddr', 32), ('axi_m_arlen', 8),
    ('axi_m_arid', 4), ('axi_m_arsize', 3), ('axi_m_arburst', 2),
    ('dout_tvalid', 1), ('dout_tdata', 32), ('dout_tkeep', 4), ('dout_tlast', 1),
]]


def pack(values, ports=OUTPUTS):
    return ''.join(values[p['name']] for p in ports)


def sample(valid=0, **overrides):
    values = dict(axi_m_arvalid=valid, axi_m_araddr=0x2004, axi_m_arlen=0,
                  axi_m_arid=0, axi_m_arsize=2, axi_m_arburst=1,
                  dout_tvalid=1, dout_tdata=0x12345678, dout_tkeep=15, dout_tlast=1)
    values.update(overrides)
    return ''.join(value if isinstance(value := values[p['name']], str)
                   else format(value, '0' + str(p['width']) + 'b') for p in OUTPUTS)


def compare_one(golden, predicted, ready=0, reset=1):
    events = [('I', 0, '00'), ('I', 1, str(reset) + str(ready)), ('O', 2, golden)]
    rows = list(COMPARE['compare']('dv-075', events, [(2, predicted)], INPUTS, OUTPUTS))
    assert len(rows) == 1
    return rows[0]['different']


def asset(descriptor):
    raw = (TASK / 'replay' / descriptor['file']).read_bytes()
    assert hashlib.sha256(raw).hexdigest() == descriptor['sha256']
    content = gzip.decompress(raw) if descriptor.get('gzip') else raw
    assert hashlib.sha256(content).hexdigest() == descriptor['content_sha256']
    return content


class AddressValidityControls(unittest.TestCase):
    def test_address_length_valid_ready_matrix(self):
        for valid in (0, 1):
            for ready in (0, 1):
                for name, value in [('axi_m_araddr', 0x2000), ('axi_m_arlen', 1)]:
                    with self.subTest(valid=valid, ready=ready, field=name):
                        self.assertEqual(compare_one(sample(valid), sample(valid, **{name: value}), ready), bool(valid))

    def test_valid_controls_and_stream_data_always_checked(self):
        for valid in (0, 1):
            for ready in (0, 1):
                for name, value in [('axi_m_arvalid', 1-valid), ('dout_tvalid', 0),
                                    ('dout_tdata', 0x12345679), ('dout_tkeep', 14), ('dout_tlast', 0)]:
                    with self.subTest(valid=valid, ready=ready, field=name):
                        self.assertTrue(compare_one(sample(valid), sample(valid, **{name: value}), ready))

    def test_candidate_cannot_disable_golden_valid_address_check(self):
        # A wrong candidate ARVALID is still an error in either direction.
        self.assertTrue(compare_one(sample(1), sample(0, axi_m_araddr=0)))
        self.assertTrue(compare_one(sample(0), sample(1, axi_m_araddr=0)))

    def test_stalled_address_checked_on_every_observation(self):
        events = [('I', 0, '00'), ('I', 1, '10')] + [('O', t, sample(1)) for t in (2, 3, 4)]
        pred = [(2, sample(1)), (3, sample(1, axi_m_araddr=0x2008)), (4, sample(1, axi_m_arlen=1))]
        rows = list(COMPARE['compare']('dv-075', events, pred, INPUTS, OUTPUTS))
        self.assertEqual([r['different'] for r in rows], [False, True, True])

    def test_reset_and_unknown_payload_do_not_hide_controls(self):
        for valid in (0, 1):
            predicted = sample(valid, axi_m_araddr='x'*32, axi_m_arlen='x'*8)
            self.assertFalse(compare_one(sample(valid), predicted, reset=0))
            self.assertEqual(compare_one(sample(valid), predicted), bool(valid))
        self.assertTrue(compare_one(sample(0), sample('x')))
        self.assertTrue(compare_one(sample(0), sample(1), reset=0))

    def test_constant_fields_and_stream_lane_masks_are_preserved(self):
        for name, value in [('axi_m_arid', 1), ('axi_m_arsize', 3), ('axi_m_arburst', 2)]:
            self.assertTrue(compare_one(sample(), sample(**{name: value})))
        self.assertFalse(compare_one(sample(dout_tvalid=0), sample(dout_tvalid=0, dout_tdata=0)))
        self.assertFalse(compare_one(sample(dout_tkeep=1), sample(dout_tkeep=1, dout_tdata=0xABCDEF78)))
        self.assertTrue(compare_one(sample(dout_tkeep=1), sample(dout_tkeep=1, dout_tdata=0x12345679)))

    def test_packaged_histories_accept_equivalent_invalid_addresses(self):
        manifest = json.loads((TASK / 'replay/manifest.json').read_text())
        ports = json.loads((TASK / 'task.json').read_text())['model_interface']['ports']
        ins = [p for p in ports if p['direction'].lower() == 'in']
        outs = [p for p in ports if p['direction'].lower() == 'out']
        total = 0
        for history in manifest['rows']:
            with self.subTest(history=history['name']):
                events = json.loads(asset(history['trusted']['oracle.json']))
                original, held_prediction = [], []
                held = {'axi_m_araddr': '0'*32, 'axi_m_arlen': '0'*8}
                for kind, time, bits in events:
                    if kind == 'I':
                        if FIELDS(bits, ins)['aresetn'] == '0':
                            held = {k: '0'*len(v) for k, v in held.items()}
                        continue
                    original.append((time, bits))
                    values = FIELDS(bits, outs)
                    if values['axi_m_arvalid'] == '1':
                        held = {k: values[k] for k in held}
                    elif values['axi_m_arvalid'] == '0':
                        values.update(held)
                    held_prediction.append((time, pack(values, outs)))
                for predictions in (original, held_prediction):
                    rows = list(COMPARE['compare']('dv-075', events, predictions, ins, outs))
                    self.assertEqual(len(rows), history['total_points'])
                    self.assertEqual(sum(r['different'] for r in rows), 0)
                total += history['total_points']
        self.assertEqual(total, 174441)

    def test_operator_comparator_entry_keeps_invalid_cycles_in_denominator(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            events = [('I', 0, '00'), ('I', 1, '10'), ('O', 2, sample()), ('O', 3, sample())]
            (root / 'oracle.json').write_text(json.dumps(events))
            with gzip.open(root / 'simulation-console.log.gz', 'wt') as stream:
                stream.write('D_PRED 2 ' + sample(axi_m_araddr=0x2000, axi_m_arlen=7) + '\n')
                stream.write('D_PRED 3 ' + sample(dout_tdata=0x12345679) + '\n')
                stream.write('D_REPLAY_COMPLETED\n$finish\n')
            config = dict(model_interface=dict(ports=[dict(p, direction='In') for p in INPUTS]
                                               + [dict(p, direction='Out') for p in OUTPUTS]))
            request = dict(task_config=config, execution=str(root), trusted=str(root), history=dict(total_points=2))
            (root / 'request.json').write_text(json.dumps(request))
            process = subprocess.run([sys.executable, '-B', str(TASK / 'replay/comparators/compare.py'),
                                      str(root / 'request.json')], capture_output=True, text=True, check=True)
            result = json.loads(process.stdout)
            self.assertEqual((result['status'], result['different_points'], result['total_points']), ('EVALUATED', 1, 2))


if __name__ == '__main__':
    unittest.main()
