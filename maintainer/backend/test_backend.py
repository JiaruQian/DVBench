import base64
import json
import os
from pathlib import Path
import sys
import tempfile
import threading
import unittest
from unittest.mock import patch
import urllib.error
import urllib.request

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / 'maintainer/backend'), str(ROOT / 'maintainer')]
from common import load, save
from engine import aggregate_coverage
from feedback import Server, authenticate, decode_snapshot, freeze, register
from native import parameter_value, snapshot
from worker import Worker


class IsolationControls(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.root = Path(self.temporary.name)
        self.config = dict(state_root=str(self.root / 'state'))
        self.tokens = {}
        for name in ('alpha', 'beta'):
            register(self.config, name, 'dv-031', self.root / (name + '.token'))
            self.tokens[name] = (self.root / (name + '.token')).read_text().strip()
        self.server = Server(('127.0.0.1', 0), self.config)
        self.thread = threading.Thread(target=self.server.serve_forever, daemon=True)
        self.thread.start()

    def tearDown(self):
        self.server.shutdown()
        self.server.server_close()
        self.thread.join()
        self.temporary.cleanup()

    def request(self, route, body, token=None):
        query = urllib.request.Request('http://127.0.0.1:' + str(self.server.server_port) + route,
                                       data=json.dumps(body).encode(), headers={'x-api-key': token or self.tokens['alpha']})
        try:
            with urllib.request.urlopen(query) as response:
                return response.status, json.loads(response.read())
        except urllib.error.HTTPError as response:
            return response.code, json.loads(response.read())

    def test_wrong_token_is_rejected(self):
        self.assertEqual(self.request('/simulate', {}, 'wrong-token')[0], 403)

    def test_management_route_is_absent(self):
        self.assertEqual(self.request('/rpc', dict(operation='verify'))[0], 404)

    def test_arbitrary_artifacts_are_rejected(self):
        for name in ('../run.json', '/etc/passwd', 'simv.vdb', 'result.json', 'rtl.v'):
            self.assertEqual(self.request('/artifact', dict(attempt=1, name=name, offset=0))[0], 403)

    def test_artifacts_are_bound_to_token(self):
        for name in self.tokens:
            directory = authenticate(self.config, self.tokens[name]) / 'feedback/1'
            (directory / 'public').mkdir(parents=True)
            (directory / 'public/compile-console.log').write_text(name)
            save(directory / 'response.json', dict(artifacts=['compile-console.log']))
        status, result = self.request('/artifact', dict(attempt=1, name='compile-console.log', offset=0, run='beta'))
        self.assertEqual(status, 200)
        self.assertEqual(base64.b64decode(result['base64']), b'alpha')

    def test_snapshot_traversal(self):
        for name in ('../outside', '/absolute', 'a/../outside', 'a//b', 'a/./b'):
            with self.assertRaises(ValueError):
                decode_snapshot({name: 'eA=='}, self.root / 'snapshot')
        self.assertFalse((self.root / 'outside').exists())

    def test_snapshot_collision(self):
        with self.assertRaises(ValueError):
            decode_snapshot({'a': 'eA==', 'a/b': 'eA=='}, self.root / 'snapshot')

    def test_snapshot_rejects_links(self):
        source = self.root / 'source'
        source.mkdir()
        (source / 'file').write_text('data')
        (source / 'link').symlink_to(source / 'file')
        with self.assertRaises(ValueError):
            snapshot(source, self.root / 'snapshot')
        (source / 'link').unlink()
        os.link(source / 'file', source / 'hard')
        with self.assertRaises(ValueError):
            snapshot(source, self.root / 'snapshot')

    def test_freeze_closes_feedback(self):
        source = self.root / 'source'
        source.mkdir()
        (source / 'model.sv').write_text('module m; endmodule')
        result = freeze(self.config, 'alpha', source)
        self.assertEqual(result['state'], 'FROZEN')
        self.assertEqual(self.request('/simulate', dict(files={'a': 'eA=='}))[0], 400)
        state = load(authenticate(self.config, self.tokens['alpha']) / 'run.json')
        self.assertEqual(state['calls'], 0)
        self.assertEqual(len(state['frozen_submission']), 1)

    def test_token_file_is_private(self):
        self.assertEqual((self.root / 'alpha.token').stat().st_mode & 0o777, 0o600)
        self.assertNotEqual(self.tokens['alpha'], self.tokens['beta'])


class CoverageControls(unittest.TestCase):
    def test_verified_empty_profile_keeps_other_denominators(self):
        measured = {'metrics': {kind: dict(status='MEASURED', covered=4, total=5) for kind in ('LINE', 'COND', 'BRANCH', 'TOGGLE')}}
        empty = {'metrics': {kind: dict(status='NO_OBJECTS', covered=0, total=0) for kind in ('LINE', 'COND', 'BRANCH', 'TOGGLE')}}
        self.assertEqual(aggregate_coverage([measured, empty])['metrics']['COND']['value'], 80)
        result = aggregate_coverage([empty])
        self.assertEqual(result['status'], 'MEASURED_WITH_EMPTY_METRICS')
        self.assertIsNone(result['metrics']['COND']['value'])

    def test_coverage_exclusion_transform_preserves_hdl(self):
        from compiler import coverage_source
        original = b'// VCS coverage exclude_file\nmodule dut;\nwire value;\nendmodule\n'
        self.assertEqual(coverage_source(original), b'\nmodule dut;\nwire value;\nendmodule\n')

    def test_missing_profile_never_invents_denominator(self):
        complete = {'metrics': {kind: dict(status='MEASURED', covered=1, total=2) for kind in ('LINE', 'COND', 'BRANCH', 'TOGGLE')}}
        result = aggregate_coverage([complete, {}])
        self.assertEqual(result['status'], 'NOT_MEASURED')
        self.assertTrue(all(row['value'] is None and row['total'] is None for row in result['metrics'].values()))

    def test_profile_aggregation_uses_counts(self):
        rows = [{'metrics': {kind: dict(status='MEASURED', covered=covered, total=total) for kind in ('LINE', 'COND', 'BRANCH', 'TOGGLE')}} for covered, total in ((1, 2), (8, 8))]
        self.assertEqual(aggregate_coverage(rows)['metrics']['LINE']['value'], 90)

    def test_signed_and_string_parameters(self):
        self.assertEqual(parameter_value("16'shffff"), -1)
        self.assertEqual(parameter_value('"FALSE"'), int.from_bytes(b'FALSE', 'big'))


class BackendRegressionControls(unittest.TestCase):
    def test_missing_firmware_is_infrastructure_failure(self):
        import gzip
        from classify_simulation import classify, classify_file
        diagnostic = "Cannot open file 'program3.hex' passed as argument to $readmem.\n"
        self.assertEqual(classify(diagnostic, 0)['status'], 'INFRA_FAILURE')
        with tempfile.TemporaryDirectory() as temporary:
            path = Path(temporary) / 'simulation.log.gz'
            with gzip.open(path, 'wt') as stream:
                stream.write(diagnostic)
            result = classify_file(path, 0)
            self.assertEqual(result['status'], 'INFRA_FAILURE')
            self.assertEqual(result['phase'], 'simulation_data')

    def test_fixed_firmware_is_staged_for_golden_and_mutants(self):
        from native import compile_inputs
        task = ROOT / 'maintainer/tasks/dv-076'
        config = load(task / 'task.json')
        expected = (task / 'hidden/data/program3.hex').read_bytes()
        for variant in ('golden', 'm1', 'm10'):
            files, ordered, data = compile_inputs(task, task / 'solution/reference', config, variant)
            self.assertEqual(data['program3.hex'], expected)
            self.assertFalse(any(name.startswith('hidden/') for name in files))
            self.assertNotIn('program3.hex', ordered)

    def test_type_parameter_preserves_native_contract(self):
        from model_contract import preflight
        with tempfile.TemporaryDirectory() as temporary:
            submission = Path(temporary).resolve()
            (submission / 'model').mkdir()
            model = submission / 'model/model.sv'
            model.write_text('module dvbench_model #(parameter type T=logic)(input T source, output T sink); assign sink=source; endmodule')
            expected = dict(parameters={'T': 'logic'}, ports=[dict(name='sink', direction='Out', width=1, dimensions=[]), dict(name='source', direction='In', width=1, dimensions=[])])
            self.assertEqual(preflight(submission, expected)['status'], 'PASS')
            model.write_text(model.read_text().replace('T=logic', 'T=logic[3:0]'))
            self.assertEqual(preflight(submission, expected)['status'], 'CANDIDATE_FAILURE')

    def test_judge_view_excludes_rtl_replay_and_other_rubrics(self):
        from judge import prepare_task
        with tempfile.TemporaryDirectory() as temporary:
            view = prepare_task(ROOT / 'maintainer/tasks/dv-031', Path(temporary), 'B')
            files = {path.relative_to(view).as_posix() for path in view.rglob('*') if path.is_file()}
            self.assertEqual(files, {'public/spec.md', 'tests/feature_rubric.json'})

    def test_legacy_native_metadata_retains_width_and_index_checks(self):
        import model_contract
        with tempfile.TemporaryDirectory() as temporary:
            submission = Path(temporary).resolve()
            (submission / 'model').mkdir()
            model = submission / 'model/model.sv'
            expected = dict(variants=[dict(WIDTH=8)], ports=[dict(name='value', direction='Out', width='WIDTH')])
            model.write_text('module dvbench_model #(parameter WIDTH=8)(output logic [WIDTH-1:0] value); endmodule')
            self.assertEqual(model_contract.preflight(submission, expected)['status'], 'PASS')
            model.write_text('module dvbench_model #(parameter WIDTH=8)(output logic [0:WIDTH-1] value); endmodule')
            self.assertEqual(model_contract.preflight(submission, expected)['status'], 'CANDIDATE_FAILURE')
            model.write_text('module dvbench_model #(parameter WIDTH=4)(output logic [WIDTH-1:0] value); endmodule')
            self.assertEqual(model_contract.preflight(submission, expected)['status'], 'CANDIDATE_FAILURE')

    def test_license_banner_does_not_hide_candidate_compile_error(self):
        with tempfile.TemporaryDirectory() as temporary:
            output = Path(temporary) / 'cell'
            def failed_compile(command, log, timeout, owner):
                self.assertEqual(load(output / 'invocation.json')['status'], dict(status='RUNNING', phase='compile'))
                self.assertIn('+incdir+/input', command)
                log.write_text('Licensed Products may only be used under a license agreement.\nError-[SE] Syntax error in candidate.sv\n')
                return dict(exit_code=1, timed_out=False)
            with patch.object(Worker, 'base', return_value=[]), patch.object(Worker, 'run', side_effect=failed_compile):
                result = Worker({}).execute({'candidate.sv': b'module'}, ['candidate.sv'], output,
                                            dict(task_id='dv-001', submission_top='top'))
            self.assertEqual(result['status'], 'COMPILE_FAILURE')

    def test_long_maintenance_control_preserves_published_budget(self):
        from engine import evaluate
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            task = root / 'task'
            task.mkdir()
            config = dict(task_id='dv-030', simulation_timeout_seconds=600)
            save(task / 'task.json', config)
            submission = root / 'submission'
            submission.mkdir()
            (submission / 'model.sv').write_text('module model; endmodule')
            selected = [('native', task, submission, config, [{'scope': 'top.dut'}], [])]
            metrics = dict(status='MEASURED', metrics={name: dict(status='MEASURED', covered=1, total=2) for name in ('LINE', 'COND', 'BRANCH', 'TOGGLE')})
            with patch('engine.isolated_views', return_value=selected), patch('engine.compile_inputs', return_value=({}, [], {})), patch('engine.Worker') as worker:
                worker.return_value.execute.return_value = dict(status='PASS', normal_completion=True)
                worker.return_value.coverage.return_value = metrics
                result = evaluate({}, task, submission, root / 'output', 'coverage', control_simulation_seconds=14400, control_jobs=3)
                calls = worker.return_value.execute.call_args_list
            self.assertEqual({call.args[4] for call in calls}, {1, 7, 42})
            self.assertTrue(all(call.args[3]['simulation_timeout_seconds'] == 14400 for call in calls))
            self.assertEqual(config['simulation_timeout_seconds'], 600)
            self.assertTrue(result['qualification_only'])
            self.assertEqual(result['published_simulation_timeout_seconds'], 600)

    def test_disappearing_worker_does_not_fail_network_check(self):
        from subprocess import CompletedProcess
        network = dict(Internal=True, Containers={'relay': {'Name': 'relay'}, 'peer': {'Name': 'dvbench-native-gone'}})
        current = dict(Internal=True, Containers={'relay': {'Name': 'relay'}})
        results = [CompletedProcess([], 0, json.dumps([network]).encode()), CompletedProcess([], 1, b''),
                   CompletedProcess([], 0, json.dumps([current]).encode()), CompletedProcess([], 0, b'0\n'),
                   CompletedProcess([], 0, b'[]')]
        with patch('worker.subprocess.run', side_effect=results):
            result = Worker(dict(worker_network='private', license_containers=['relay'], worker_image='test')).doctor()
        self.assertEqual(result['status'], 'PASS')
        self.assertTrue(result['license_forwarding_disabled'])

    def test_license_relay_forwarding_is_checked_inside_every_relay(self):
        from subprocess import CompletedProcess
        network = dict(Internal=True, Containers={'first': {'Name': 'relay-a'}, 'second': {'Name': 'relay-b'}})
        results = [CompletedProcess([], 0, json.dumps([network]).encode()), CompletedProcess([], 0, b'0\n'),
                   CompletedProcess([], 0, b'0\n'), CompletedProcess([], 0, b'[]')]
        with patch('worker.subprocess.run', side_effect=results) as execute:
            result = Worker(dict(worker_network='private', license_containers=['relay-a', 'relay-b'], worker_image='test')).doctor()
        checks = [call.args[0] for call in execute.call_args_list if call.args[0][:2] == ['docker', 'exec']]
        self.assertEqual(checks, [['docker', 'exec', name, 'cat', '/proc/sys/net/ipv4/ip_forward'] for name in ('relay-a', 'relay-b')])
        self.assertTrue(result['license_forwarding_disabled'])

    def test_enabled_or_unverifiable_license_forwarding_is_rejected(self):
        from subprocess import CompletedProcess, TimeoutExpired
        network = dict(Internal=True, Containers={'relay': {'Name': 'relay'}})
        for check in (CompletedProcess([], 0, b'1\n'), CompletedProcess([], 0, b''), CompletedProcess([], 1, b'0\n')):
            results = [CompletedProcess([], 0, json.dumps([network]).encode()), check]
            with patch('worker.subprocess.run', side_effect=results), self.assertRaisesRegex(ValueError, 'ip_forward=0'):
                Worker(dict(worker_network='private', license_containers=['relay'], worker_image='test')).doctor()
        results = [CompletedProcess([], 0, json.dumps([network]).encode()), TimeoutExpired(['docker', 'exec'], 30)]
        with patch('worker.subprocess.run', side_effect=results), self.assertRaises(TimeoutExpired):
            Worker(dict(worker_network='private', license_containers=['relay'], worker_image='test')).doctor()

    def test_unverifiable_connected_peer_still_fails(self):
        from subprocess import CompletedProcess
        network = dict(Internal=True, Containers={'relay': {'Name': 'relay'}, 'peer': {'Name': 'unknown'}})
        results = [CompletedProcess([], 0, json.dumps([network]).encode()), CompletedProcess([], 1, b''),
                   CompletedProcess([], 0, json.dumps([network]).encode())]
        with patch('worker.subprocess.run', side_effect=results), self.assertRaises(ValueError):
            Worker(dict(worker_network='private', license_containers=['relay'], worker_image='test')).doctor()

    def test_chunked_replay_rejects_tampering(self):
        import gzip
        import hashlib
        from replay import asset
        content = b'input-only-history\n' * 100
        stored = gzip.compress(content)
        digest = lambda value: hashlib.sha256(value).hexdigest()
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            chunks = []
            for index, data in enumerate((stored[:12], stored[12:])):
                name = 'part' + str(index)
                (root / name).write_bytes(data)
                chunks.append(dict(file=name, sha256=digest(data)))
            descriptor = dict(chunks=chunks, gzip=True, sha256=digest(stored), content_sha256=digest(content))
            self.assertEqual(asset(root, descriptor), content)
            (root / 'part1').write_bytes(b'wrong')
            with self.assertRaises(ValueError):
                asset(root, descriptor)

    def test_export_preserves_missing_nodes_and_checks_frozen_identity(self):
        from report import export
        from common import inventory
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            run = root / 'runs/control'
            (run / 'frozen').mkdir(parents=True)
            (run / 'frozen/model.sv').write_text('module model; endmodule')
            frozen = inventory(run / 'frozen')
            save(run / 'run.json', dict(state='FROZEN', task_id='dv-031', frozen_submission=frozen))
            result = export(dict(state_root=temporary), 'control')
            self.assertEqual(result['status'], 'PARTIAL')
            self.assertEqual(result['pending'], ['B', 'C', 'D', 'E+coverage'])
            save(run / 'evaluation/D/result.json', dict(status='EVALUATED', frozen_submission={}))
            with self.assertRaises(ValueError):
                export(dict(state_root=temporary), 'control')
            save(run / 'evaluation/D/result.json', dict(status='EVALUATED', frozen_submission=frozen, qualification_only=True))
            with self.assertRaises(ValueError):
                export(dict(state_root=temporary), 'control')


if __name__ == '__main__':
    unittest.main()

