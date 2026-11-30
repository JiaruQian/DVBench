import argparse
import importlib
import ast
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import time

from evaluation_repairs import (
    REVISION, aggregate_coverage, install_log_classifier, install_runtime, install_semantic_judge, isolated_model,
    record_source, repair_model_contract, repair_typed_binding, replace_once,
)


D_ADAPTERS = {
    'dv-029': 'd029-lognone-v1', 'dv-047': 'd047-v1', 'dv-058': 'd058-v1',
    'dv-075': 'd075-v1', 'dv-077': 'd077-v1', 'dv-081': 'd081-v1', 'dv-087': 'd087-v1',
}


def save(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix('.tmp')
    temporary.write_text(json.dumps(value, ensure_ascii=False, indent=2) + '\n')
    temporary.replace(path)


def select_tools(root, task_id, node):
    infrastructure = root / 'infrastructure'
    if node in ('B', 'C'):
        versions = {'dv-033': 'bc033-v1', 'dv-071': 'bc7175-v1'}
        if task_id not in versions:
            raise ValueError('This repair entry has no semantic adapter for ' + task_id)
        return infrastructure / 'versions' / versions[task_id] / 'tools'
    if node == 'D':
        if task_id not in D_ADAPTERS:
            raise ValueError('This repair entry has no D adapter for ' + task_id)
        return infrastructure / 'versions' / D_ADAPTERS[task_id] / 'tools'
    if task_id not in ('dv-017', 'dv-031', 'dv-044', 'dv-046', 'dv-075', 'dv-081', 'dv-087'):
        raise ValueError('This repair entry has no qualified E/coverage adapter for ' + task_id)
    version = {'dv-017': 'e017-lossless-v1', 'dv-046': 'e046-v2'}.get(task_id, 'e-lossless-scalar-v1')
    return infrastructure / 'versions' / version / 'tools'


def configure(arguments):
    config = json.loads((arguments.task_root / 'task.json').read_text())
    task_id = config['task_id']
    if task_id == 'dv-075':
        rtl = (arguments.task_root / 'rtl/axis_realign.v').read_text()
        for name in ('INPUT_BIG_ENDIAN', 'OUTPUT_BIG_ENDIAN'):
            uses = [line.strip() for line in rtl.splitlines() if name in line]
            if uses != [f'parameter {name}="TRUE";', f'if({name}=="TRUE") begin']:
                raise ValueError('Little-endian parameter equivalence requires requalification for this RTL')
        uses = [line.strip() for line in (arguments.task_root / 'rtl/axi_rdma.v').read_text().splitlines()
                if 'MEM_BIG_ENDIAN' in line or 'STREAM_BIG_ENDIAN' in line]
        if uses != ['parameter STREAM_BIG_ENDIAN="TRUE",', 'parameter MEM_BIG_ENDIAN="TRUE"',
                    '.INPUT_BIG_ENDIAN(MEM_BIG_ENDIAN),', '.OUTPUT_BIG_ENDIAN(STREAM_BIG_ENDIAN)']:
            raise ValueError('Endian forwarding changed; native binding requires requalification')
    tools = select_tools(arguments.runtime_root, task_id, arguments.node)
    if not tools.is_dir():
        raise ValueError('Qualified private adapter is missing: ' + str(tools))
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(tools))
    common = importlib.import_module('common')
    if common.INFRA.resolve() != (arguments.runtime_root / 'infrastructure').resolve():
        raise ValueError('Private adapter still points at another deployment; relocate and qualify it first')
    if not arguments.output.is_relative_to(common.INFRA):
        raise ValueError('This qualified private backend requires outputs under its infrastructure directory')
    if arguments.output.exists():
        raise ValueError('Use a new output directory; retest never consumes old completion files')
    arguments.output.mkdir(parents=True)
    install_log_classifier(tools, arguments.output)
    selected = None
    if arguments.profile_index is not None:
        if task_id != 'dv-044':
            raise ValueError('Profile index is only supported by the multiply matrix adapter')
        selected = config['parameter_matrix'][arguments.profile_index]
    if arguments.node in ('B', 'C'):
        if arguments.public_root is None:
            raise ValueError('--public-root is required for B/C')
        evaluator = importlib.import_module('evaluate_bc')
        sys.path[:0] = [str(tools.parent / 'runtime' / suffix) for suffix in ('transport', 'evaluator', '')]
        judge = importlib.import_module('feature_judge' if arguments.node == 'B' else 'testplan_judge')
        install_semantic_judge(judge, arguments.node)
    elif arguments.node == 'D' and task_id in ('dv-029', 'dv-058'):
        evaluator = importlib.import_module('evaluate_d')
        evaluator.preflight = repair_model_contract(importlib.import_module('model_contract'), task_id, arguments.output)
        if task_id == 'dv-029':
            source = Path(evaluator.__file__).read_text()
            source = replace_once(source, "model=(submission/'model/model.sv').read_bytes()", 'model=isolated_model(submission)')
            evaluator.isolated_model = isolated_model
            record_source(evaluator, source, arguments.output, 'evaluate_d_repaired.py')
            source = Path(evaluator.worker.__file__).read_text()
            source = replace_once(source, "'-full64', '-sverilog', '-timescale=1ns/1ps'",
                                  "'-full64', '-sverilog', '-ignore', 'initializer_driver_checks', '-timescale=1ns/1ps'")
            record_source(evaluator.worker, source, arguments.output, 'worker-effective.py')
    else:
        runtime = importlib.import_module('runtime')
        install_runtime(runtime, task_id, arguments.node, config, arguments.output, selected)
        if task_id == 'dv-046' and arguments.node != 'D':
            repair_typed_binding(importlib.import_module('e046_binding'), arguments.output)
        if arguments.node == 'D':
            evaluator = importlib.import_module('evaluate_d')
        elif task_id in ('dv-017', 'dv-046'):
            evaluator = importlib.import_module('evaluate_profiles')
            if task_id == 'dv-017':
                source = Path(evaluator.__file__).read_text()
                source = replace_once(source, 'runtime.ACTIVE_PROFILE=profile;',
                                      'runtime.ACTIVE_PROFILE=profile;runtime.runtime_original.ACTIVE_PROFILE=profile;')
                source = replace_once(source, '   runtime.ACTIVE_PROFILE=profile\n',
                                      '   runtime.ACTIVE_PROFILE=profile;runtime.runtime_original.ACTIVE_PROFILE=profile\n')
                record_source(evaluator, source, arguments.output, 'profiles_repaired.py')
                original_setup = runtime.setup

                def setup(directory):
                    result = original_setup(directory)
                    assembly = importlib.import_module('profile_feedback')
                    original_source = Path(assembly.__file__).read_text()
                    function = next(item for item in ast.parse(original_source).body if isinstance(item, ast.FunctionDef) and item.name == 'assemble')
                    original_source = '\n'.join(original_source.splitlines()[function.lineno - 1:function.end_lineno])
                    original_source = replace_once(original_source, " if not name.startswith('profiles/')", '')
                    record_source(assembly, original_source, directory, 'profile_feedback_repaired.py')
                    return result

                runtime.setup = setup
        else:
            evaluator = importlib.import_module('evaluate_frozen')
    binding = dict(revision=REVISION, task_id=task_id, node=arguments.node, adapter=str(tools),
                   frozen_submission=common.inventory(arguments.submission), task_inventory=common.inventory(arguments.task_root),
                   selected_profile=selected, started_unix=time.time(), fresh_output=True,
                   repair_source=common.ref(Path(__file__).with_name('evaluation_repairs.py')),
                   entry_source=common.ref(Path(__file__)))
    save(arguments.output / 'retest-binding.json', binding)
    return config, evaluator, common


