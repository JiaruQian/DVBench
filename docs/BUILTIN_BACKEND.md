# Built-in backend deployment

This entry runs golden feedback and native E/coverage without the historical
repair server's directory tree. It also includes the B/C semantic judge entry.
The independent D replay entry consumes task-bound, portable replay bundles;
all 95 task bundles are installed. `doctor` lists installed bundles under
`independent_replay_tasks`. Deployment validation checks that the documented entry
points execute and produce interpretable results, especially coverage measurements
for previously difficult tasks. It does not require every candidate to pass or
repeat every ordinary task's full mutant matrix. The remaining long-running task
check for dv-030 coverage is still pending; an HTTP endpoint or successful `doctor` alone does not
prove simulator execution.

The 2026-11-30 release has measured coverage for 94 of 95 tasks, with the actual
compiler options and DUT scopes checked. All 95 replay bundles pass asset checks;
the dv-030 and dv-070 D positive controls have also completed on all three seeds
with zero differences. Both the loopback and standalone CLI feedback endpoint
smoke tests passed. The remaining dv-030 maintenance coverage run continues on
the validation server and does not block publishing these repairs. This evidence
does not guarantee that every submitted candidate passes or completes within its
budget. New operators must still configure their licensed tools, model access,
network isolation and backend, then run the installation smoke test below.

## Install the operator runtime

Run in the complete checkout on your Linux evaluation server:

```bash
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r maintainer/backend/requirements.txt
docker build -t dvbench-worker:local -f containers/worker.Dockerfile .
docker build -t dvbench-license-relay:local -f containers/license-relay.Dockerfile .
```

Python 3.10 uses pyslang 11; Python 3.11 and newer use pyslang 12.1. Record the
actual version in your qualification. The simulator installation and license
are supplied by your organization; they are not included in either image.
If Docker Hub is inaccessible, pre-load the Debian 12/Python base image from your
approved registry and pass `--build-arg BASE_IMAGE=your-loaded-image` to the worker
build. Record that image's digest; a failed image pull is a deployment failure.
The relay Dockerfile also accepts `BASE_IMAGE`; its base must include Python 3.

## Separate the license network

Obtain the license manager port and a **fixed** Synopsys vendor daemon port from
your license administrator. Substitute the actual host and ports below. The host
firewall must restrict relay egress to that server and those ports.

```bash
export LICENSE_SERVER_HOST='your-license-server.internal'
export LICENSE_SERVER_PORTS='27020,46128'
docker network create --internal dvbench-hdl
docker network create dvbench-license-egress
docker create --name dvbench-license-relay \
  --network dvbench-license-egress --read-only --cap-drop ALL \
  --security-opt no-new-privileges --pids-limit 64 --memory 128m \
  --sysctl net.ipv4.ip_forward=0 \
  --env LICENSE_SERVER_HOST --env LICENSE_SERVER_PORTS \
  dvbench-license-relay:local
docker network connect --alias license-relay dvbench-hdl dvbench-license-relay
docker start dvbench-license-relay
```

The relay forwards only the specified TCP ports. It is not an HTTP proxy. If the
license response names its own hostname, add that hostname as an alias when
connecting the relay to `dvbench-hdl`. License-server policy must permit this
deployment. Keep answering agents off `dvbench-hdl` and simulator workers off the
agent/model network.

After a license-server restart, verify both ports again. An available manager
port does not prove that the vendor daemon is reachable; an unfixed vendor port
can change at restart. Update the relay only to the administrator-confirmed ports
and repeat the real simulator smoke test below. `doctor` checks the worker image,
internal-network membership and each relay's actual `net.ipv4.ip_forward=0`
setting. It refuses a relay with forwarding enabled or an unreadable setting.
It does not check a successful VCS license checkout.

## Configure and start feedback

```bash
mkdir -m 700 -p "$HOME/dvbench-state" "$HOME/dvbench-config"
cp examples/backend.json "$HOME/dvbench-config/backend.json"
export DVBENCH_BACKEND_CONFIG="$HOME/dvbench-config/backend.json"
```

Edit `state_root` to the absolute private state directory and `vcs_home` to the
licensed installation containing `bin/vcs` and `bin/urg`. The other example
values match the Docker commands above; adjust `license_file` to the actual
manager port. Use a pinned worker image digest after qualification.

