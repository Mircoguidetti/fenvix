# lr10-all-cores: a program that makes all 97 cores of lr10 work, in Verilator and in the engine model

What was proven and what was not: `docs/rtl-fpga/lr10-all-cores/RISULTATI.md` (Italian). Plan and rules fixed before measuring: `PIANO.md` there.
The chip, its conversion, the compiler and the model are those of `../lr10-program`, used as they are. Everything heavy stays in `/tmp/lr10p` (`W`);
here only scripts, logs and fingerprints (`results/`).

| File | What it does |
| --- | --- |
| `sw/all_cores.S`, `make_program.py` | the program, and its expected results computed without the chip |
| `run_published.sh`, `read_report.py`, `choose_size.sh` | the published chip in Verilator; useful instructions per cycle of every core; the size of the program |
| `bus_fingerprint.py` | fingerprints of the 40 bus signals every 10,000 cycles, to compare two runs made on different machines |
| `speed.sh`, `speed_report.py` | Verilator's speed, old program against new, alternating pairs, rule of PIANO §3 |
| `build_3x3.sh`, `check_3x3.sh`, `moved.py` | the 6-core chip in the model: every cycle, final state by name, what moves |
| `build_lr10.sh`, `model_lr10.sh` | the whole lr10 in the model, from reset to the end of the test |
| `states.py`, `random_states.py`, `states_lr10.sh`, `run_states.cpp` | random states: right answers of the interpreter against the compiled program |
| `check_faults.sh`, `run_early.sh`, `count_faults.py`, `more_states.sh` | faults put in the compiled program on purpose, and who sees them |
| `setup.sh`, `all_3x3.sh` | tools and pieces; the three jobs on the 3x3 |

## On GitHub Actions
`.github/workflows/lr10-all-cores.yml` starts when it or `ci-trigger.txt` changes on `claude/project-thread-uiol2c`. The first line of `ci-trigger.txt` says which jobs:
`stage: others` (3x3, faults, random states of lr10; about 75 minutes), `stage: size` (chooses the size on lr10; hours), `stage: checks` (speed with 1, 2 and 4
threads, whole lr10 in the model; needs `results/expected.txt`, the `EXPECTED ` lines of the size job without that word).

## By hand, on the 3x3 (4 CPUs, about 3 hours one after the other)
```
bash ../installa.sh; bash setup.sh; bash build_3x3.sh
bash all_3x3.sh checks; bash all_3x3.sh faults-1; bash all_3x3.sh faults-2
python3 count_faults.py results --unseen > /tmp/count.txt; bash more_states.sh /tmp/count.txt 4
```
`setup.sh` fills `W/v4` with `lab/rtl-fpga` and `docs/rtl-fpga/contratti`: the compiler reads `isa.csv` there, and `../lr10-program/compile.sh` takes only the first.
