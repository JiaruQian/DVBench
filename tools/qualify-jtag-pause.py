"""Run the independent dv-050 pause regression against golden RTL and model."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / 'maintainer/backend'), str(ROOT / 'maintainer')]
from common import configuration, load, save, sha
from worker import Worker


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--config', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--task', type=Path, default=ROOT / 'maintainer/tasks/dv-050')
    args = parser.parse_args()
    task = args.task.resolve()
    config = load(task / 'task.json')
    if config['task_id'] != 'dv-032' or config['dut_top'] != 'adbg_jsp_apb_module':
        raise ValueError('This regression requires the JTAG/APB bridge task')
    worker = Worker(configuration(args.config))
    args.output.mkdir(parents=True, exist_ok=False)
    save(args.output / 'doctor.json', worker.doctor())
    bench = task / 'tests/pause_regression.sv'

    def run(item):
        implementation, offset = item
        files = {'tb/pause_regression.sv': bench.read_bytes()}
        if implementation == 'rtl':
            order = ['rtl/' + name for name in config['rtl_compile_files']]
            files.update({name: (task / name).read_bytes() for name in order})
        else:
            order = ['model/model.sv']
            files[order[0]] = (task / 'solution/reference' / order[0]).read_bytes()
        order += ['tb/pause_regression.sv']
        output = args.output / (implementation + ('-offset' if offset else '-aligned'))
        status = worker.execute(files, order, output, config, top='pause_regression',
                                uvm=False, classify_uvm=False,
                                flags=['+define+REFERENCE'] if implementation == 'reference' else [],
                                simulation_plusargs=['+offset'] if offset else [])
        log = output / 'simulation-console.log.gz'
        text = gzip.open(log, 'rt').read() if log.exists() else ''
        counts = re.findall(r'^PAUSE_REGRESSION_PASS cases=(\d+)$', text, re.M)
        passed = status['status'] == 'EXECUTED' and counts == ['538']
        return dict(implementation=implementation, offset_ns=0.5 if offset else 0,
                    passed=passed, cases=int(counts[0]) if len(counts) == 1 else None,
                    execution=status, directory=str(output))

    with ThreadPoolExecutor(max_workers=2) as pool:
        rows = list(pool.map(run, [(i, p) for i in ('rtl', 'reference') for p in (False, True)]))
    result = dict(status='PASS' if all(r['passed'] for r in rows) else 'FAIL',
                  task_id='dv-050', runtime_id='dv-032', qualification_only=True,
                  testbench_sha256=sha(bench), results=rows)
    save(args.output / 'qualification.json', result)
    print(result)
    raise SystemExit(0 if result['status'] == 'PASS' else 1)


if __name__ == '__main__':
    main()
