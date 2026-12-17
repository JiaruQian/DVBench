import copy
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / 'maintainer/backend'), str(ROOT / 'maintainer')]
from mutation import aggregate_mutations, ANY_PROFILE, ALL_PROFILES, SEEDS

VARIANTS = ['golden'] + ['m' + str(i) for i in range(1, 11)]


def cell(detected=False):
    return dict(status='CANDIDATE_FAILURE' if detected else 'PASS', phase='verification' if detected else 'simulation',
                normal_completion=True, exit_code=0)


def matrix(names, active):
    return [dict(profile=name, cells=[dict(variant=v, seed=s, status=cell(v in active[i]))
            for v in VARIANTS for s in SEEDS]) for i, name in enumerate(names)]


class MutationControls(unittest.TestCase):
    def setUp(self):
        self.task = dict(task_id='dv-018', parameter_profiles=[dict(profile=n) for n in ('pack', 'split', 'wire')])
        self.profiles = matrix(['pack', 'split', 'wire'], [VARIANTS[1:6], VARIANTS[6:9], VARIANTS[9:]])

    def score(self, profiles=None, task=None):
        return aggregate_mutations(task or self.task, self.profiles if profiles is None else profiles, VARIANTS)

    def test_disjoint_width_paths_count_ten_logical_mutants(self):
        result = self.score()
        self.assertTrue(result['baseline_all_seeds_pass'])
        self.assertTrue(result['mutation_matrix_complete'])
        self.assertEqual(result['mutation_aggregation'], ANY_PROFILE)
        self.assertEqual(sum(m['killed'] for m in result['mutant_results']), 10)
        self.assertEqual(result['mutant_results'][0]['detected_profiles'], ['pack'])

    def test_sram_ppc_only_mutants_do_not_need_tree_detection(self):
        task = dict(task_id='dv-017', parameter_profiles=[dict(profile=n) for n in ('default-ppc', 'masked-ppc', 'masked-tree')])
        profiles = matrix(['default-ppc', 'masked-ppc', 'masked-tree'], [VARIANTS[1:], VARIANTS[1:], ['m3', 'm4', 'm5', 'm6', 'm7', 'm10']])
        result = self.score(profiles, task)
        self.assertEqual(sum(m['killed'] for m in result['mutant_results']), 10)
        self.assertEqual(len(result['mutant_results']), 10)

    def test_requires_one_same_profile_across_seeds(self):
        profiles = matrix(['pack', 'split', 'wire'], [[], [], []])
        for p in profiles:
            for row in p['cells']:
                if row['variant'] == 'm1':
                    row['status'] = cell((p['profile'] == 'pack' and row['seed'] == 1)
                                         or (p['profile'] == 'split' and row['seed'] in (7, 42)))
        self.assertFalse(self.score(profiles)['mutant_results'][0]['killed'])

    def test_failed_golden_gates_every_kill_but_keeps_raw_detection(self):
        self.profiles[2]['cells'][0]['status'] = cell(True)
        result = self.score()
        self.assertFalse(result['baseline_all_seeds_pass'])
        self.assertTrue(all(m['raw_rejected'] for m in result['mutant_results']))
        self.assertFalse(any(m['killed'] for m in result['mutant_results']))

    def test_abnormal_inactive_profile_cannot_be_ignored(self):
        for status in [dict(status='TIMEOUT', exit_code=None, normal_completion=False),
                       dict(status='COMPILE_FAILURE', exit_code=1, normal_completion=False),
                       dict(status='INFRA_FAILURE', exit_code=0, normal_completion=True),
                       dict(cell(), exit_code=1), dict(cell(), simulation_exit_code=1),
                       dict(cell(), normal_completion=False)]:
            with self.subTest(status=status):
                profiles = copy.deepcopy(self.profiles)
                profiles[2]['cells'][3]['status'] = status  # m1, seed 1: inactive wire path
                self.assertFalse(self.score(profiles)['mutant_results'][0]['killed'])

    def test_nonverification_error_does_not_count_as_detection(self):
        self.profiles[0]['cells'][3]['status']['phase'] = 'simulation'
        self.assertFalse(self.score()['mutant_results'][0]['killed'])

    def test_missing_duplicate_or_empty_matrix_cannot_earn_credit(self):
        incomplete = copy.deepcopy(self.profiles)
        incomplete[0]['cells'].pop()
        duplicate = copy.deepcopy(self.profiles)
        duplicate[0]['cells'][-1] = copy.deepcopy(duplicate[0]['cells'][-2])
        for profiles in ([], self.profiles[:2], incomplete, duplicate, self.profiles + [self.profiles[0]]):
            with self.subTest(size=len(profiles)):
                result = self.score(profiles)
                self.assertFalse(result['mutation_matrix_complete'])
                self.assertFalse(any(m['killed'] for m in result['mutant_results']))

    def test_other_task_retains_all_profile_rule(self):
        task = dict(self.task, task_id='dv-046')  # historical FMA, public dv-054
        result = self.score(task=task)
        self.assertEqual(result['mutation_aggregation'], ALL_PROFILES)
        self.assertFalse(any(m['killed'] for m in result['mutant_results']))
        profiles = matrix(['pack', 'split', 'wire'], [VARIANTS[1:]] * 3)
        self.assertEqual(sum(m['killed'] for m in self.score(profiles, task)['mutant_results']), 10)

    def test_single_profile_rule_is_unchanged(self):
        profiles = matrix(['native'], [VARIANTS[1:]])
        result = aggregate_mutations(dict(task_id='dv-001'), profiles, VARIANTS)
        self.assertEqual(sum(m['killed'] for m in result['mutant_results']), 10)

    def test_policy_follows_runtime_identity_after_renumbering(self):
        catalog = json.loads((ROOT / 'catalog.json').read_text())
        selected = {r['task_id'] for r in catalog if r['runtime_id'] in ('dv-017', 'dv-018')}
        self.assertEqual(selected, {'dv-015', 'dv-016'})
        for public in ('dv-015', 'dv-016', 'dv-017', 'dv-018', 'dv-054'):
            task = json.loads((ROOT / 'maintainer/tasks' / public / 'task.json').read_text())
            self.assertEqual(self.score(task=task)['mutation_aggregation'], ANY_PROFILE if public in selected else ALL_PROFILES)

    def test_engine_uses_policy_and_keeps_denominator_and_all_cells(self):
        from engine import evaluate
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            task = root / 'task'
            task.mkdir()
            (task / 'task.json').write_text(json.dumps(self.task))
            submission = root / 'submission'
            submission.mkdir()
            selected = [(p['profile'], task, submission, self.task, [], []) for p in self.profiles]
            statuses = {(p['profile'], r['variant'], r['seed']): r['status'] for p in self.profiles for r in p['cells']}
            def execute(files, ordered, output, effective, seed, variant, *args, **kwargs):
                return statuses[(output.parts[-3], variant, seed)]
            with patch('engine.Worker') as worker, patch('engine.isolated_views', return_value=selected), \
                    patch('engine.mutant_variants', return_value=VARIANTS[1:]), \
                    patch('engine.compile_inputs', return_value=({}, [], {})):
                worker.return_value.execute.side_effect = execute
                result = evaluate({}, task, submission, root / 'output', 'E', control_jobs=3)
                self.assertEqual(worker.return_value.execute.call_count, 99)
            self.assertEqual(result['status'], 'FINISHED')
            self.assertEqual(result['effective_kills'], 10)
            self.assertEqual(result['fixed_mutant_denominator'], 10)
            self.assertEqual(result['mutation_aggregation'], ANY_PROFILE)


if __name__ == '__main__':
    unittest.main()
