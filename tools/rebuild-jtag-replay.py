"""Rebind existing dv-050 histories and add independently checked pause histories."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
import hashlib
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / 'maintainer/backend'), str(ROOT / 'maintainer')]
from common import configuration, load, save, sha
from replay import asset
from worker import Worker


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--config', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--task', type=Path, default=ROOT / 'maintainer/tasks/dv-050')
    args = parser.parse_args()
    task = args.task.resolve()
    root = task / 'replay'
    manifest = load(root / 'manifest.json')
    if manifest['task_id'] != 'dv-032' or manifest['source_version'] != 'd032-v1':
        raise ValueError('Expected the original d032-v1 replay bundle')
    args.output.mkdir(parents=True, exist_ok=False)
    previous_digest = sha(root / 'manifest.json')
    save(args.output / 'previous-manifest.json', manifest)
    config = load(task / 'task.json')
    worker = Worker(configuration(args.config))
    save(args.output / 'doctor.json', worker.doctor())
    order = ['rtl/' + name for name in config['rtl_compile_files']]
    rtl = {name: (task / name).read_bytes() for name in order}
    replay_template = asset(root, manifest['rows'][0]['replay'])

    def run_old(history):
        replay = asset(root, history['replay'])
        needle = b'dvbench_model  candidate('
        if replay.count(needle) != 1:
            raise ValueError('Unexpected model replay wrapper')
        replay = replay.replace(needle, config['dut_top'].encode() + b' candidate(')
        files = dict(rtl, **{'replay.sv': replay})
        data = {name: asset(root, desc) for name, desc in history['runtime'].items()}
        output = args.output / ('original-' + history['name'])
        status = worker.execute(files, order + ['replay.sv'], output, config,
                                seed=history['seed'], top=history['top'],
                                runtime_data=data, uvm=False, classify_uvm=False)
        if status['status'] != 'EXECUTED':
            raise RuntimeError('Golden replay execution failed: ' + str(output))
        text = gzip.open(output / 'simulation-console.log.gz', 'rt').read()
        actual = [(int(t), bits.lower()) for t, bits in re.findall(r'^D_OUT (\d+) ([01xz]+)$', text, re.M)]
        expected = json.loads(asset(root, history['trusted']['expected.json']))['outputs']
        if 'D_REPLAY_COMPLETE' not in text or [t for t, _ in actual] != [r[0] for r in expected]:
            raise RuntimeError('Incomplete golden replay: ' + str(output))
        differences = sum(any(m == '1' and a != b for a, b, m in zip(bits, wanted, mask))
                          for (_, bits), (_, wanted, mask) in zip(actual, expected))
        if differences:
            raise RuntimeError('Old expected outputs require regeneration: ' + str(output))
        return dict(history=history['name'], points=len(actual), different_points=0)

    with ThreadPoolExecutor(max_workers=3) as pool:
        old_validation = list(pool.map(run_old, manifest['rows']))
    save(args.output / 'existing-history-validation.json', old_validation)

    def capture(seed):
        output = args.output / ('capture-pause-seed' + str(seed))
        files = dict(rtl, **{'pause_regression.sv': (task / 'tests/pause_regression.sv').read_bytes()})
        phase = {1: 0, 7: 500, 42: 1500}[seed]
        status = worker.execute(files, order + ['pause_regression.sv'], output, config,
                                seed=seed, top='pause_regression', uvm=False, classify_uvm=False,
                                flags=['+define+CAPTURE_REPLAY'],
                                simulation_plusargs=['+phase_ps=' + str(phase)])
        log = output / 'simulation-console.log.gz'
        text = gzip.open(log, 'rt').read() if log.exists() else ''
        if status['status'] != 'EXECUTED' or not re.search(r'^PAUSE_REGRESSION_PASS cases=538$', text, re.M):
            raise RuntimeError('Independent pause checks failed: ' + str(output))
        rows = []
        for line in (output / 'build/pause-expected.txt').read_text().splitlines():
            t, bits, mask = line.split()
            rows.append([int(t), bits.lower(), mask])
        if not rows or any(len(bits) != 13 or len(mask) != 13 for _, bits, mask in rows):
            raise ValueError('Malformed pause samples')
        if any(a[0] >= b[0] for a, b in zip(rows, rows[1:])):
            raise ValueError('Pause samples must have unique increasing timestamps')
        return seed, phase, output, rows

    with ThreadPoolExecutor(max_workers=3) as pool:
        captured = list(pool.map(capture, (1, 7, 42)))

    def store(name, data):
        target = root / name
        if target.exists():
            raise ValueError('Refusing to replace a previously generated replay: ' + str(target))
        target.parent.mkdir(parents=True, exist_ok=True)
        packed = gzip.compress(data, mtime=0)
        target.write_bytes(packed)
        return dict(file=name, gzip=True, sha256=hashlib.sha256(packed).hexdigest(),
                    content_sha256=hashlib.sha256(data).hexdigest())

    for seed, phase, output, rows in captured:
        name = 'pause-seed' + str(seed)
        runtime = {
            'inputs.txt': store(name + '/runtime/inputs.txt.gz', (output / 'build/pause-inputs.txt').read_bytes()),
            'samples.txt': store(name + '/runtime/samples.txt.gz', ''.join(str(r[0]) + '\n' for r in rows).encode()),
        }
        expected = (json.dumps(dict(seed=seed, outputs=rows), separators=(',', ':')) + '\n').encode()
        manifest['rows'].append(dict(name=name, seed=seed, profile=None, runtime=runtime,
            trusted={'expected.json': store(name + '/trusted/expected.json.gz', expected)},
            top='replay_top', total_points=len(rows),
            replay=store(name + '/replay.sv.gz', replay_template), tck_phase_ps=phase))
    changed = []
    for name, before in list(manifest['task_files'].items()):
        after = sha(task / name)
        if after != before:
            changed.append(dict(path=name, before_sha256=before, after_sha256=after))
        manifest['task_files'][name] = after
    manifest['task_files']['tests/pause_regression.sv'] = sha(task / 'tests/pause_regression.sv')
    manifest['source_version'] = 'd032-pause-v2'
    manifest['scope'] += ' Three independent pin-level pause histories cover both directions, byte boundaries, Update, reset and full FIFOs at 0/0.5/1.5 ns TCK phases.'
    manifest['qualification'] = 'GOLDEN_CAPTURE_VALIDATED_PENDING_MODEL_CONTROLS'
    manifest['binding_migrations'] = manifest.get('binding_migrations', []) + [dict(
        reason='Issue #2: shift-qualified read/write state transitions and pause regression',
        previous_manifest_sha256=previous_digest, original_histories_revalidated=old_validation,
        changed_task_files=changed, added_histories=['pause-seed1', 'pause-seed7', 'pause-seed42'])]
    save(root / 'manifest.json', manifest)
    save(args.output / 'rebuild.json', dict(status='CAPTURE_VALIDATED', previous_manifest_sha256=previous_digest,
         manifest_sha256=sha(root / 'manifest.json'), original_histories=old_validation,
         added_histories=[dict(seed=s, phase_ps=p, points=len(rows)) for s, p, _, rows in captured]))
    print('Rebuilt d032-pause-v2; qualify corrected and previous models before release.')


if __name__ == '__main__':
    main()
