# dv-075 address-channel validity repair

This update addresses [issue #3](https://github.com/JiaruQian/DVBench/issues/3).
The task revision is `rdma-validity-v2`; the replay revision is
`d075-arvalid-mask-v2`.

The Ref comparator previously compared `ARADDR` and `ARLEN` on every
post-reset observation, including cycles with `ARVALID=0`. This could reject
a model that presented the correct sequence of valid requests but retained
different address/length values between requests. The reference UVM checker
already used the address-channel valid window.

The public requirements R-RDMA-001 and R-RDMA-004 now explicitly state that
address and length are unconstrained during reset and when `ARVALID=0`,
including after reset and after the final segment. The same clarification
is included in the maintenance requirements, rubrics and reference documents.
The comparator now uses the golden `ARVALID` to select the address/length
comparison window:

| Condition | Comparison |
|---|---|
| Reset asserted, or golden `ARVALID=0` | Mask only `ARADDR` and `ARLEN` in the address channel |
| Golden `ARVALID=1`, `ARREADY=0` | Compare address and length throughout the stall |
| Golden `ARVALID=1`, `ARREADY=1` | Compare the accepted request's address and length |
| Any retained sample | Continue checking `ARVALID`, defined constants and other control outputs; stream fields retain their independent `dout_tvalid`/`tkeep` masks |

Candidate predictions cannot control the mask. A mismatch in `ARVALID` still
fails the sample. Invalid address cycles remain in the sample denominator,
so a valid stream-data error in the same cycle is still detected. Constant
fields such as ARID, ARSIZE and ARBURST retain their specified checks.
Golden RTL, the reference model, UVM checker, mutants, input histories and
golden output traces are unchanged.

The regression checks the valid/ready combinations, stalled addresses,
incorrect valid signals, simultaneous stream data, reset, unknown values,
constant fields and stream byte masks. It also exercises the actual operator
comparator entry and all six packaged histories with golden outputs and
equivalent predictions that hold address/length during invalid cycles.
Both sets preserve the 174,441-point denominator and have no mismatches.

Run without a simulator:

```sh
python3 -B maintainer/tasks/dv-075/tests/test_replay_validity.py -v
```

The replay manifest records the new comparator and task-file hashes together
with the previous revision's provenance. Commit
`eb88424c29b6ec7c59f1811de0938c13d63de58f` retains the pre-repair assets.

This is a task and evaluator repair. Historical candidate results,
spreadsheets and paper tables are retained under their original evaluation
rules. Reevaluation of affected submissions and updates to the paper are
deferred to a subsequent experiment update. The maintenance controls above
are not new candidate experiment results.
