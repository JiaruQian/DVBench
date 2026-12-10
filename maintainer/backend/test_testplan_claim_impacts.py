"""Offline C-scoring regressions; synthetic receipts do not qualify LLM grades."""
import copy
import json
from pathlib import Path
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / 'maintainer/backend'), str(ROOT / 'maintainer')]

from evidence import digest
from judge import prepare_task
from testplan_claim_impacts import apply_claim_impacts, validate_claim_impact_policy
from testplan_judge import COMPONENTS, FIELDS, RECALL_COMPONENTS, VERSION, prepare, score


REPORTED_IDS = {
    'dv-014': 'dv-044', 'dv-016': 'dv-045', 'dv-023': 'dv-019',
    'dv-030': 'dv-024', 'dv-034': 'dv-026', 'dv-035': 'dv-027',
    'dv-036': 'dv-052', 'dv-055': 'dv-060',
}


def synthetic_receipt(request):
    """Create schema-valid controlled reviews, not semantic judgments of a plan."""
    rubric = request['payload']['rubric']
    test = request['payload']['candidate']['tests'][0]
    references = {field: [dict(test_id=test['test_id'], field=field)] for field in FIELDS}
    recall = []
    for obligation in rubric['obligations']:
        identity = obligation['obligation_id']
        row = dict(obligation_id=identity, component_grades={c: 2 for c in RECALL_COMPONENTS},
                   issues=[], reason='Synthetic full-credit control',
                   checked_scope=dict(actual='Synthetic scope', limits='Synthetic control',
                       evidence=copy.deepcopy(references['stimulus']),
                       checks=[dict(criterion_id=c['criterion_id'], checked=True,
                                    reason='Synthetic criterion control',
                                    evidence=copy.deepcopy(references['stimulus']))
                               for c in rubric['stimulus_criteria'][identity]]))
        row.update({c: copy.deepcopy(references[c if c in FIELDS else 'checker']) for c in COMPONENTS})
        recall.append(row)
    claims = [dict(id=field, text='Synthetic ' + field, verdict='correct',
                   evidence=copy.deepcopy(references[field]), issues=[], impacts=[],
                   reason='Synthetic claim control') for field in FIELDS]
    return dict(version=VERSION, request_id=request['request_id'], model='offline-control',
                assessment=dict(recall=recall, claims=claims,
                    fields=[dict(test_id=test['test_id'], field=f, claim_ids=[f]) for f in FIELDS],
                    test_quality=[dict(test_id=test['test_id'], grades={c: 2 for c in COMPONENTS},
                                       evidence=copy.deepcopy(references['checker']), issues=[],
                                       reason='Synthetic quality control')], unresolved=[]))