def check(arguments, config, evaluator, common):
    if arguments.node in ('B', 'C'):
        task = arguments.output / 'task-view'
        shutil.copytree(arguments.task_root, task)
        if (task / 'public').exists():
            shutil.rmtree(task / 'public')
        shutil.copytree(arguments.public_root, task / 'public')
        judge = importlib.import_module('feature_judge' if arguments.node == 'B' else 'testplan_judge')
        request = judge.prepare(task, arguments.submission)
        save(arguments.output / 'prepared-request.json', request)
        return dict(status='PASS', request_id=request['request_id'], paid_requests=0)
    if arguments.node == 'D':
        if hasattr(evaluator, 'setup'):
            evaluator.setup(arguments.output)
        module = importlib.import_module('model_contract')
        if config['task_id'] == 'dv-077':
            try:
                actual = module.interface([evaluator.VERSION / 'types/meta_package.sv', arguments.submission / 'model/model.sv'], 'dvbench_model')
            except ValueError as error:
                return dict(status='CANDIDATE_FAILURE', diagnostic=str(error))
            expected = config['model_interface']
            return dict(status='PASS' if actual['ports'] == expected['ports'] and actual['parameters'] == expected['parameters'] else 'CANDIDATE_FAILURE', actual=actual)
        preflight = module.preflight
        result = preflight(arguments.submission, config['model_interface'])
        if hasattr(evaluator, 'preflight'):
            evaluator.preflight = preflight
        return result
    runtime = importlib.import_module('runtime')
    if config['task_id'] == 'dv-017':
        runtime.ACTIVE_PROFILE = config['parameter_profiles'][0]
        runtime.runtime_original.ACTIVE_PROFILE = runtime.ACTIVE_PROFILE
    if config['task_id'] == 'dv-046':
        importlib.import_module('e046_binding').ACTIVE_PROFILE = config['parameter_profiles'][0]
    worker, feedback, binding = runtime.setup(arguments.output)
    if config['task_id'] in ('dv-017', 'dv-046'):
        rows = []
        for profile in config['parameter_profiles']:
            name = profile['profile']
            target = arguments.output / 'assembled' / name
            if config['task_id'] == 'dv-017':
                importlib.import_module('e017_profiles').assemble(arguments.submission, profile, target)
                runtime.ACTIVE_PROFILE = profile
                runtime.runtime_original.ACTIVE_PROFILE = profile
                effective = importlib.import_module('e017_profiles').effective(config, profile)
                resolved = binding(target, effective)
            else:
                views = importlib.import_module('profile_views')
                views.materialize(views.plan(arguments.submission, name, common.inventory(arguments.submission)), target)
                typed = importlib.import_module('e046_binding')
                typed.ACTIVE_PROFILE = profile
                effective = typed.configuration(arguments.task_root / profile['task'])
                resolved = typed.binding_report(target, effective)
            rows.append(dict(profile=name, binding=resolved))
        return dict(status='PASS' if all(row['binding']['matrix_complete'] for row in rows) else 'INCOMPLETE', profiles=rows)
    resolved = binding(arguments.submission, config)
    return dict(status='PASS' if resolved['matrix_complete'] else 'INCOMPLETE', binding=resolved)


