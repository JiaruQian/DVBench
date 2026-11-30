import gzip
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor, as_completed

from common import inventory, load, relative, save, sha
from worker import Worker


def asset(root, descriptor):
    chunks = descriptor.get('chunks', [descriptor])
    parts = []
    for chunk in chunks:
        path = root / relative(chunk['file'])
        if sha(path) != chunk['sha256']:
            raise ValueError('Replay asset chunk hash mismatch')
        parts.append(path.read_bytes())
    stored = b''.join(parts)
    if hashlib.sha256(stored).hexdigest() != descriptor['sha256']:
        raise ValueError('Replay asset hash mismatch')
    data = gzip.decompress(stored) if descriptor.get('gzip') else stored
    if hashlib.sha256(data).hexdigest() != descriptor['content_sha256']:
        raise ValueError('Replay content hash mismatch')
    return data


def evaluate(config, task, submission, output, control_jobs=1):
    if control_jobs not in (1, 2, 3):
        raise ValueError('Replay concurrency must be between one and three')
    output.mkdir(parents=True, exist_ok=False)
    frozen = inventory(submission)
    root = task / 'replay'
    if not (root / 'manifest.json').is_file():
        result = dict(status='NOT_AVAILABLE', reason='Qualified independent replay assets are not installed for this task',
                      different_points=None, total_points=None, frozen_submission=frozen)
        save(output / 'result.json', result)
        return result
    manifest_digest = sha(root / 'manifest.json')
    manifest = load(root / 'manifest.json')
    task_config = load(task / 'task.json')
    if manifest['task_id'] != task_config['task_id']:
        raise ValueError('Replay task identity mismatch')
    if any(sha(task / relative(name)) != digest for name, digest in manifest['task_files'].items()):
        raise ValueError('Task differs from the qualified replay assets')
    command = [sys.executable, '-B', str(Path(__file__).with_name('replay_contract.py')), str(task), str(submission), str(output)]
    with (output / 'model-contract.stderr').open('wb') as diagnostic:
        process = subprocess.run(command, stdout=subprocess.DEVNULL, stderr=diagnostic, timeout=150)
    if process.returncode:
        raise RuntimeError('Model contract process failed; inspect its private diagnostics')
    contract = load(output / 'model-contract.json')
    if contract['status'] != 'PASS':
        result = dict(status='MODEL_FORMAT_REJECTED', contract=contract, different_points=None, total_points=None, frozen_submission=frozen)
        save(output / 'result.json', result)
        return result
    model = (submission / 'model/model.sv').read_bytes()
    if task_config['task_id'] == 'dv-029':
        from evaluation_repairs import isolated_model
        model = isolated_model(submission)
    from validate_submission import debug_restrictions, source_view
    try:
        policy_text = model.decode()
        if task_config['task_id'] == 'dv-081':
            from native import sources
            sources(submission, task, task_config)
            policy_text = re.sub(r'\$readmem[hb]\b', '$display', policy_text)
        code, instances = debug_restrictions(policy_text, task_config)
        if instances or re.search(r'\bimport\s*"DPI|\b(?:d_replay|replay|replay_top|dvbench_top|oracle)\s*[.:]', source_view(policy_text)):
            raise ValueError('Independent model may not access the design or replay harness')
    except ValueError as error:
        result = dict(status='MODEL_POLICY_REJECTED', reason=str(error), different_points=None, total_points=None, frozen_submission=frozen)
        save(output / 'result.json', result)
        return result
    worker = Worker(config)
    worker.doctor()
    rows = []
    names = [history['name'] for history in manifest['rows']]
    if len(names) != len(set(names)):
        raise ValueError('Replay histories require distinct output names')

    def execute_history(history):
        name = history['name']
        relative(name)
        cell = output / name
        files = {filename: asset(root, descriptor) for filename, descriptor in manifest.get('public_sources', {}).items()}
        files.update({filename: asset(root, descriptor) for filename, descriptor in history.get('public_sources', {}).items()})
        files.update({history.get('model_filename', 'model/model.sv'): model,
                      history.get('replay_filename', 'replay.sv'): asset(root, history['replay'])})
        data = {filename: asset(root, descriptor) for filename, descriptor in history['runtime'].items()}
        flags = ['-ignore', 'initializer_driver_checks'] if task_config['task_id'] == 'dv-029' else []
        flags += history.get('compile_flags', [])
        execution_config = dict(task_config)
        if 'simulation_timeout_seconds' in history:
            execution_config['simulation_timeout_seconds'] = history['simulation_timeout_seconds']
        status = worker.execute(files, history.get('sources', list(files)), cell, execution_config, seed=history['seed'], top=history['top'],
                                runtime_data=data, uvm=history.get('uvm', False), flags=flags, classify_uvm=False,
                                simulation_plusargs=history.get('simulation_plusargs', []))
        invocation = load(cell / 'invocation.json')
        raw = dict(status, compile_exit_code=invocation['compile']['exit_code'], simulation_exit_code=invocation.get('simulation', {}).get('exit_code'))
        if status['status'] == 'EXECUTED':
            trusted = output / 'trusted' / name
            trusted.mkdir(parents=True)
            for filename, descriptor in history['trusted'].items():
                destination = trusted / relative(filename)
                destination.parent.mkdir(parents=True, exist_ok=True)
                destination.write_bytes(asset(root, descriptor))
            comparator = cell / 'comparators'
            comparator.mkdir()
            for filename, descriptor in manifest['comparators'].items():
                (comparator / relative(filename)).write_bytes(asset(root, descriptor))
            request = dict(task_config=task_config, history=history, execution=str(cell), trusted=str(trusted), raw=raw)
            save(cell / 'comparison-request.json', request)
            process = subprocess.run([sys.executable, '-B', str(comparator / 'compare.py'), str(cell / 'comparison-request.json')], capture_output=True, timeout=600)
            (cell / 'comparison.stderr').write_bytes(process.stderr)
            row = json.loads(process.stdout) if process.returncode == 0 else dict(status='INFRA_FAILURE', reason='Trusted comparator failed', different_points=None, total_points=None)
        else:
            row = dict(status='INFRA_FAILURE' if status['status'] in ('INFRA_FAILURE', 'TIMEOUT') else 'MODEL_EXECUTION_FAILED', raw=raw, different_points=None, total_points=None)
        row.update(seed=history['seed'], profile=history.get('profile'), execution=str(cell))
        return row

    with ThreadPoolExecutor(max_workers=control_jobs) as pool:
        futures = {pool.submit(execute_history, history): index for index, history in enumerate(manifest['rows'])}
        finished = {}
        for future in as_completed(futures):
            finished[futures[future]] = future.result()
            rows = [finished[index] for index in sorted(finished)]
            save(output / 'progress.json', dict(status='RUNNING', rows=rows, planned=len(manifest['rows'])))
    complete = bool(rows) and all(row['status'] == 'EVALUATED' for row in rows)
    result = dict(status='EVALUATED' if complete else 'PARTIAL', rows=rows,
                  different_points=sum(row['different_points'] for row in rows) if complete else None,
                  total_points=sum(row['total_points'] for row in rows) if complete else None,
                  frozen_submission=frozen, replay_manifest_sha256=manifest_digest, scope=manifest['scope'])
    if inventory(submission) != frozen or sha(root / 'manifest.json') != manifest_digest:
        raise ValueError('Frozen submission or replay manifest changed during independent replay')
    save(output / 'result.json', result)
    return result
