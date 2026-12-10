import argparse
import hashlib
import json
from pathlib import Path

from common import REPOSITORY, load, relative, sha
from testplan_claim_impacts import validate_claim_impact_policy


def descriptors(value):
    if isinstance(value, dict):
        if 'content_sha256' in value:
            yield value
        else:
            for entry in value.values():
                yield from descriptors(entry)
    elif isinstance(value, list):
        for entry in value:
            yield from descriptors(entry)


def check(repository):
    rows = []
    for entry in load(repository / 'catalog.json'):
        task = repository / 'maintainer/tasks' / entry['task_id']
        root = task / 'replay'
        path = root / 'manifest.json'
        if not path.is_file():
            rows.append(dict(task_id=entry['task_id'], status='NOT_AVAILABLE'))
            continue
        try:
            for rubric_path in task.rglob('testplan_rubric.json'):
                rubric = load(rubric_path)
                try:
                    validate_claim_impact_policy(rubric.get('claim_impact_components'), rubric['issue_codes'])
                except ValueError as error:
                    raise ValueError(str(rubric_path.relative_to(task)) + ': ' + str(error)) from error
            manifest = load(path)
            if manifest['task_id'] != entry.get('runtime_id', entry['task_id']) or load(task / 'task.json')['task_id'] != manifest['task_id']:
                raise ValueError('Task identity mismatch')
            for name, expected in manifest['task_files'].items():
                if sha(task / relative(name)) != expected:
                    raise ValueError('Bound task file changed: ' + name)
            count = 0
            for descriptor in descriptors(manifest):
                combined = hashlib.sha256()
                for chunk in descriptor.get('chunks', [descriptor]):
                    source = root / relative(chunk['file'])
                    if source.is_symlink():
                        raise ValueError('Replay asset is a symlink')
                    digest = hashlib.sha256()
                    with source.open('rb') as stream:
                        while data := stream.read(1024 * 1024):
                            digest.update(data)
                            combined.update(data)
                    if digest.hexdigest() != chunk['sha256']:
                        raise ValueError('Replay chunk changed: ' + chunk['file'])
                if combined.hexdigest() != descriptor['sha256']:
                    raise ValueError('Replay asset changed')
                count += 1
            if not manifest['rows'] or {row['seed'] for row in manifest['rows']} != {1, 7, 42}:
                raise ValueError('All three seed histories are required')
            rows.append(dict(task_id=task.name, status='PASS', assets=count, manifest_sha256=sha(path)))
        except (OSError, KeyError, ValueError) as error:
            rows.append(dict(task_id=task.name, status='FAIL', reason=str(error)))
    return dict(status='PASS' if all(row['status'] == 'PASS' for row in rows) else 'PARTIAL',
                installed=sum(row['status'] == 'PASS' for row in rows), tasks=len(rows), results=rows)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Verify portable replay assets without licensed tools or model access')
    parser.add_argument('--repository', type=Path, default=REPOSITORY)
    parser.add_argument('--require-all', action='store_true')
    arguments = parser.parse_args()
    result = check(arguments.repository.resolve())
    print(json.dumps(result, indent=2))
    raise SystemExit(1 if any(row['status'] == 'FAIL' for row in result['results']) or arguments.require_all and result['status'] != 'PASS' else 0)
