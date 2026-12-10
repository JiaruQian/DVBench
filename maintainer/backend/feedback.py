import base64
from contextlib import contextmanager
import fcntl
import gzip
import hashlib
import hmac
import http.server
import json
import os
from pathlib import Path
import re
import secrets
import threading
import time

from common import REPOSITORY, CATALOG_VERSION, catalog_entry, task_for_state, identifier, inventory, load, relative, save
from engine import isolated_views
from native import compile_inputs, snapshot
from sanitizer import LogSanitizer
from worker import Worker


@contextmanager
def locked(path, blocking=True):
    with path.open('a') as stream:
        fcntl.flock(stream, fcntl.LOCK_EX | (0 if blocking else fcntl.LOCK_NB))
        try:
            yield
        finally:
            fcntl.flock(stream, fcntl.LOCK_UN)


def decode_snapshot(files, destination):
    if not isinstance(files, dict) or not files or len(files) > 256:
        raise ValueError('Expected 1 through 256 ordinary files')
    decoded = {}
    total = 0
    for name, encoded in files.items():
        relative(name)
        if not isinstance(encoded, str):
            raise ValueError('Expected base64 file bytes')
        data = base64.b64decode(encoded, validate=True)
        total += len(data)
        if total > 16 * 1024 * 1024:
            raise ValueError('Snapshot exceeds 16 MiB')
        decoded[name] = data
    for name in decoded:
        if any(parent.as_posix() in decoded for parent in Path(name).parents):
            raise ValueError('File/directory collision')
    destination.mkdir(parents=True, exist_ok=False)
    for name, data in decoded.items():
        target = destination / name
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)
        target.chmod(0o444)
    return inventory(destination)


