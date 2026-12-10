import argparse
import json
import os
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from common import REPOSITORY, configuration, identifier, load, save, task_for_state, bind_public_result
from engine import evaluate
from feedback import Server, freeze, register
from worker import Worker


def execute_node(config, task, submission, output, node, control_jobs=1):
    if node == 'D':
        from replay import evaluate as evaluate_replay
        return evaluate_replay(config, task, submission, output, control_jobs=control_jobs)
    if node in ('B', 'C'):
        from judge import evaluate as evaluate_judge
        return evaluate_judge(config, task, submission, output, node)
    return evaluate(config, task, submission, output, node, control_jobs=control_jobs)


def main():
    parser = argparse.ArgumentParser(description='DVBench operator backend and isolated golden feedback')
    parser.add_argument('--config', required=True, type=Path)
    commands = parser.add_subparsers(dest='command', required=True)
    commands.add_parser('doctor')
    report = commands.add_parser('export')
    report.add_argument('--run', required=True, type=identifier)
    report.add_argument('--output', required=True, type=Path)
    server = commands.add_parser('serve-feedback')
    server.add_argument('--bind', default='127.0.0.1')
    server.add_argument('--port', type=int, default=8080)
    create = commands.add_parser('register')
    create.add_argument('--run', required=True, type=identifier)
    create.add_argument('--task', required=True, type=identifier)
    create.add_argument('--token-file', required=True, type=Path)
    frozen = commands.add_parser('freeze')
    frozen.add_argument('--run', required=True, type=identifier)
    frozen.add_argument('--submission', required=True, type=Path)
    execution = commands.add_parser('evaluate')
    execution.add_argument('--run', required=True, type=identifier)
    execution.add_argument('--node', choices=['B', 'C', 'D', 'E', 'coverage', 'E+coverage'], default='E+coverage')
    direct = commands.add_parser('evaluate-control')
    direct.add_argument('--task', required=True, type=identifier)
    direct.add_argument('--submission', required=True, type=Path)
    direct.add_argument('--output', required=True, type=Path)
    direct.add_argument('--node', choices=['B', 'C', 'D', 'E', 'coverage', 'E+coverage'], default='coverage')
    direct.add_argument('--control-simulation-seconds', type=int)
    direct.add_argument('--control-jobs', type=int, choices=[1, 2, 3], default=1)
    arguments = parser.parse_args()
    config = configuration(arguments.config)
    if arguments.command == 'doctor':
        import pyslang
        result = dict(Worker(config).doctor(), parser_version=pyslang.__version__, tasks=len(load(REPOSITORY / 'catalog.json')),
                      qualification='PARTIAL', independent_replay_tasks=sorted(path.parent.parent.name for path in (REPOSITORY / 'maintainer/tasks').glob('*/replay/manifest.json')),
                      scope='Worker network/image and local catalog only; no model request or simulator execution')
    elif arguments.command == 'serve-feedback':
        Worker(config).doctor()
        with Server((arguments.bind, arguments.port), config) as server:
            server.serve_forever()
        return
    elif arguments.command == 'register':
        result = register(config, arguments.run, arguments.task, arguments.token_file)
    elif arguments.command == 'export':
        from report import export
        result = export(config, arguments.run)
        save(arguments.output, result)
    elif arguments.command == 'freeze':
        result = freeze(config, arguments.run, arguments.submission)
    elif arguments.command == 'evaluate-control':
        if arguments.task not in {row['task_id'] for row in load(REPOSITORY / 'catalog.json')}:
            raise ValueError('Unknown task')
        task = REPOSITORY / 'maintainer/tasks' / arguments.task
        if arguments.control_simulation_seconds is not None:
            if arguments.node != 'coverage' or not 1 <= arguments.control_simulation_seconds <= 86400:
                raise ValueError('The maintenance-only timeout override requires coverage and 1–86400 seconds')
            result = evaluate(config, task, arguments.submission.resolve(), arguments.output.resolve(), arguments.node,
                              control_simulation_seconds=arguments.control_simulation_seconds, control_jobs=arguments.control_jobs)
        else:
            result = execute_node(config, task, arguments.submission.resolve(), arguments.output.resolve(), arguments.node,
                                  control_jobs=arguments.control_jobs)
    else:
        root = Path(config['state_root']) / 'runs' / arguments.run
        state = load(root / 'run.json')
        if state['state'] != 'FROZEN':
            raise ValueError('Freeze the run after stopping the answering agent')
        result = execute_node(config, task_for_state(state), root / 'frozen', root / 'evaluation' / arguments.node, arguments.node)
    if arguments.command == 'evaluate-control':
        result = bind_public_result(task, arguments.output.resolve(), result)
    elif arguments.command == 'evaluate':
        result = bind_public_result(task_for_state(state), root / 'evaluation' / arguments.node, result)
    print(json.dumps(result, ensure_ascii=False))


if __name__ == '__main__':
    main()
