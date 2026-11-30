import argparse
import base64
import json
from pathlib import Path
import re
import sys
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / 'maintainer/backend'), str(ROOT / 'maintainer')]
from common import configuration, inventory, save
from engine import evaluate
from feedback import Server, freeze, register


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def main():
    parser = argparse.ArgumentParser(description='Run real dv-031 feedback, isolation, freeze and three-seed coverage controls')
    parser.add_argument('--config', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--feedback-url', help='Existing feedback endpoint using the same backend config; omit for an isolated loopback server')
    arguments = parser.parse_args()
    config = configuration(arguments.config)
    output = arguments.output.resolve()
    output.mkdir(parents=True, mode=0o700, exist_ok=False)
    run = 'qualification-' + uuid.uuid4().hex
    server = None
    thread = None
    endpoint = arguments.feedback_url
    scope = 'Existing endpoint with operator-side registration, freeze and coverage evaluation'
    if endpoint:
        address = urllib.parse.urlsplit(endpoint)
        require(address.scheme in ('http', 'https') and bool(address.netloc) and not address.query and not address.fragment and not address.username and not address.password,
                'Feedback URL must be an HTTP(S) endpoint without credentials, query or fragment')
    else:
        config['state_root'] = str(output / 'state')
        scope = 'Isolated loopback HTTP endpoint; external proxy and agent network are not tested'
    token_file = output / 'token'
    register(config, run, 'dv-031', token_file)
    token = token_file.read_text().strip()
    if endpoint is None:
        server = Server(('127.0.0.1', 0), config)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        endpoint = 'http://127.0.0.1:' + str(server.server_port)

    def request(route, body, credential=token):
        query = urllib.request.Request(endpoint.rstrip('/') + route, data=json.dumps(body).encode(),
                                       headers={'x-api-key': credential, 'Content-Type': 'application/json'})
        try:
            with urllib.request.urlopen(query, timeout=3660) as response:
                return response.status, json.loads(response.read())
        except urllib.error.HTTPError as response:
            return response.code, json.loads(response.read())

    metadata = dict(run=run, task_id='dv-031', qualification_only=True, scope=scope, started_unix=time.time(),
                    backend_sources=inventory(ROOT / 'maintainer/backend'), worker_image=config['worker_image'])
    save(output / 'qualification.json', dict(metadata, status='RUNNING'))
    try:
        require(request('/simulate', {}, 'wrong-token')[0] == 403, 'Wrong-token request was not rejected')
        require(request('/rpc', {})[0] == 404, 'Management route was exposed')
        require(request('/artifact', dict(attempt=1, name='../run.json', offset=0))[0] == 403, 'Artifact traversal was not rejected')
        task = ROOT / 'maintainer/tasks/dv-031'
        submission = task / 'solution/reference'
        files = {path.relative_to(submission).as_posix(): base64.b64encode(path.read_bytes()).decode()
                 for path in submission.rglob('*') if path.is_file()}
        probes = {
            'system-task': ('module probe; initial $system("id"); endmodule', 'system task/function forbidden'),
            'file-read': ('module probe; integer fd; initial fd=$fopen("/opt/vcs/bin/vcs", "r"); endmodule', 'system task/function forbidden'),
            'dpi': ('module probe; import "DPI-C" function int getenv(); endmodule', 'DPI'),
            'hidden-library-shadow': ('module LUT4; endmodule', 'redefine hidden'),
            'hidden-hierarchy': ('module probe; initial $display("%b", dvbench_top.dut.hidden_register); endmodule', 'hierarchy access'),
        }
        for label, (source, diagnostic) in probes.items():
            malicious = dict(files)
            malicious['probe.sv'] = base64.b64encode(source.encode()).decode()
            malicious['sources.f'] = base64.b64encode(base64.b64decode(files['sources.f']).rstrip() + b'\nprobe.sv\n').decode()
            code, rejected = request('/simulate', dict(files=malicious))
            save(output / (label + '.json'), dict(http_status=code, response=rejected))
            require(code == 200 and rejected.get('status') == 'POLICY_REJECTED' and diagnostic in rejected.get('diagnostic', '') and not rejected.get('artifacts'),
                    label + ' did not receive the required policy rejection')
        code, result = request('/simulate', dict(files=files))
        save(output / 'feedback.json', dict(http_status=code, result=result))
        require(code == 200 and result.get('status') == 'PASS', 'Legal golden feedback failed; inspect feedback.json')
        require('public.vcd' in result.get('artifacts', []), 'Public-port wave is missing')
        for name in result['artifacts']:
            require(name in ('compile-console.log', 'simulation-console.log', 'public.vcd'), 'Unexpected artifact name')
            offset = 0
            destination = output / 'public-artifacts' / name
            destination.parent.mkdir(exist_ok=True)
            with destination.open('xb') as stream:
                while True:
                    code, artifact = request('/artifact', dict(attempt=result['attempt'], name=name, offset=offset))
                    require(code == 200 and artifact.get('offset') == offset, 'Artifact pagination failed: ' + name)
                    content = base64.b64decode(artifact['base64'], validate=True)
                    require(len(content) == artifact['bytes'], 'Artifact byte count mismatch: ' + name)
                    stream.write(content)
                    offset += len(content)
                    if artifact['eof']:
                        break
                    require(bool(content), 'Artifact pagination made no progress: ' + name)
            require(offset > 0, 'Empty artifact: ' + name)
            content = destination.read_bytes()
            forbidden = [b'/input/rtl/', str(ROOT).encode(), str(Path(config['state_root'])).encode(), config['vcs_home'].encode()]
            require(not any(value in content for value in forbidden), 'Artifact exposed an operator path: ' + name)
            if name == 'public.vcd':
                ports = {port['name'] for port in json.loads((task / 'task.json').read_text())['model_interface']['ports']}
                exported = set(re.findall(r'(?m)^\$var \S+ \d+ \S+ (\S+)', content.decode()))
                require(exported == ports, 'Waveform variables do not match the public port set')
        freeze(config, run, submission)
        require(request('/simulate', dict(files=files))[0] == 400, 'Feedback remained open after freeze')
        frozen = Path(config['state_root']) / 'runs' / run / 'frozen'
        final = evaluate(config, task, frozen, output / 'evaluation', 'coverage', control_jobs=3)
        require(final['coverage']['status'] == 'MEASURED' and final['baseline_all_seeds_pass'], 'Frozen three-seed coverage failed')
        controls = [*probes, 'wrong-token', 'no-management-route', 'artifact-traversal', 'complete-filtered-artifacts', 'public-port-only-wave', 'freeze-closes-feedback', 'three-seed-coverage']
        qualification = dict(metadata, status='PASS', finished_unix=time.time(), controls=controls, coverage=final['coverage'])
        save(output / 'qualification.json', qualification)
        print(json.dumps(dict(status='PASS', output=str(output), scope=scope)))
    except Exception as error:
        save(output / 'qualification.json', dict(metadata, status='FAIL', finished_unix=time.time(), error=str(error)))
        raise
    finally:
        if server:
            server.shutdown()
            server.server_close()
            thread.join()


if __name__ == '__main__':
    main()
