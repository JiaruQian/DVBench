import os
import re
import signal
import subprocess
import time

host = os.environ['LICENSE_SERVER_HOST']
if not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9.-]*', host):
    raise ValueError('Expected a license server DNS name or IPv4 address')
ports = [int(value) for value in os.environ['LICENSE_SERVER_PORTS'].split(',')]
if not ports or len(set(ports)) != len(ports) or any(not 1024 <= port <= 65535 for port in ports):
    raise ValueError('Specify distinct license manager and fixed vendor daemon ports')
processes = []


def stop(signum, frame):
    raise SystemExit(0)


signal.signal(signal.SIGTERM, stop)
signal.signal(signal.SIGINT, stop)
try:
    for port in ports:
        processes.append(subprocess.Popen(['socat', 'TCP-LISTEN:' + str(port) + ',fork,reuseaddr', 'TCP:' + host + ':' + str(port)]))
    while all(process.poll() is None for process in processes):
        time.sleep(1)
    raise RuntimeError('License relay listener stopped')
finally:
    for process in processes:
        process.terminate()
    for process in processes:
        try:
            process.wait(timeout=5)
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()
