import hashlib
import json
import os
from pathlib import Path
import re


REPOSITORY = Path(__file__).resolve().parents[2]


def load(path):
    return json.loads(Path(path).read_text())


def save(path, data):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_name(path.name + '.tmp-' + str(os.getpid()))
    temporary.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n')
    temporary.replace(path)


def sha(path):
    digest = hashlib.sha256()
    with Path(path).open('rb') as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b''):
            digest.update(block)
    return digest.hexdigest()


def inventory(root):
    return {path.relative_to(root).as_posix(): sha(path) for path in sorted(Path(root).rglob('*')) if path.is_file()}


def identifier(value):
    if not isinstance(value, str) or not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9_.-]{0,95}', value):
        raise ValueError('Invalid task or run identifier')
    return value


def relative(value):
    if not isinstance(value, str):
        raise ValueError('Expected a relative file path')
    path = Path(value)
    if not re.fullmatch(r'[A-Za-z0-9_./-]+', value) or value == '.' or path.is_absolute() or '..' in path.parts or path.as_posix() != value:
        raise ValueError('Invalid relative file path')
    return path


def configuration(path):
    config = load(path)
    for key in ('state_root', 'vcs_home'):
        config[key] = str(Path(config[key]).expanduser().resolve())
    if not Path(config['vcs_home'], 'bin/vcs').is_file():
        raise ValueError('vcs_home must contain your licensed bin/vcs')
    if config.get('worker_network') in (None, '', 'host', 'bridge'):
        raise ValueError('Configure a dedicated internal license-only Docker network')
    if not config.get('worker_image') or not config.get('license_file'):
        raise ValueError('worker_image and license_file are required')
    return config


CATALOG_VERSION = 'v1.0'


def catalog_entry(task_id, *, namespace='public', repository=REPOSITORY):
    """Resolve a versioned public ID or an immutable runtime identity explicitly."""
    key = {'public': 'task_id', 'runtime': 'runtime_id'}[namespace]
    rows = [row for row in load(repository / 'catalog.json') if row.get(key, row['task_id']) == task_id]
    if len(rows) != 1:
        raise ValueError('Unknown or ambiguous ' + namespace + ' task identity: ' + str(task_id))
    return rows[0]


def task_for_state(state, repository=REPOSITORY):
    """Old run receipts use the pre-v1.0 ID namespace; never reinterpret them."""
    version = state.get('catalog_version')
    if version is None:
        entry = catalog_entry(state['task_id'], namespace='runtime', repository=repository)
    elif version == CATALOG_VERSION:
        entry = catalog_entry(state['task_id'], repository=repository)
        if state.get('runtime_id') != entry['runtime_id']:
            raise ValueError('Run task binding does not match the versioned catalog')
    else:
        raise ValueError('Unsupported run catalog version: ' + str(version))
    return repository / 'maintainer/tasks' / entry['task_id']


def bind_public_result(task, output, result):
    """Expose the publication ID while preserving the frozen evaluator identity."""
    runtime_id = load(task / 'task.json')['task_id']
    result = dict(result, task_id=task.name, runtime_id=runtime_id, catalog_version=CATALOG_VERSION)
    path = output / 'result.json'
    if path.is_file():
        save(path, result)
    return result
