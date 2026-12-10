# DVBench-v1.0 migration and C-scoring repair

## Task identities

The 95 public tasks now follow the updated difficulty order: L1 has 6 tasks,
L2 has 7, L3 has 30, L4 has 31 and L5 has 21. The 61 L3/L4 tasks have new public
IDs; 18 of them changed level. Both `questions/` and `maintainer/tasks/` use the
new public IDs. [task-id-map.json](../task-id-map.json) records every mapping.

The `runtime_id` retains the historical identity inside task metadata, requirement
IDs, replay manifests and task-specific evaluator rules. This is intentional:
renaming those frozen identities would invalidate their bindings or select the
wrong compiler/profile rules. New run records and exported results include
`catalog_version: "v1.0"`, the public `task_id`, and `runtime_id`. Historical
unversioned run records are resolved through the old namespace.

Update clients, service and any custom execution adapter together. RPC requests
and adapter responses must declare `catalog_version: "v1.0"`; the service rejects
missing or mismatched versions rather than relabeling an old adapter's response.
An adapter must resolve public IDs against the v1.0 catalog before declaring that
version. Do not replace IDs inside an existing frozen answer.

## C test-plan claim impacts

In commit `8e82bdcc646286f19487e5c5e78f533c7b2be882`, seven rubrics supplied a flat
component list where the scorer required an issue-to-component object. Claims
with an issue could therefore raise `AttributeError: 'list' object has no
attribute 'get'` rather than produce a C result.

| Historical ID in that commit | v1.0 public ID | Design |
|---|---|---|
| dv-014 | dv-044 | ap3216c-sensor |
| dv-016 | dv-045 | gbe-rx-filter |
| dv-023 | dv-019 | fifo |
| dv-030 | dv-024 | digital-password-lock |
| dv-034 | dv-026 | alarm-clock |
| dv-035 | dv-027 | rocev2-ip-fifo |
| dv-036 | dv-052 | mdio-controller |

These policies now map illegal setup to `setup`, wrong sampling to `sampling`,
vacuous/self-oracle checking to `checker`, and contradictory/hallucinated
expectations to `expected`. The generic `incorrect` code permits a reviewer to
identify the actually affected setup/expected/sampling/checker dimension; it does
not zero every dimension. Missing or partial scope alone introduces no claim cap.
Stimulus coverage remains calculated from checked stimulus criteria.

The full audit also found obligation IDs in place of issue codes in the FFT
policy (historical dv-055, public dv-060). Its policy now uses the rubric's issue
codes and component caps, retaining its existing self-reference/checker rules.

The scorer validates policy shape, keys and components before requesting a
review and when scoring a receipt. The release asset check validates all main
and profile rubrics. Updated rubric hashes are recorded in the corresponding
replay manifests with explicit binding-migration records. Replay histories and
frozen candidate answers are unchanged by this repair.

## Retesting an existing frozen answer

Keep the original frozen files and the old result for comparison. Run C again
with the updated public ID and a fresh output directory; do not reuse old judge
requests/receipts because their rubric hashes differ. For example, old dv-016
is now dv-045:

```bash
python -B maintainer/backend/main.py --config "$DVBENCH_BACKEND_CONFIG" \
  evaluate-control --task dv-045 --node C \
  --submission /absolute/path/to/original-frozen-answer \
  --output /absolute/path/to/new-c-retest-output
```

This uses the configured judge service and requires its normal operator
credentials. It does not ask the answering agent to revise its submission.

Offline release checks (install `maintainer/backend/requirements.txt` first):

```bash
python -B -m unittest discover -s maintainer/backend -p 'test_*[a-z].py'
python -B maintainer/backend/check_assets.py --require-all
python -B dvbench.py doctor --local-only
```

C regressions use controlled synthetic review receipts for the eight affected
tasks, testing successful scoring and targeted error caps. These are scorer
regressions, not new LLM grades for historical answers or full simulator runs.
