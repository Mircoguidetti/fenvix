# fpga-trip: how long a message takes from one FPGA to another on AWS F2

FPGAs of an F2 machine do not talk to each other: a message is written in the memory of the host by one and read from there by the other. This measures that trip with the
public image of AWS (`cl_dram_hbm_dma`, `agfi-09d63a981b83fa3ea`), so no circuit, no synthesis and no bucket of ours. The method is at the top of `trip.c`.

| File | What it is |
| --- | --- |
| `trip.c`, `boards.h`, `boards_real.c` | the measurement, on the real SDK |
| `sim/` | the same program on up to 8 simulated FPGAs (the generator of AWS in Verilator) around a fake memory whose times we choose |
| `tests/method.py` | does it find the true trip? 40 random cases, 3 faults of the memory; `--mutants`: 11 mistakes put in `trip.c` |
| `aws/run.sh` | the one command for AWS CloudShell. **It spends**, only with `FNX_SPENDO=si`; without it prints the cost and stops |
| `aws/on_machine.sh`, `aws/limits.sh`, `aws/cost.py`, `aws/cost.awk` | what runs on the machine, all the times, the cost in two ways |
| `tests/kit.py` | `run.sh` and `on_machine.sh` against a fake AWS behind the real AWS CLI, page closed after every call included |
| `already_measured.py`, `.awk` | what the run of December 21 already says, in two ways |
| `results/` | output of the tests |

```
export AWS_FPGA=<aws-fpga at c0671419>; bash sim/build.sh <folder>          # Verilator 5.054
python3 tests/method.py <folder>/trip; python3 tests/method.py <folder>/trip --mutants
FNX_AWSCLI=<venv with awscli==1.46.3> TRIP_SIM=<folder>/trip python3 tests/kit.py [names]
```

`FNX|TRIP|pair|0-1|inflight=1|...|mean_exact|nowait=N`: from FPGA 0 to FPGA 1, in ns, with the wait for the next read in it; `nowait` is without that wait (calculated).
With `mean_exact` the mean is exact, the rare cases also
have in them how much one read changes; `hidden_pause` says how long a pause of the host can stay
hidden in a sample. On a `pair` row this holds for the mean of the two ways. `mean_approx`: with the load, or if the host is not quiet. `at_most` (more reads in flight): the true trip is not longer, and not shorter by more than one read. The two ways of a pair must be averaged: only the mean is measured,
the difference between them is hidden in `skew` with the time the host takes to start each FPGA.
