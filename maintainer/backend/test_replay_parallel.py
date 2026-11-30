import json
from pathlib import Path
import subprocess
import sys
import tempfile
import threading
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import replay


class ParallelReplayControls(unittest.TestCase):
    def test_histories_execute_concurrently_without_comparator_collisions(self):
        barrier = threading.Barrier(3)
        comparison_paths = []
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            task = root / 'task'
            submission = root / 'submission'
            (task / 'replay').mkdir(parents=True)
            (submission / 'model').mkdir(parents=True)
            (submission / 'model/model.sv').write_text('module dvbench_model(output logic value); assign value=0; endmodule')
            (task / 'task.json').write_text(json.dumps(dict(task_id='dv-030', dut_top='design')))
            histories = [dict(name='seed' + str(seed), seed=seed, top='replay_top', replay={}, runtime={}, trusted={}) for seed in (1, 7, 42)]
            (task / 'replay/manifest.json').write_text(json.dumps(dict(task_id='dv-030', task_files={}, rows=histories, comparators={'compare.py': {}}, scope='test')))

            def execute(files, sources, output, config, **kwargs):
                output.mkdir(parents=True)
                barrier.wait(timeout=5)
                (output / 'invocation.json').write_text(json.dumps(dict(compile=dict(exit_code=0), simulation=dict(exit_code=0))))
                return dict(status='EXECUTED')

            def run(command, **kwargs):
                if Path(command[2]).name == 'replay_contract.py':
                    (Path(command[-1]) / 'model-contract.json').write_text('{"status":"PASS"}')
                    return subprocess.CompletedProcess(command, 0)
                comparison_paths.append(Path(command[2]))
                request = json.loads(Path(command[-1]).read_text())
                result = dict(status='EVALUATED', different_points=0, total_points=request['history']['seed'])
                return subprocess.CompletedProcess(command, 0, json.dumps(result).encode(), b'')

            with patch('replay.Worker') as worker, patch('replay.asset', return_value=b''), patch('replay.subprocess.run', side_effect=run):
                worker.return_value.execute.side_effect = execute
                result = replay.evaluate({}, task, submission, root / 'result', control_jobs=3)
            self.assertEqual(result['status'], 'EVALUATED')
            self.assertEqual([row['seed'] for row in result['rows']], [1, 7, 42])
            self.assertEqual(result['total_points'], 50)
            self.assertEqual(len(set(comparison_paths)), 3)
            self.assertTrue(all(path.is_file() for path in comparison_paths))

    def test_operator_control_jobs_reaches_replay(self):
        from main import execute_node
        with patch('replay.evaluate', return_value={}) as evaluate:
            execute_node({}, Path('task'), Path('submission'), Path('output'), 'D', control_jobs=3)
        self.assertEqual(evaluate.call_args.kwargs['control_jobs'], 3)

    def test_operator_control_jobs_reaches_evaluation(self):
        import main
        arguments = ['main.py', '--config', 'config.json', 'evaluate-control', '--task', 'dv-030',
                     '--submission', 'submission', '--output', 'output', '--node', 'E+coverage', '--control-jobs', '3']
        with patch.object(sys, 'argv', arguments), patch('main.configuration', return_value={}), patch('main.load', return_value=[dict(task_id='dv-030')]), patch('main.evaluate', return_value={}) as evaluate, patch('builtins.print'):
            main.main()
        self.assertEqual(evaluate.call_args.kwargs['control_jobs'], 3)

    def test_operator_control_jobs_reaches_coverage_without_timeout_override(self):
        import main
        arguments = ['main.py', '--config', 'config.json', 'evaluate-control', '--task', 'dv-030',
                     '--submission', 'submission', '--output', 'output', '--node', 'coverage', '--control-jobs', '3']
        with patch.object(sys, 'argv', arguments), patch('main.configuration', return_value={}), patch('main.load', return_value=[dict(task_id='dv-030')]), patch('main.evaluate', return_value={}) as evaluate, patch('builtins.print'):
            main.main()
        self.assertEqual(evaluate.call_args.kwargs['control_jobs'], 3)
        self.assertNotIn('control_simulation_seconds', evaluate.call_args.kwargs)


if __name__ == '__main__':
    unittest.main()
