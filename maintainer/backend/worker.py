import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import threading
import time
import uuid

from common import relative, save, sha
from classify_simulation import classify_file
from compiler import coverage_source, flags as compiler_flags


class Worker:
    def __init__(self, config):
        self.config = config

    def doctor(self):
        process = subprocess.run(['docker', 'network', 'inspect', self.config['worker_network']], capture_output=True, timeout=30, check=True)
        network = json.loads(process.stdout)[0]
        if not network.get('Internal'):
            raise ValueError('HDL workers require an internal network with only the license relay')
        allowed = set(self.config.get('license_containers', []))
        peers = {entry['Name'] for entry in network.get('Containers', {}).values()}
        if not allowed or not allowed.issubset(peers):
            raise ValueError('License relay is absent from the internal network')
        for name in peers - allowed:
            process = subprocess.run(['docker', 'inspect', name], capture_output=True, timeout=30)
            if process.returncode:
                current = subprocess.run(['docker', 'network', 'inspect', self.config['worker_network']], capture_output=True, timeout=30, check=True)
                connected = {entry['Name'] for entry in json.loads(current.stdout)[0].get('Containers', {}).values()}
                if name not in connected:
                    continue
                raise ValueError('Unable to verify a connected license-network peer')
            labels = json.loads(process.stdout)[0]['Config'].get('Labels') or {}
            if not name.startswith('dvbench-native-') or labels.get('dvbench.worker') != 'portable-v1':
                raise ValueError('Unexpected peer on the license network')
        for name in sorted(allowed):
            process = subprocess.run(['docker', 'exec', name, 'cat', '/proc/sys/net/ipv4/ip_forward'], capture_output=True, timeout=30)
            if process.returncode or process.stdout.strip() != b'0':
                raise ValueError('License relay must have net.ipv4.ip_forward=0: ' + name)
        subprocess.run(['docker', 'image', 'inspect', self.config['worker_image']], capture_output=True, timeout=30, check=True)
        return dict(status='PASS', internal_network=True, license_peers=sorted(peers & allowed), license_forwarding_disabled=True)

    def base(self, directory, owner, inputs=None):
        config = self.config
        command = ['docker', 'run', '--rm', '--log-driver', 'none', '--name', owner,
                   '--label', 'dvbench.worker=portable-v1', '--network', config['worker_network'],
                   '--read-only', '--cap-drop', 'ALL', '--security-opt', 'no-new-privileges',
                   '--user', '65534:65534', '--pids-limit', '128', '--memory', '8g', '--cpus', '4',
                   '--ulimit', 'fsize=1073741824:1073741824', '--tmpfs', '/tmp:rw,nosuid,nodev,size=512m',
                   '-v', config['vcs_home'] + ':/opt/vcs:ro', '-v', str(directory.resolve()) + ':/run:rw',
                   '-w', '/run', '-e', 'HOME=/tmp', '-e', 'VCS_HOME=/opt/vcs',
                   '-e', 'PATH=/opt/vcs/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin',
                   '-e', 'LM_LICENSE_FILE=' + config['license_file'], '-e', 'SNPSLMD_LICENSE_FILE=' + config['license_file'],
                   '-e', 'TMPDIR=/tmp', '-e', 'TMP=/tmp', '-e', 'TEMP=/tmp', '-e', 'VCS_TMPDIR=/tmp', '-e', 'LC_ALL=C']
        if inputs:
            command += ['-v', str(inputs.resolve()) + ':/input:ro']
        return command + [config['worker_image']]

    def run(self, command, log, timeout, owner):
        start = time.time()
        process = None
        pump = None
        failures = []
        counters = dict(uncompressed_bytes=0)

        def copy_output():
            try:
                with gzip.open(log, 'xb', compresslevel=1) as stream:
                    while True:
                        data = process.stdout.read(1024 * 1024)
                        if not data:
                            break
                        stream.write(data)
                        counters['uncompressed_bytes'] += len(data)
            except Exception as error:
                failures.append(error)
                process.kill()

        try:
            if log.suffix == '.gz':
                process = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
                pump = threading.Thread(target=copy_output)
                pump.start()
                process.wait(timeout=timeout)
                pump.join(timeout=30)
                if failures or pump.is_alive():
                    raise RuntimeError('Complete simulation log could not be captured')
                return dict(exit_code=process.returncode, timed_out=False, wall_seconds=time.time() - start, **counters)
            else:
                with log.open('wb') as stream:
                    process = subprocess.run(command, stdout=stream, stderr=subprocess.STDOUT, timeout=timeout)
                return dict(exit_code=process.returncode, timed_out=False, wall_seconds=time.time() - start)
        except subprocess.TimeoutExpired:
            return dict(exit_code=None, timed_out=True, wall_seconds=time.time() - start)
        finally:
            subprocess.run(['docker', 'rm', '-f', owner], capture_output=True, timeout=60)
            if isinstance(process, subprocess.Popen):
                if process.poll() is None:
                    process.kill()
                process.wait(timeout=30)
                if pump:
                    pump.join(timeout=30)
                process.stdout.close()

    def execute(self, files, sources, output, task, seed=1, variant='golden', scopes=(), top=None, runtime_data=None, flags=(), uvm=True, debug=False, classify_uvm=True, simulation_plusargs=()):
        output.mkdir(parents=True, exist_ok=False)
        stage = output / 'input'
        build = output / 'build'
        stage.mkdir()
        build.mkdir()
        build.chmod(0o777)
        instrumentation = {}
        for name, data in files.items():
            destination = stage / relative(name)
            destination.parent.mkdir(parents=True, exist_ok=True)
            if scopes and name.startswith('rtl/') and destination.suffix in ('.sv', '.v', '.svh', '.vh'):
                revised = coverage_source(data)
                if revised != data:
                    instrumentation[name] = dict(original_sha256=hashlib.sha256(data).hexdigest(), instrumented_sha256=hashlib.sha256(revised).hexdigest(), policy='remove-coverage-exclusion-comments-only')
                data = revised
            destination.write_bytes(data)
            destination.chmod(0o444)
        for name, data in (runtime_data or {}).items():
            destination = build / relative(name)
            if destination.name in ('simv', 'coverage.hier', 'csrc'):
                raise ValueError('Runtime data conflicts with worker output')
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_bytes(data)
            destination.chmod(0o444)
        for name in sources:
            relative(name)
            if name not in files:
                raise ValueError('Compilation source absent')
        (stage / 'sources.f').write_text('\n'.join('/input/' + name for name in sources) + '\n')
        includes = list(dict.fromkeys(['/input'] + ['/input/rtl/' + name for name in task.get('include_dirs', [])] +
                                      sorted({'/input/' + parent.as_posix() for name in files if Path(name).suffix in ('.sv', '.v', '.svh', '.vh') for parent in Path(name).parents if parent != Path('.')})))
        compile_flags = ['-ntb_opts', 'uvm-1.2'] if uvm else []
        compile_flags += ['+incdir+' + name for name in includes]
        compile_flags += list(flags)
        compile_flags += compiler_flags(task)
        if debug:
            compile_flags += ['-debug_access+pp']
        if scopes:
            pattern = r'[A-Za-z_]\w*(?:\[\d+\])?(?:\.[A-Za-z_]\w*(?:\[\d+\])?)*'
            if any(not re.fullmatch(pattern, scope) for scope in scopes):
                raise ValueError('Invalid coverage instance')
            (build / 'coverage.hier').write_text(''.join('+tree ' + scope + ' 0\n' for scope in scopes))
            compile_flags += ['-cm', 'line+cond+tgl+branch', '-cm_line', 'contassign', '-cm_hier', '/run/coverage.hier', '-cm_dir', '/run/simv.vdb']
        owner = 'dvbench-native-' + uuid.uuid4().hex
        base = self.base(build, owner, stage)
        compile_seconds = task.get('compile_timeout_seconds', 900)
        compile_command = base + ['/usr/bin/timeout', '--signal=TERM', '--kill-after=5s', str(compile_seconds) + 's',
                                  '/usr/bin/time', '-v', '-o', '/run/compile-resource.log', '/opt/vcs/bin/vcs',
                                  '-full64', '-sverilog', '-timescale=1ns/1ps', '-Mdir=/run/csrc', '-o', '/run/simv',
                                  '-l', '/run/compile.log', '-top', top or task['submission_top'], '-f', '/input/sources.f', *compile_flags]
        record = dict(task_id=task['task_id'], seed=seed, variant=variant, scopes=list(scopes),
                      coverage_comment_transformations=instrumentation,
                      sources_sha256={name: hashlib.sha256(data).hexdigest() for name, data in files.items()},
                      runtime_data_sha256={name: hashlib.sha256(data).hexdigest() for name, data in (runtime_data or {}).items()},
                      compile_argv=compile_command, started_unix=time.time(), container=owner,
                      status=dict(status='RUNNING', phase='compile'))
        save(output / 'invocation.json', record)
        compile_result = self.run(compile_command, output / 'compile-console.log', compile_seconds + 120, owner)
        record['compile'] = compile_result
        if compile_result['timed_out'] or compile_result['exit_code'] == 124:
            status = dict(status='TIMEOUT', phase='compile')
        elif compile_result['exit_code']:
            text = (output / 'compile-console.log').read_text(errors='replace')
            infra = compile_result['exit_code'] in (125, 126, 127) or bool(re.search(r'(?i)license checkout failed|unable to (?:check\s*out|obtain).*license|no (?:valid )?license|cannot connect to license|licensed number of users|license server.*(?:not responding|unavailable)|flexnet licensing error|cannot open shared object|command not found', text))
            status = dict(status='INFRA_FAILURE' if infra else 'COMPILE_FAILURE', phase='compile')
        else:
            seconds = task.get('mutant_simulation_timeout_seconds', 1800) if variant != 'golden' else task.get('simulation_timeout_seconds', 600)
            simulation = base + ['/usr/bin/timeout', '--signal=TERM', '--kill-after=5s', str(seconds) + 's',
                                 '/usr/bin/time', '-v', '-o', '/run/simulation-resource.log', '/run/simv', '-no_save', '-l', '/dev/null', '+ntb_random_seed=' + str(seed)]
            if uvm:
                simulation += ['+UVM_TESTNAME=' + task.get('uvm_test', 'dvbench_test')]
            simulation += list(simulation_plusargs)
            if scopes:
                simulation += ['-cm', 'line+cond+tgl+branch', '-cm_dir', '/run/simv.vdb', '-cm_name', 'seed' + str(seed)]
            record['simulation_argv'] = simulation
            record['status'] = dict(status='RUNNING', phase='simulation')
            save(output / 'invocation.json', record)
            record['simulation'] = self.run(simulation, output / 'simulation-console.log.gz', seconds + 120, owner)
            if record['simulation']['timed_out'] or record['simulation']['exit_code'] == 124:
                status = dict(status='TIMEOUT', phase='simulation')
            elif record['simulation']['exit_code'] in (125, 126, 127, 137, 153, -25):
                status = dict(status='INFRA_FAILURE', phase='simulation_resource')
            elif uvm and classify_uvm:
                status = classify_file(output / 'simulation-console.log.gz', record['simulation']['exit_code'])
            else:
                status = dict(status='EXECUTED' if record['simulation']['exit_code'] == 0 else 'SIMULATION_FAILURE', phase='simulation')
        record.update(status=status, finished_unix=time.time())
        save(output / 'invocation.json', record)
        return status

    def coverage(self, cells, scopes, task, output):
        from coverage_report import parse
        output.mkdir(parents=True, exist_ok=False)
        output.chmod(0o777)
        databases = []
        for seed, cell in zip((1, 7, 42), cells):
            database = cell / 'build/simv.vdb'
            if not database.is_dir():
                return dict(status='NOT_MEASURED', reason='Three complete seed databases are required', metrics={})
            target = output / ('seed' + str(seed) + '.vdb')
            shutil.copytree(database, target)
            for path in [target, *target.rglob('*')]:
                path.chmod(0o777 if path.is_dir() else 0o666)
            databases.append(target.name)
        owner = 'dvbench-native-' + uuid.uuid4().hex
        command = self.base(output, owner) + ['/opt/vcs/bin/urg', '-full64', '-dir', *databases,
                                             '-format', 'both', '-show', 'ratios', '-show', 'fullhier', '-report', 'urg', '-dbname', 'merged']
        invocation = self.run(command, output / 'urg.log', 900, owner)
        save(output / 'urg-invocation.json', dict(argv=command, **invocation))
        if invocation['exit_code'] != 0:
            return dict(status='INFRA_FAILURE', reason='URG failed', metrics={})
        results = [parse(output / 'urg', scope, task['dut_top'], database=output / 'seed1.vdb') for scope in scopes]
        empty_policy = None
        if task['task_id'] == 'dv-018':
            from native import required_parameters
            parameters = required_parameters(task)
            if len(parameters) == 1 and parameters[0].get('ISIZE') == parameters[0].get('OSIZE') == 8:
                source = cells[0] / 'input/rtl/width_convert.sv'
                if sha(source) == '76a015e6ca33bc459754d136af907c5b1a2c8b43971ba522677efe515ca5fa6e':
                    empty_policy = 'Equal-width generate branch contains only native wire assignments'
        elif task['task_id'] == 'dv-045':
            source = cells[0] / 'input/rtl/s38584.v'
            if sha(source) == '2790c7f198088b3e0c85e1b9ecac465dc116f64a7515a68d3c710dc79b78d4af':
                empty_policy = 'Fixed gate-level design has no VCS native condition or branch statistic objects'
        metrics = {}
        for native, key in [('line', 'LINE'), ('condition', 'COND'), ('branch', 'BRANCH'), ('toggle', 'TOGGLE')]:
            values = [result['metrics'][native] for result in results]
            measured = bool(values) and all(value['status'] == 'MEASURED' and isinstance(value.get('total'), int) and value['total'] > 0 for value in values)
            total = sum(value['total'] for value in values) if measured else None
            covered = sum(value['covered'] for value in values) if measured else None
            metrics[key] = dict(status='MEASURED' if measured else 'NOT_MEASURED', covered=covered, total=total, value=100 * covered / total if measured else None)
            if empty_policy and key in ('COND', 'BRANCH') and values and all(value['status'] == 'NO_SHAPE' for value in values):
                metrics[key] = dict(status='NO_OBJECTS', covered=0, total=0, value=None, reason=empty_policy)
        if any(metrics[key]['status'] != 'MEASURED' for key in ('LINE', 'TOGGLE')):
            for key in ('COND', 'BRANCH'):
                if metrics[key]['status'] == 'NO_OBJECTS':
                    metrics[key] = dict(status='NOT_MEASURED', covered=None, total=None, value=None)
        status = 'NOT_MEASURED' if any(value['status'] == 'NOT_MEASURED' for value in metrics.values()) else 'MEASURED_WITH_EMPTY_METRICS' if any(value['status'] == 'NO_OBJECTS' for value in metrics.values()) else 'MEASURED'
        return dict(status=status, metrics=metrics, scopes=list(scopes), reports=results)
