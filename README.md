# FIFO Verification Environment

This repository contains a SystemVerilog FIFO DUT, a lightweight class-based testbench, bound assertions, and functional coverage.

## Functional Coverage

Functional coverage is now collected from two places:

- `dut/fifo_assertions.sv`: DUT-bound coverage for protocol, occupancy, and temporal behavior
- `tb/fifo_coverage.sv`: Monitor-sampled testbench coverage for operation type, FIFO level, pointer wrap, flags, and transfer data classes

The monitor samples coverage on every observed cycle outside reset, so the coverage model reflects what the interface actually exercised.

## Running Coverage

```bash
cd sim
make clean
make comp COVERAGE=1 SIM=vcs
make run COVERAGE=1 SIM=vcs TC=11
make cov SIM=vcs
```

The HTML report is generated in `sim/coverage_merged/`.

## How To Improve Coverage

1. Merge directed and random tests instead of depending on only `TC=11`. The best starting set is `TC=4`, `TC=5`, `TC=6`, `TC=7`, `TC=10`, and `TC=11`.
2. Add pointer-wrap directed tests so both `wdptr` and `rdptr` hit `7 -> 0` repeatedly.
3. Add data-pattern tests for `8'h00`, `8'hFF`, low-range, mid-range, and high-range payloads to close the value bins deterministically.
4. Add boundary-focused simultaneous read/write scenarios at empty, near-empty, near-full, and full occupancy to improve cross coverage.
5. Review uncovered bins after each merged run and add one directed testcase per stubborn uncovered cross instead of extending random traffic blindly.

Detailed assertion and coverage notes are documented in `ASSERTIONS_AND_COVERAGE.md`.

---

## Git Workflow

### Clone the repository

```bash
git clone https://github.com/mahendrabmleo/fifo_design.git
cd fifo_design
```

### Check status and staged files

```bash
git status
git diff --cached          # view staged diff before commit
```

### Stage changes

```bash
# Stage specific files
git add tb/fifo_coverage.sv tb/monitor.sv tb/transaction.sv

# Stage all tracked and new source files (respects .gitignore)
git add .
```

### Commit

```bash
git commit -m "Your descriptive commit message here"
```

### Push to remote

```bash
# First push (set upstream)
git push -u origin main

# Subsequent pushes
git push
```

### Add a new remote

```bash
git remote add <name> https://github.com/<user>/<repo>.git
git push <name> main
```

### View remotes

```bash
git remote -v
```

### Pull latest changes

```bash
git pull origin main
```

### Useful shortcuts

```bash
git log --oneline -10      # last 10 commits (compact)
git diff HEAD              # unstaged changes vs last commit
git stash                  # shelve uncommitted work temporarily
git stash pop              # restore shelved work
```