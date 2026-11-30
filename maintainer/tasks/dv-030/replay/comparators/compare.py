import gzip,json,re,sys
from pathlib import Path
request = json.loads(Path(sys.argv[1]).read_text())
golden = json.loads((Path(request['trusted']) / 'golden.json').read_text())
events = {}
drives = []
complete = False
finished = False
with gzip.open(Path(request['execution']) / 'simulation-console.log.gz', 'rt') as stream:
    for line in stream:
        match = re.match(r'^D_OBS (\d+) ([01xz]+)$', line)
        if match:
            events[int(match[1])] = match[2]
        match = re.match(r'^D_DRIVE (\d+) ([01]+) (\d+)$', line)
        if match:
            drives.append(list(match.groups()))
        complete |= line.strip() == 'D_NATIVE_COMPLETE'
        finished |= '$finish' in line
if not complete or not finished or drives != golden['drives']:
    raise ValueError('Incomplete replay or stimulus mismatch')
actual = {int(stamp): bits for stamp,bits in golden['events'].items()}
last = {}
checked = 0
different = 0
for stamp in sorted(set(actual) | set(events)):
    if stamp in actual:
        last['golden'] = actual[stamp]
    if stamp in events:
        last['model'] = events[stamp]
    if len(last) == 2:
        checked += 1
        different += last['golden'] != last['model'] or any(bit in last['model'] for bit in 'xz')
print(json.dumps(dict(status='EVALUATED', different_points=different, total_points=checked)))
