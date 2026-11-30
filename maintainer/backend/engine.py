import copy
from pathlib import Path
import time
import subprocess
import sys

from common import inventory, load, save
from native import bindings, compile_inputs, profile_views, sources
from runtime_policy import mutant_variants
from worker import Worker


METRICS = ('LINE', 'COND', 'BRANCH', 'TOGGLE')


def unmeasured(reason):
    return dict(status='NOT_MEASURED', reason=reason, metrics={name: dict(status='NOT_MEASURED', covered=None, total=None, value=None) for name in METRICS})


def aggregate_coverage(results):
    metrics = {}
    for name in METRICS:
        rows = [result.get('metrics', {}).get(name, {}) for result in results]
        complete = bool(rows) and all(row.get('status') in ('MEASURED', 'NO_OBJECTS') and isinstance(row.get('total'), int) and row['total'] >= 0 and isinstance(row.get('covered'), int) and 0 <= row['covered'] <= row['total'] and (row['total'] > 0 or row.get('status') == 'NO_OBJECTS') for row in rows)
        total = sum(row['total'] for row in rows) if complete else None
        covered = sum(row['covered'] for row in rows) if complete else None
        metrics[name] = dict(status=('MEASURED' if total else 'NO_OBJECTS') if complete else 'NOT_MEASURED', covered=covered, total=total, value=100 * covered / total if complete and total else None)
    status = 'NOT_MEASURED' if any(row['status'] == 'NOT_MEASURED' for row in metrics.values()) else 'MEASURED_WITH_EMPTY_METRICS' if any(row['status'] == 'NO_OBJECTS' for row in metrics.values()) else 'MEASURED'
    return dict(status=status, metrics=metrics, profile_count=len(results))


def views(task, submission, output):
    for child, frozen, config, profile in profile_views(task, submission, output):
        name = profile['profile'] if profile else 'native'
        sources(frozen, child, config)
        try:
            bound = bindings(frozen, child, config)
            yield name, child, frozen, config, bound, []
        except ValueError:
            if config['task_id'] != 'dv-044':
                raise
            for index, parameters in enumerate(config['parameter_matrix']):
                effective = copy.deepcopy(config)
                effective['parameter_matrix'] = [parameters]
                bound = bindings(frozen, child, effective, parameters)
                flags = ['-pvalue+' + config['submission_top'] + '.' + key + '=' + str(value) for key, value in parameters.items()]
                yield 'matrix-' + str(index), child, frozen, effective, bound, flags


def isolated_views(task, submission, output):
    command = [sys.executable, '-B', str(Path(__file__).with_name('preflight.py')), str(task), str(submission), str(output)]
    with (output / 'preflight.stderr').open('wb') as diagnostic:
        process = subprocess.run(command, stdout=subprocess.DEVNULL, stderr=diagnostic, timeout=150)
    if process.returncode:
        raise RuntimeError('Native preflight process failed; inspect its private diagnostics')
    result = load(output / 'preflight.json')
    if result['status'] != 'PASS':
        raise ValueError(result['reason'])
    return [(name, Path(child), Path(frozen), config, native, flags) for name, child, frozen, config, native, flags in result['views']]


def evaluate(config, task, submission, output, node='E+coverage', control_simulation_seconds=None, control_jobs=1):
    output.mkdir(parents=True, exist_ok=False)
    frozen = inventory(submission)
    task_files = inventory(task)
    worker = Worker(config)
    worker.doctor()
    root_config = load(task / 'task.json')
    variants = ['golden'] + (mutant_variants(task) if node in ('E', 'E+coverage') else [])
    profiles = []
    try:
        selected = isolated_views(task, submission, output)
    except (ValueError, OSError) as error:
        result = dict(status='CANDIDATE_INPUT_FAILURE', reason=str(error), coverage=unmeasured('Native binding failed'), frozen_submission=frozen)
        save(output / 'result.json', result)
        return result
    for name, child, frozen_view, effective, native, flags in selected:
        if control_simulation_seconds is not None:
            effective = dict(effective, simulation_timeout_seconds=control_simulation_seconds)
        scopes = [item['scope'] for item in native]
        rows = []
        for variant in variants:
            files, ordered, data = compile_inputs(child, frozen_view, effective, variant)
            def execute_seed(seed):
                cell = output / name / variant / ('seed' + str(seed))
                status = worker.execute(files, ordered, cell, effective, seed, variant, scopes if variant == 'golden' else (), runtime_data=data, flags=flags)
                return dict(variant=variant, seed=seed, status=status, directory=str(cell))
            from concurrent.futures import ThreadPoolExecutor, as_completed
            with ThreadPoolExecutor(max_workers=control_jobs) as pool:
                futures = [pool.submit(execute_seed, seed) for seed in (1, 7, 42)]
                for future in as_completed(futures):
                    rows.append(future.result())
                    save(output / 'progress.json', dict(status='RUNNING', profile=name, cells=rows, finished_profiles=len(profiles)))
        golden = sorted((row for row in rows if row['variant'] == 'golden'), key=lambda row: row['seed'])
        if node in ('coverage', 'E+coverage') and all(row['status'].get('normal_completion') for row in golden):
            coverage = worker.coverage([Path(row['directory']) for row in golden], scopes, effective, output / name / 'coverage')
        else:
            coverage = unmeasured('Coverage requires normal completion of all three golden seeds')
        profiles.append(dict(profile=name, native=native, cells=rows, coverage=coverage))
    all_cells = [row for profile in profiles for row in profile['cells']]
    baseline = all(row['status']['status'] == 'PASS' and row['status'].get('normal_completion') for row in all_cells if row['variant'] == 'golden')
    infrastructure = any(row['status']['status'] == 'INFRA_FAILURE' for row in all_cells) or any(profile['coverage']['status'] == 'INFRA_FAILURE' for profile in profiles)
    mutants = []
    for variant in variants[1:]:
        rows = [row for row in all_cells if row['variant'] == variant]
        detected = all(row['status']['status'] == 'CANDIDATE_FAILURE' and row['status'].get('phase') == 'verification' and row['status'].get('normal_completion') and row['status'].get('exit_code') == 0 for row in rows)
        mutants.append(dict(variant=variant, raw_rejected=detected, killed=bool(baseline and detected)))
    result = dict(status='INFRA_ATTENTION' if infrastructure else 'FINISHED', task_id=root_config['task_id'], node=node,
                  profiles=profiles, baseline_all_seeds_pass=baseline, mutant_results=mutants,
                  effective_kills=sum(row['killed'] for row in mutants) if mutants and not infrastructure else None,
                  fixed_mutant_denominator=10 if mutants else None,
                  coverage=aggregate_coverage([profile['coverage'] for profile in profiles]),
                  frozen_submission=frozen, task_inventory=task_files, finished_unix=time.time())
    if control_simulation_seconds is not None:
        result.update(qualification_only=True, control_simulation_timeout_seconds=control_simulation_seconds,
                      published_simulation_timeout_seconds=root_config['simulation_timeout_seconds'])
    if inventory(submission) != frozen or inventory(task) != task_files:
        raise ValueError('Evaluation inputs changed during execution')
    save(output / 'result.json', result)
    return result
