# FIFO - Assertions and Coverage Guide

## Overview

The FIFO design now includes dedicated assertion instrumentation in the DUT bind layer and functional coverage in both the DUT bind layer and the testbench monitor path.

### Files Added/Updated

- `dut/fifo_assertions.sv`: Assertions + covergroups for FIFO protocol and occupancy behavior
- `tb/fifo_coverage.sv`: Testbench functional coverage model sampled from monitor transactions
- `tb/monitor.sv`: Samples functional coverage every observed cycle outside reset
- `tb/transaction.sv`: Carries FIFO state needed for functional coverage sampling
- `tb/fifo_test_suite.sv`: Added `tc11_assert_cov_stress()` testcase
- `tb/test.sv`: Added testcase selection for `TC=11`
- `sim/flist.f`: Includes `../dut/fifo_assertions.sv`
- `sim/Makefile`: Coverage-enabled compile/run/report targets

## Running with Assertions and Coverage

### VCS Coverage Flow

#### Step 1: Compile with coverage
```bash
cd sim
make clean
make comp COVERAGE=1 SIM=vcs
```

#### Step 2: Run stress testcase with coverage enabled
```bash
make run COVERAGE=1 SIM=vcs TC=11
```

#### Step 3: Generate coverage report
```bash
make cov SIM=vcs
```

Generated output:
- `coverage_merged/` (HTML + text dashboard)

### IUS Coverage Flow

#### Step 1: Compile with coverage
```bash
cd sim
make clean
make comp COVERAGE=1 SIM=ius
```

#### Step 2: Run stress testcase
```bash
make run COVERAGE=1 SIM=ius TC=11
```

#### Step 3: Generate coverage report
```bash
make cov SIM=ius
```

Generated output:
- `coverage_ius/` (HTML)
- `coverage_report_ius.txt` (text)

## Assertions Implemented

1. `p_empty_definition`: `empty` flag matches `counter==0`
2. `p_full_definition`: `full` flag matches `counter==DEPTH`
3. `p_counter_bounds`: `counter` never exceeds FIFO depth
4. `p_counter_inc_on_write_only`: write-only accepted transaction increments counter
5. `p_counter_dec_on_read_only`: read-only accepted transaction decrements counter
6. `p_counter_stable_on_simul`: simultaneous accepted read/write keeps counter stable
7. `p_counter_stable_on_blocked_ops`: blocked overflow/underflow attempts do not change counter
8. `p_wdptr_advances_when_write_accepted`: write pointer increments only on accepted write
9. `p_wdptr_stable_when_write_not_accepted`: write pointer stable when no accepted write
10. `p_rdptr_advances_when_read_accepted`: read pointer increments only on accepted read
11. `p_rdptr_stable_when_read_not_accepted`: read pointer stable when no accepted read
12. `p_reset_state`: reset drives FIFO to empty canonical state

## Coverage Goals

- Operation-state coverage for idle, write, read, simultaneous, overflow-attempt, underflow-attempt
- Counter bins for empty/low/mid/high/full occupancy
- Pointer value coverage for all pointer states
- Cross coverage of operation state vs occupancy
- Transition coverage for empty-to-full and full-to-empty
- Temporal cover properties for eventually reaching full from empty and vice versa

## Testbench Functional Coverage Added

The monitor now samples a dedicated testbench covergroup on every observed cycle outside reset. This complements the DUT-bound covergroups by tracking what the stimulus and observed interface behavior actually exercised.

Covered items:

- Operation classification: idle, accepted write, accepted read, accepted simultaneous read/write
- Negative scenarios: write blocked by full, read blocked by empty, simultaneous read/write at full, simultaneous read/write at empty
- FIFO occupancy bins: empty, low, mid, high, full
- Flag-state legality: empty, active, full, and illegal `full && empty`
- Pointer coverage: all read/write pointer values plus wraparound transitions
- Data coverage: representative `datain` and `dataout` ranges for accepted transfers
- Crosses: operation kind vs occupancy, operation kind vs flag state

## How To Improve Coverage Further

To push functional coverage higher, focus on adding or running tests that close the bins and crosses most likely to remain sparse:

1. Merge multiple directed runs instead of relying only on `TC=11`. In practice, `TC=4`, `TC=5`, `TC=6`, `TC=7`, `TC=10`, and `TC=11` together should cover the most meaningful FIFO states.
2. Add explicit pointer-wrap tests that force `wdptr` and `rdptr` through `7 -> 0` more than once. This is the easiest way to close wrap bins deterministically.
3. Add directed data-pattern tests for `8'h00`, `8'hFF`, low-range, mid-range, and high-range values so the input/output value bins are hit intentionally rather than probabilistically.
4. Add boundary-focused simultaneous read/write tests at `counter==0`, `counter==1`, `counter==DEPTH-1`, and `counter==DEPTH` to improve cross coverage between operation kind and occupancy.
5. Run and merge coverage across separate tests rather than resetting coverage each time. Cross bins usually close faster with merged databases than with one longer random run.
6. If closure still stalls, add a small coverage report review step after each run and create one directed testcase per uncovered cross bin rather than increasing random traffic blindly.

## Quick Commands

```bash
# Run standard compile/run (defaults to TC11)
make clean
make comp SIM=vcs
make run SIM=vcs

# Single testcase shortcuts
make tc1
make tc10
make tc11

# Coverage flow
make clean
make comp COVERAGE=1 SIM=vcs
make run COVERAGE=1 SIM=vcs TC=11
make cov SIM=vcs
```