class ClaimImpactControls(unittest.TestCase):
    def test_all_released_rubrics_have_issue_keyed_policies(self):
        paths = list((ROOT / 'maintainer/tasks').rglob('testplan_rubric.json'))
        self.assertGreaterEqual(len(paths), 95)
        for path in paths:
            with self.subTest(rubric=str(path.relative_to(ROOT))):
                rubric = json.loads(path.read_text())
                validate_claim_impact_policy(rubric['claim_impact_components'], rubric['issue_codes'])

    def test_invalid_policy_shapes_and_targets_are_rejected(self):
        for policy in (None, [], ['checker'], 'checker', {'wrong_sampling': 'sampling'},
                       {'wrong_sampling': ['stimulus']}, {'wrong_sampling': ['sampling', 'sampling']},
                       {'wrong_sampling': [{}]}, {'O-FFT-001': ['expected']}):
            with self.subTest(policy=policy), self.assertRaisesRegex(ValueError, 'claim_impact_components'):
                validate_claim_impact_policy(policy, ['wrong_sampling'])
        with self.assertRaisesRegex(ValueError, 'claim_impact_components'):
            apply_claim_impacts([], [], ['checker'])

    def test_prepare_rejects_invalid_rubric_before_reading_candidate(self):
        with tempfile.TemporaryDirectory() as temporary:
            task = Path(temporary)
            (task / 'tests').mkdir()
            rubric = dict(method='natural_language_testplan_semantic_judge', components=list(COMPONENTS),
                          issue_codes=['wrong_sampling'], claim_impact_components=['sampling'])
            (task / 'tests/testplan_rubric.json').write_text(json.dumps(rubric))
            with self.assertRaisesRegex(ValueError, 'claim_impact_components'):
                prepare(task, task / 'nonexistent-candidate')

    def test_reported_legacy_tasks_score_with_current_public_bindings(self):
        mapping = {r['legacy_task_id']: r for r in json.loads((ROOT / 'task-id-map.json').read_text())['rows']}
        for legacy, current in REPORTED_IDS.items():
            with self.subTest(legacy=legacy, current=current), tempfile.TemporaryDirectory() as temporary:
                self.assertEqual(mapping[legacy]['task_id'], current)
                task = ROOT / 'maintainer/tasks' / current
                self.assertEqual(json.loads((task / 'task.json').read_text())['task_id'], legacy)
                output = Path(temporary)
                view = prepare_task(task, output, 'C')
                rubric = json.loads((view / 'tests/testplan_rubric.json').read_text())
                submission = output / 'submission'
                (submission / 'flow').mkdir(parents=True)
                features = dict(features=[dict(feature_id='F1')])
                candidate = dict(tests=[dict(test_id='T1', feature_ids=['F1'],
                    requirement_ids=rubric['requirement_ids'], stimulus='Synthetic input history',
                    expected='Synthetic expected output', checker='Synthetic sampling method')])
                (submission / 'flow/features.json').write_text(json.dumps(features))
                (submission / 'flow/testplan.json').write_text(json.dumps(candidate))
                (submission / 'flow/testplan.md').write_text('Synthetic test plan\n')
                request = prepare(view, submission)
                receipt = synthetic_receipt(request)
                result = score(request, receipt)
                self.assertEqual(result['semantic']['f1'], 1.0)
                issue = 'invalid_sampling' if legacy == 'dv-055' else 'wrong_sampling'
                target = rubric['obligations'][0]['obligation_id']
                claim = receipt['assessment']['claims'][-1]
                claim.update(verdict='incorrect', issues=[issue],
                             impacts=[dict(obligation_id=target, component='sampling',
                                           reason='Synthetic wrong sampling window')])
                result = score(request, receipt)
                affected = result['obligation_results'][0]
                self.assertEqual(affected['component_grades']['sampling'], 0)
                self.assertEqual(affected['component_grades']['stimulus'], 2)
                self.assertEqual(affected['finding_caps'][0]['previous_grade'], 2)
                self.assertEqual(result['semantic']['obligation_recall'],
                                 (len(rubric['obligations']) - 1) / len(rubric['obligations']))
                self.assertLess(result['semantic']['f1'], 1.0)
                self.assertTrue(all(r['grade'] == 2 for r in result['obligation_results'][1:]))
                for component in ('expected', 'stimulus'):
                    broken = copy.deepcopy(receipt)
                    broken['assessment']['claims'][-1]['impacts'][0]['component'] = component
                    with self.assertRaisesRegex(ValueError, 'invalid impact component'):
                        score(request, broken)
                broken = copy.deepcopy(receipt)
                broken['assessment']['claims'][-1]['impacts'] = []
                with self.assertRaisesRegex(ValueError, 'requires affected obligations'):
                    score(request, broken)
                # Old malformed receipts must fail explicitly, never lose caps silently.
                broken_request = copy.deepcopy(request)
                broken_request['payload']['rubric']['claim_impact_components'] = ['sampling']
                broken_request['request_id'] = digest({k: v for k, v in broken_request.items() if k != 'request_id'})
                broken['request_id'] = broken_request['request_id']
                with self.assertRaisesRegex(ValueError, 'claim_impact_components'):
                    score(broken_request, broken)

    def test_correct_and_partial_scope_claims_do_not_cap_recall(self):
        row = dict(obligation_id='O1', component_grades={c: 2 for c in COMPONENTS}, reason='Control', issues=[])
        for support in (0, 1, 2):
            recall = [copy.deepcopy(row)]
            apply_claim_impacts(recall, [dict(id='C1', support=support, issues=['partial'], impacts=[])], {'partial': []})
            self.assertEqual(recall[0]['grade'], 2)
        with self.assertRaisesRegex(ValueError, 'only incorrect claims'):
            apply_claim_impacts([row], [dict(id='C1', support=2, issues=['wrong_sampling'],
                impacts=[dict(obligation_id='O1', component='sampling', reason='Control')])],
                {'wrong_sampling': ['sampling']})


if __name__ == '__main__':
    unittest.main()