def register(config, run, task_id, token_file):
    identifier(run)
    entry = catalog_entry(task_id)
    root = Path(config['state_root'])
    root.mkdir(parents=True, exist_ok=True, mode=0o700)
    root.chmod(0o700)
    directory = root / 'runs' / run
    directory.mkdir(parents=True, exist_ok=False, mode=0o700)
    token = secrets.token_urlsafe(48)
    digest = hashlib.sha256(token.encode()).hexdigest()
    tokens = root / 'tokens'
    tokens.mkdir(exist_ok=True, mode=0o700)
    descriptor = os.open(token_file, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(descriptor, 'w') as stream:
        stream.write(token + '\n')
    save(directory / 'run.json', dict(run=run, task_id=task_id, runtime_id=entry['runtime_id'], catalog_version=CATALOG_VERSION, state='OPEN', calls=0, token_sha256=digest, created_unix=time.time()))
    save(tokens / (digest + '.json'), dict(run=run))
    return dict(run=run, task_id=task_id, runtime_id=entry['runtime_id'], catalog_version=CATALOG_VERSION, token_file=str(token_file), state='OPEN')


def authenticate(config, token):
    if not isinstance(token, str) or not 32 <= len(token) <= 256:
        raise PermissionError('Authentication required')
    digest = hashlib.sha256(token.encode()).hexdigest()
    try:
        binding = load(Path(config['state_root']) / 'tokens' / (digest + '.json'))
        directory = Path(config['state_root']) / 'runs' / identifier(binding['run'])
        state = load(directory / 'run.json')
    except (OSError, ValueError, KeyError):
        raise PermissionError('Authentication required') from None
    if not hmac.compare_digest(state['token_sha256'], digest):
        raise PermissionError('Authentication required')
    return directory


def freeze(config, run, submission):
    directory = Path(config['state_root']) / 'runs' / identifier(run)
    with (directory / 'closing').open('x'):
        pass
    with locked(directory / 'feedback.lock'):
        state = load(directory / 'run.json')
        if state['state'] != 'OPEN':
            raise ValueError('Run already frozen')
        hashes = snapshot(submission, directory / 'frozen')
        state.update(state='FROZEN', frozen_submission=hashes, frozen_unix=time.time())
        save(directory / 'run.json', state)
    return dict(run=run, state='FROZEN', files=len(hashes))


def wave_source(config, scopes):
    lines = ['module dvbench_public_wave;', 'initial begin', '$dumpfile("public.vcd");', '$dumplimit(33554432);']
    for scope in scopes:
        for port in config['model_interface']['ports']:
            if not re.fullmatch(r'[A-Za-z_]\w*', port['name']):
                raise ValueError('Unsupported public port name')
            lines.append('$dumpvars(0, ' + scope + '.' + port['name'] + ');')
    return ('\n'.join(lines + ['end', 'endmodule']) + '\n').encode()


def simulate(config, directory, files):
    with locked(directory / 'feedback.lock', blocking=False):
        state = load(directory / 'run.json')
        if state['state'] != 'OPEN' or (directory / 'closing').exists():
            raise ValueError('Feedback is closed for this run')
        if state['calls'] >= 50:
            raise ValueError('Feedback call budget exhausted')
        state['calls'] += 1
        save(directory / 'run.json', state)
        output = directory / 'feedback' / str(state['calls'])
        output.mkdir(parents=True)
        frozen = decode_snapshot(files, output / 'snapshot')
        task = task_for_state(state)
        try:
            selections = isolated_views(task, output / 'snapshot', output)
            name, child, submission, effective, native, flags = selections[(state['calls'] - 1) % len(selections)]
            inputs, sources, data = compile_inputs(child, submission, effective, 'golden')
            scopes = [item['scope'] for item in native]
            inputs['debug/public_wave.sv'] = wave_source(effective, scopes)
            sources.append('debug/public_wave.sv')
            worker = Worker(config)
            worker.doctor()
            status = worker.execute(inputs, sources, output / 'execution', effective, scopes=scopes, runtime_data=data,
                                    flags=[*flags, '-top', 'dvbench_public_wave'], debug=True)
            result = dict(status, profile=name, required_profiles=[selection[0] for selection in selections])
        except ValueError as error:
            sanitizer = LogSanitizer(task, load(task / 'task.json'))
            result = dict(status='POLICY_REJECTED', diagnostic=sanitizer.line(str(error)).strip())
        public = output / 'public'
        public.mkdir()
        artifacts = []
        for filename in ('compile-console.log', 'simulation-console.log'):
            source = output / 'execution' / filename
            if filename == 'simulation-console.log':
                source = source.with_suffix('.log.gz')
            if source.is_file():
                sanitizer = LogSanitizer(task, load(task / 'task.json'))
                opener = gzip.open if source.suffix == '.gz' else open
                with opener(source, 'rt', errors='replace') as stream, (public / filename).open('w') as target:
                    size = 0
                    for line in stream:
                        filtered = sanitizer.line(line)
                        size += len(filtered.encode())
                        if size > 8 * 1024 * 1024:
                            target.write('\n[Diagnostic byte limit reached]\n')
                            break
                        target.write(filtered)
                artifacts.append(filename)
        wave = output / 'execution/build/public.vcd'
        if wave.is_file() and wave.stat().st_size <= 64 * 1024 * 1024:
            import shutil
            shutil.copyfile(wave, public / 'public.vcd')
            artifacts.append('public.vcd')
        result.update(attempt=state['calls'], seed=1, artifacts=artifacts, remaining_calls=50 - state['calls'])
        save(output / 'private-receipt.json', dict(result=result, frozen_submission=frozen))
        save(output / 'response.json', result)
        return result


def artifact(directory, request):
    attempt, name, offset = (request.get(key) for key in ('attempt', 'name', 'offset'))
    if type(attempt) is not int or not 1 <= attempt <= 50 or type(offset) is not int or offset < 0:
        raise ValueError('Invalid artifact position')
    if name not in ('compile-console.log', 'simulation-console.log', 'public.vcd'):
        raise PermissionError('Artifact is not public')
    output = directory / 'feedback' / str(attempt)
    result = load(output / 'response.json')
    if name not in result['artifacts']:
        raise ValueError('Artifact not available')
    path = output / 'public' / name
    with path.open('rb') as stream:
        if offset > path.stat().st_size:
            raise ValueError('Offset exceeds artifact size')
        stream.seek(offset)
        content = stream.read(512 * 1024)
        eof = stream.tell() == path.stat().st_size
    return dict(offset=offset, bytes=len(content), base64=base64.b64encode(content).decode(), eof=eof)


class Server(http.server.ThreadingHTTPServer):
    daemon_threads = True

    def __init__(self, address, config):
        self.config = config
        self.capacity = threading.BoundedSemaphore(16)
        super().__init__(address, Handler)


class Handler(http.server.BaseHTTPRequestHandler):
    def log_message(self, *arguments):
        pass

    def reply(self, code, value):
        body = json.dumps(value, ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_POST(self):
        self.connection.settimeout(60)
        if self.path not in ('/simulate', '/artifact'):
            self.reply(404, dict(error='Unknown route'))
            return
        if not self.server.capacity.acquire(blocking=False):
            self.reply(503, dict(error='Feedback capacity reached'))
            return
        try:
            directory = authenticate(self.server.config, self.headers.get('x-api-key'))
            size = int(self.headers.get('Content-Length', '0'))
            if not 0 < size <= 24 * 1024 * 1024:
                raise ValueError('Request exceeds byte limit')
            body = self.rfile.read(size)
            if len(body) != size:
                raise ValueError('Incomplete request')
            request = json.loads(body)
            if not isinstance(request, dict):
                raise ValueError('Expected a JSON object')
            result = simulate(self.server.config, directory, request.get('files')) if self.path == '/simulate' else artifact(directory, request)
            self.reply(200, result)
        except PermissionError:
            self.reply(403, dict(error='Authentication or artifact authorization failed'))
        except BlockingIOError:
            self.reply(409, dict(error='Another request for this run is active'))
        except (ValueError, KeyError, OSError):
            self.reply(400, dict(error='Invalid request or closed run'))
        except Exception:
            self.reply(503, dict(error='Evaluation infrastructure unavailable; consult the operator'))
        finally:
            self.server.capacity.release()
