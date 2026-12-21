# dv-050 JTAG pause repair

Public task: `dv-050-jtag-apb-debug`; immutable runtime identity: `dv-032`.
Task revision: `jtag-pause-v2`; independent replay revision: `d032-pause-v2`.
This repair addresses [issue #2](https://github.com/JiaruQian/DVBench/issues/2).

## Correct behavior and cause

The existing public specification permits a selected scan to pause with
`shift_dr_i=0`, without Capture or Update. This includes a pause immediately
after the eight-bit header and pauses around payload byte boundaries. Pausing
must preserve the shift position and FIFO order.

The previous implementation could advance the read state machine during a
pause, while its shift counter, output load and FIFO read request remained
disabled. After the header, this could skip the first consumption event and
reload the same FIFO head: `B3 4C` became `B3 B3`, leaving one byte queued.
The write header transition had the analogous missing shift qualification.
The reference model contained the same defect.

The repair qualifies these boundary transitions with an active shift and
holds the read acknowledgement state during pauses. Update still terminates
the scan, and reset still clears it. Existing TX consumption and RX commit
timing are preserved; the public protocol is unchanged.

The golden RTL, independent reference model, reference UVM stimulus, and the
common baseline of all ten mutants are updated together. Mutant identities
and intended fault differences are preserved. `mutant-names.json` records
both the previous and repaired tree hashes.

## Maintenance qualification

The standalone `tests/pause_regression.sv` checks expected bytes and FIFO
counts directly through public pins. It covers TX, RX and simultaneous
transfers; pauses of 1, 3 and 11 TCK cycles at every position in a two-byte
scan; Update/reset during a pause; repeated pauses; and full eight-byte
FIFOs. Each run contains 538 cases. The reference UVM sequence also includes
directed pauses around byte boundaries.

Qualification used Synopsys VCS U-2023.03-SP2_Full64. The
[machine-readable summary](DV050_PAUSE_QUALIFICATION.json) records:

| Check | Result |
|---|---|
| Independent RTL/model pause suites, two clock phases | 4 runs × 538 cases passed |
| Reference UVM against golden, seeds 1/7/42 | 3 passes, no UVM errors |
| Reference UVM against 10 mutants, seeds 1/7/42 | All 30 detected, normal completion |
| Corrected model, all six D histories | 0 / 127,274 differing points |
| Previous model, new pause histories | 512 differing points in each history |

The previous model still matches all three original histories. The new
histories specifically expose the missing pause behavior.

Run the independent RTL/model checks with a configured licensed worker:

```sh
python -B tools/qualify-jtag-pause.py --config /path/to/backend.json --output /new/qualification-directory
```

The original three D histories contain no internal scan pauses. Their
expected outputs are retained after validation against the corrected golden
RTL. Three new histories add the independent pause suite at TCK phase
offsets of 0, 0.5 and 1.5 ns. Candidate replay workers receive recorded input
stimuli and a model-only harness; golden RTL and expected outputs remain
maintenance assets. The manifest binds the repaired task and both sets of
histories. Its `pause_controls` field records the corrected-model positive
control and the previous-model negative control.

`tools/rebuild-jtag-replay.py` is the one-time migration utility from the
original `d032-v1` manifest. It validates retained histories before adding
the new ones and refuses to overwrite generated histories. Model controls
must be run through `maintainer/backend/replay.py` before marking a rebuilt
bundle qualified.

## Historical evaluation results

Commit `27f87a83d50f4aea5a48fa782be6f9db1a814e2a` preserves the pre-repair
implementation and replay assets. Historical candidate submissions, scores,
spreadsheets and paper tables have not been modified by this repair.
Reevaluation of affected submissions is pending. The maintenance checks
establish the repaired task's behavior; they do not establish that historical
candidate scores are unchanged. Keep old results associated with their
original task revision, and identify future results with `jtag-pause-v2`.