```bash
python -B maintainer/backend/main.py --config "$DVBENCH_BACKEND_CONFIG" doctor
python -B maintainer/backend/main.py --config "$DVBENCH_BACKEND_CONFIG" \
  serve-feedback --bind 127.0.0.1 --port 8080
```

The foreground server is ready only while this command is running. Expose it to
the selected agent network through your authenticated TLS reverse proxy. Restrict
the proxy to `/simulate` and `/artifact`; do not expose the operator account or
management RPC. Set `DVBENCH_FEEDBACK_URL` to the agent-reachable proxy URL.

Leave this server terminal running. In a second terminal, change to the same
checkout, activate `.venv/bin/activate` and restore `DVBENCH_BACKEND_CONFIG`
along with the README's run, skill, model and feedback variables before launching
an agent. The active virtual environment is also required for all evaluation
commands; a fresh shell does not inherit it.

When `DVBENCH_BACKEND_CONFIG` is set in the same activated Python environment,
`tools/run-claude.sh` registers a unique run, creates its private feedback token,
passes only that token to the agent, stops the agent at completion and closes
feedback before copying the frozen submission. Do not set a shared feedback
token. For a manually managed answering agent, use:

```bash
python -B maintainer/backend/main.py --config "$DVBENCH_BACKEND_CONFIG" \
  register --run experiment-001 --task dv-031 \
  --token-file "$HOME/dvbench-config/experiment-001.token"
```

Provide the token only to this run. After stopping the answering agent:

```bash
python -B maintainer/backend/main.py --config "$DVBENCH_BACKEND_CONFIG" \
  freeze --run experiment-001 --submission "$DVBENCH_RUN_ROOT/experiment-001/frozen"
python -B maintainer/backend/main.py --config "$DVBENCH_BACKEND_CONFIG" \
  evaluate --run experiment-001 --node E+coverage
```

Skip the manual freeze command if the integrated launcher already froze the run.
Results are under `state_root/runs/experiment-001/evaluation/E+coverage/result.json`.
Each evaluation requires a new output directory; old results are never silently
reused. `INFRA_ATTENTION`, `NOT_MEASURED` and a null denominator require investigation.
Candidate verification errors remain candidate errors and do not prevent the
fixed mutant matrix from executing.

For a task with an installed independent replay bundle:

```bash
python -B maintainer/backend/main.py --config "$DVBENCH_BACKEND_CONFIG" \
  evaluate --run experiment-001 --node D
```

The worker receives only the frozen model, public types and input histories.
Reference predictions stay outside its mounts and are compared by the operator
after execution. The same model is executed afresh even when its hash equals the
maintenance reference. Bundles bind task files, inputs and comparators by SHA-256.
`NOT_AVAILABLE` means this release lacks that task's bundle; it is not a zero score.

B/C use the same frozen submission and the operator's judge environment:

```bash
read -rsp 'Judge API key: ' DVBENCH_JUDGE_API_KEY; echo
export DVBENCH_JUDGE_API_KEY
export DVBENCH_JUDGE_BASE_URL='https://your-judge-service.example.org/v1'
export DVBENCH_JUDGE_MODEL='gpt-6.1-sol'
python -B maintainer/backend/main.py --config "$DVBENCH_BACKEND_CONFIG" \
  evaluate --run experiment-001 --node B
python -B maintainer/backend/main.py --config "$DVBENCH_BACKEND_CONFIG" \
  evaluate --run experiment-001 --node C
```

The example uses the Responses API with medium reasoning. For an appropriate
Chat Completions gateway, set `judge.api` to `chat-completions`. Actual requests,
usage and protocol repairs remain private. A provider error produces no score.

## Coverage and isolation qualification

Golden feedback and E share source ordering, includes, fixed compiler definitions,
profile binding and coverage instrumentation. Every golden seed uses
`-cm line+cond+tgl+branch -cm_line contassign`; dv-031 additionally uses
`-cm_libs yv+celldefine`. dv-044 elaborates all ten parameter combinations and uses
matching `-pvalue+` settings for a top parameterized submission. Profile coverage
sums measured covered/total counts, rather than averaging percentages or dropping
an unmeasured profile. URG merges the three golden seed databases in an isolated
working directory using relative database/report paths.

