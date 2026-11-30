import resource
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
resource.setrlimit(resource.RLIMIT_AS, (8 * 1024 ** 3, 8 * 1024 ** 3))
resource.setrlimit(resource.RLIMIT_CPU, (120, 120))
resource.setrlimit(resource.RLIMIT_NOFILE, (1024, 1024))

from common import save
from engine import views

task, submission, output = (Path(value) for value in sys.argv[1:])
try:
    selected = [[name, str(child), str(frozen), config, native, flags] for name, child, frozen, config, native, flags in views(task, submission, output)]
    result = dict(status='PASS', views=selected)
except (ValueError, OSError) as error:
    result = dict(status='CANDIDATE_INPUT_FAILURE', reason=str(error))
save(output / 'preflight.json', result)
