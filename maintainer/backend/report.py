from pathlib import Path

from common import inventory, load, task_for_state, CATALOG_VERSION


def export(config, run):
    root = Path(config['state_root']) / 'runs' / run
    state = load(root / 'run.json')
    if state['state'] != 'FROZEN' or inventory(root / 'frozen') != state['frozen_submission']:
        raise ValueError('The frozen submission is missing or changed')
    nodes = {}
    pending = []
    for node in ('B', 'C', 'D', 'E+coverage'):
        path = root / 'evaluation' / node / 'result.json'
        if not path.is_file():
            pending.append(node)
            nodes[node] = dict(status='NOT_EVALUATED')
            continue
        result = load(path)
        if result.get('qualification_only'):
            raise ValueError('Maintenance controls cannot be exported as candidate evaluation')
        if result.get('frozen_submission') != state['frozen_submission']:
            raise ValueError('Evaluation result belongs to a different frozen submission')
        keys = ('status', 'score', 'semantic') if node in ('B', 'C') else ('status', 'different_points', 'total_points') if node == 'D' else ('status', 'baseline_all_seeds_pass', 'effective_kills', 'fixed_mutant_denominator', 'coverage')
        nodes[node] = {key: result[key] for key in keys if key in result}
        expected = ('PROVISIONAL_ASSESSED', 'ASSESSED') if node in ('B', 'C') else ('EVALUATED',) if node == 'D' else ('FINISHED',)
        if result.get('status') not in expected:
            pending.append(node)
        if node == 'E+coverage' and result.get('coverage', {}).get('status') not in ('MEASURED', 'MEASURED_WITH_EMPTY_METRICS'):
            pending.append('coverage')
    public_task = task_for_state(state)
    runtime_id = load(public_task / 'task.json')['task_id']
    return dict(status='PARTIAL' if pending else 'EVALUATED', run=run, pending=pending,
                aggregate_score=None, tasks=[dict(task_id=public_task.name, runtime_id=runtime_id, catalog_version=CATALOG_VERSION, **nodes)])