Never infer 100% from a missing or zero denominator. Some gate-level designs may
have no native condition or branch objects. The hash-bound dv-045 policy records
COND/BRANCH as `NO_OBJECTS`, count 0/0 and value null. The direct-wire 8-to-8 profile
of dv-018 uses the same explicit empty-object treatment and retains the measured
counts from its other profiles. Such a result does not satisfy an unmodified
four-metric 90% success rule; no percentage is invented.

The coverage worker removes only whole VCS/Synopsys coverage-exclusion comments
from staged RTL and records both hashes. It does not change logic. This restores
the native coverage objects for dv-007. These settings live in the shared compiler
and worker paths used by new runs; users do not need historical repair directories.

The current deployment has an actual HTTP feedback/freeze/three-seed coverage
qualification for dv-031 and ongoing regression of the repaired multi-profile
tasks. See [data isolation](DATA_ISOLATION.md) for the required filesystem, network,
credential and artifact boundaries. Run the same endpoint controls in your own
deployment before exposing it to answering agents.

Run the included boundary and regression controls without a simulator:

```bash
python -B maintainer/backend/test_backend.py
python -B maintainer/backend/test_runtime_data.py
python -B maintainer/backend/check_assets.py --require-all
```

These controls cover HTTP credentials and artifacts, freeze, file traversal,
coverage counts, a disappearing-worker network race, replay chunk integrity and
frozen-result identity. They complement actual simulator and endpoint tests.
The asset check verifies installed replay bundles and their task bindings after
copying or extracting a release. Missing bundles are listed as `NOT_AVAILABLE`.
Use `--require-all` when checking a proposed complete 95-task release; missing
bundles then produce a nonzero exit status. Hash validation is not behavioral
qualification.

Run the supplied real simulator smoke test in a fresh private output directory:

```bash
python -B tools/qualify-backend.py --config "$DVBENCH_BACKEND_CONFIG" \
  --output "$HOME/dvbench-state/qualification-first-install"
```

This creates its own loopback HTTP server and uses dv-031 to check rejected
OS/file/DPI and hidden-design probes, legal golden feedback, complete diagnostic
and public-wave downloads, freeze and three-seed coverage. It writes
`qualification.json` and retains private execution evidence. It requires working
VCS/URG licenses, makes no model requests and does not qualify all 95 tasks.

To test an already running feedback server and its proxy, use the same backend
configuration as that server and add `--feedback-url "$DVBENCH_FEEDBACK_URL"` with
a different output directory. This registers a dedicated maintenance run in that
server's state directory. Run it from an operator account with access to that
directory. An operator-side HTTP success still does not prove the agent network's
egress allowlist; verify that network separately as described in
[data isolation](DATA_ISOLATION.md). Keep the output directory and its token private.

The dv-030 maintenance reference is intentionally a long native-clock witness.
Its original qualified coverage run took approximately 12103 seconds per seed,
under a 14400-second maintenance limit. Published candidate runs still use their
600-second limit. To repeat the long maintenance control explicitly:

```bash
python -B maintainer/backend/main.py --config "$DVBENCH_BACKEND_CONFIG" \
  evaluate-control --task dv-030 \
  --submission maintainer/tasks/dv-030/solution/reference \
  --output "$HOME/dvbench-state/qualification-dv030-new" --node coverage \
  --control-simulation-seconds 14400 --control-jobs 3
```

This runs the three seeds in separate workers. Its result is marked
`qualification_only` and cannot be exported as a candidate evaluation. A timed-out
candidate remains a timeout; the control does not change its answer or score.

Independent D uses each bundle's qualified input history and simulation budget.
Most histories use 600 seconds. The dv-027 historical histories use 600 seconds
and its native wrap histories use 14400 seconds; dv-030 uses 21600 seconds and
dv-070 uses 7200 seconds per
history. These limits are bound in the replay manifest and recorded in each
execution receipt. They apply equally to submitted models and reference controls
for that history. They do not alter the 600-second feedback or E golden limit.

Normal `evaluate` runs execute D histories one at a time. Maintenance
`evaluate-control --control-jobs 3` explicitly enables parallel execution for D,
E and coverage; it does not increase any history's simulation budget. Allow enough
host memory for the trusted evaluator as well as the containers. For example,
dv-058 expands roughly 4.21 GB of runtime inputs per seed, and parallel decoding
and staging can use more than 24 GB of host memory with three jobs. The worker's
8 GiB container limit does not limit the operator's Python process. Keep the
default single-job setting on smaller hosts and retain space for full logs,
replay inputs and coverage databases.