def main(argv=None):
    parser = argparse.ArgumentParser(description='Fresh evaluation with qualified recovery fixes; no candidate regeneration')
    parser.add_argument('--runtime-root', type=Path, default=os.environ.get('DVBENCH_QUALIFIED_RUNTIME'))
    parser.add_argument('--task-root', type=Path, required=True)
    parser.add_argument('--submission', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--node', choices=['B', 'C', 'D', 'E', 'coverage', 'E+coverage'], required=True)
    parser.add_argument('--public-root', type=Path)
    parser.add_argument('--profile-index', type=int)
    parser.add_argument('--check-only', action='store_true')
    arguments = parser.parse_args(argv)
    if arguments.runtime_root is None:
        parser.error('--runtime-root or DVBENCH_QUALIFIED_RUNTIME is required')
    for name in ('runtime_root', 'task_root', 'submission', 'output'):
        setattr(arguments, name, Path(getattr(arguments, name)).resolve())
    config, evaluator, common = configure(arguments)
    if arguments.check_only:
        result = check(arguments, config, evaluator, common)
        save(arguments.output / 'preflight-check.json', result)
        print(json.dumps(result, ensure_ascii=False))
        return 0 if result['status'] == 'PASS' else 2
    if config['task_id'] == 'dv-044' and arguments.profile_index is None:
        initial = check(arguments, config, evaluator, common)
        if initial['status'] != 'PASS':
            results = []
            for index in range(len(config['parameter_matrix'])):
                destination = arguments.output / ('profile-' + str(index))
                command = [sys.executable, '-B', str(Path(__file__)), '--runtime-root', str(arguments.runtime_root),
                           '--task-root', str(arguments.task_root), '--submission', str(arguments.submission),
                           '--output', str(destination), '--node', arguments.node, '--profile-index', str(index)]
                subprocess.run(command, check=True)
                results.append(destination)
            if arguments.node in ('coverage', 'E+coverage'):
                coverage = aggregate_coverage([common.load(path / 'coverage/result.json') for path in results], len(results))
                save(arguments.output / 'coverage/result.json', coverage)
            if arguments.node in ('E', 'E+coverage'):
                matrices = [common.load(path / 'E.json') for path in results]
                save(arguments.output / 'E.json', dict(status='MATRIX_COMPLETE', profiles=matrices,
                     complete_fixed_matrix=all(matrix['complete_fixed_matrix'] for matrix in matrices),
                     observed_cell_count=sum(matrix['observed_cell_count'] for matrix in matrices),
                     expected_cell_count=33 * len(matrices), fixed_mutant_denominator=10,
                     baseline_all_seeds_pass=all(matrix['baseline_all_seeds_pass'] for matrix in matrices),
                     effective_kills=sum(all(matrix['mutant_results'][index]['killed'] for matrix in matrices) for index in range(10))))
            save(arguments.output / 'completion.json', dict(status='FINISHED', revision=REVISION, profiles=[str(path) for path in results]))
            return 0
    if arguments.node in ('B', 'C'):
        evaluator.execute(arguments.task_root, arguments.submission, arguments.output, arguments.node, arguments.public_root)
    elif arguments.node == 'D':
        evaluator.execute(arguments.task_root, arguments.submission, arguments.output)
    else:
        evaluator.execute(arguments.task_root, arguments.submission, arguments.output, arguments.node)
    if common.inventory(arguments.submission) != common.load(arguments.output / 'retest-binding.json')['frozen_submission']:
        raise RuntimeError('Candidate changed during retest')
    print(json.dumps(dict(revision=REVISION, completion=common.load(arguments.output / 'completion.json')), ensure_ascii=False))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
