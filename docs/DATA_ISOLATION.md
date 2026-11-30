# Data isolation

The complete checkout is an operator asset. It contains RTL, mutants, reference
models, rubrics and evaluation inputs. A public repository is not a secret store:
the benchmark's isolation boundary is the answering agent's filesystem and
network, not the name of a directory. Do not give the answering agent repository
credentials or network access through which it can retrieve hidden task assets.

| Boundary | Allowed data | Excluded data |
|---|---|---|
| Answering agent | Its selected public question, chosen skill, writable submission, answering API credential, run-specific feedback credential | Full checkout, other submissions, Docker socket, operator home, judge credential |
| Golden feedback worker | One validated snapshot, this task's golden RTL, declared software inputs, licensed tools | Mutants, reference predictions, rubrics, other runs, judge/API credentials |
| Independent model replay worker | Candidate model, public types, input-only replay history | Golden RTL, oracle outputs, reference model |
| Final evaluation worker | One frozen submission and the selected golden or mutant design | Other candidates and unrelated task assets |
| Maintainer comparison/judge | Required reference outputs or rubric and frozen submitted documents | Answering-model credentials |

`tools/run-claude.sh` mounts the selected public question and submission separately.
It rejects a root operator account and runs the agent as the operator's non-root
UID/GID. The agent never receives the operator's Docker socket or host group access.
Keep the selected skill free of hidden assets; the launcher mounts only that
skill's directory read-only. Other skills remain outside the container. Do not mount the repository, its parent, the operator home or
the Docker socket. The agent network must allow only the chosen answering API and
feedback endpoint. A Docker network name alone does not enforce an egress allowlist;
configure the host firewall or an authenticated outbound proxy accordingly.

The backend feedback token resolves to one server-side run and task. The client
does not select a hidden task path, seed, mutant, compiler option or output path.
Each accepted call consumes one of 50 calls, even when the submission is invalid.
Concurrent calls for one run are rejected. Paths, file counts and decoded bytes
are bounded before the service materializes a snapshot. Symlinks, hard links and
special files are rejected when freezing local submissions.

Candidate preflight for feedback and E/coverage runs in a bounded subprocess:
8 GiB address space, 120 CPU seconds, 150 wall seconds and 1024 file descriptors.
The source policy rejects OS/file/DPI calls, hidden module or package replacement,
hidden-header shadows and accesses below the DUT's public ports. These checks
complement the worker's filesystem and network isolation.

The feedback HTTP interface has only `/simulate` and `/artifact`. Artifact names
come from a fixed allowlist: filtered compilation diagnostics, filtered simulation
diagnostics and a generated public-port VCD. It does not serve arbitrary paths,
raw VDB/URG reports, RTL, mutants, final scores or judge evidence. Management uses
the operator CLI or a separately authenticated management transport; never expose
that transport with the agent's feedback credential.

Stop the answering agent before freezing. Closing feedback prevents new requests
and waits for the run's active feedback operation to finish; freezing then copies
ordinary files and records their hashes. B/C/D/E must consume those same frozen
bytes. A new experiment requires a new run directory and credential. Retain private
evidence and publish only the intended result fields.
The built-in `export` command checks every result against the frozen file hashes
and exports selected metrics. Missing or unavailable stages remain `PARTIAL`;
private judge evidence, replay histories and simulation directories are omitted.

HDL workers have a read-only root filesystem and licensed-tool mount, a per-attempt
input mount, a separate build directory, no Docker socket, no added capabilities
and a non-root user. Their dedicated internal Docker network must contain only
the approved license relay and benchmark workers. The relay must forward only the
required license ports; it must not provide a general HTTP proxy or IP forwarding.
Agent/API networking and HDL/license networking are separate boundaries.

Fixed runtime inputs are also a mount boundary. dv-057 declares only the 16
weight, bias and lookup-table files read by its RTL; historical sample predictions
and oracle files remain outside native workers. The runtime-data allowlist is
shared by golden feedback and final E/coverage evaluation. Verify it with
`python -B maintainer/backend/test_runtime_data.py` after changing task assets.

Isolation must be qualified through the deployed endpoints: wrong-run credentials,
artifact traversal, malformed snapshots, concurrent requests, requests after freeze,
HDL file/OS/DPI access, hidden hierarchy probes and attempts to fetch raw coverage
must fail. A successful local file check is not evidence of network isolation.
