# DVBench-v1.0 migration and evaluation repairs

## Multi-profile mutation detection correction

[Issue #1](https://github.com/JiaruQian/DVBench/issues/1) identified that the
released backend intersected detections across every profile and seed for
public dv-015 (historical dv-017, SRAM arbiter) and public dv-016 (historical
dv-018, FIFO width converter). Some mutations affect hardware that is absent
under another profile. Requiring those inactive paths to detect the mutation
incorrectly limits the achievable Kill rates to 60% and 0%, respectively, for
a compliant testbench without false positives.

These tasks now use `any-profile-all-seeds-v1`: at least one same profile must
normally detect a logical mutant at all three seeds. All Golden profiles/seeds
must pass, and all mutant executions must complete normally. The fixed
denominator remains ten logical mutants. All required profiles still execute;
other tasks retain their existing all-profile rule. Incomplete or duplicate
profile/seed matrices are rejected for scoring. See [backend semantics](BUILTIN_BACKEND.md#multi-profile-mutation-detection).

Historical evaluation used cross-profile union. The width-converter collector
grouped all-seed profile detections by logical mutant ID. The SRAM evaluator
used a union within each seed and then required all seeds. The corrected rule
requires one same profile across all seeds; these quantifier orders are not
equivalent in general, but give identical scores for all inspected records.

Recomputation of the 25 saved complete matrices (12 SRAM, 13 width converter;
99 cells each) agrees with the paper, including all twenty entries reporting
100% Kill. The remaining SRAM entry was rejected for missing candidate input
and has no simulation matrix. This correction does not change these reported
scores. Historical receipt recomputation is distinct from a new simulator run.

Regression controls cover inactive paths, same-profile seed consistency,
Golden failure, abnormal completion, missing/duplicate cells, task renumbering,
and preservation of other tasks' aggregation. Preserve previous results and
use the corrected backend with a fresh output directory when reevaluating a
frozen submission. No candidate edits are needed for this aggregation repair.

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
