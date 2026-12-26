# lr10-v4-run: the whole lr10 from reset to the end with the programs for 8 FPGAs, without the lane and with it

What is proven and what is not: `docs/rtl-fpga/lr10-v4-run/RISULTATI.md` (Italian). Plan and rules fixed before measuring: `PIANO.md` there.
Nothing outside this folder is changed: the chip and its fingerprints come from `../lr10-program` and `../lr10-all-cores`, the compiler from `../multi-fpga`, the host program from
`../host-v4`, the machines that count delays from `../isa-v4` and `../corsia-v4`. The chip has no license: chip, programs and saved states stay in `/tmp/lr10p` (`W`), here only numbers.

| File | What it does |
| --- | --- |
| `export.py`, `run_v4.cpp` | a compiled program in a compact form, and the engine that runs it with threads: values only, no delays. A fingerprint (mark) of every register at each cycle |
| `check_random.py` | the engine on random circuits, against the interpreter of the chip |
| `build_3x3.sh`, `check_3x3.sh` | the 6-core chip: programs, whole run against Verilator at every cycle, final state by name |
| `faults.py` | faults on purpose on the 6-core chip, and who sees them |
| `build_lr10.sh`, `run_lr10.sh` | lr10: program, whole run against the fingerprints of the published chip; in pieces, it goes on from the last one |
| `test_run_lr10.sh` | does `run_lr10.sh` refuse wrong runs? On the 6-core chip |
| `first_lr10.sh` | first cycles of lr10: real loader and host program with 8 FPGAs, three flipped bits, a changed fingerprint |
| `windows_lr10.sh`, `windows.sh`, `delays.py`, `chip_window.py` | windows of a run with the delays of the exchange, and against the interpreter of the chip |
| `host_run.py` | a program through the real host program, outputs at every cycle and final state |
| `mark_blocks.py`, `first_blocks.py`, `compare_logs.py` | fingerprints every 10,000 cycles; two runs made on two machines compared from their logs |
| `results/` | logs |

## On GitHub Actions
`.github/workflows/lr10-v4-run.yml` starts when `github/run.txt` changes on `claude/project-thread-jg0mhu`: one job for each line, at most seven at a time. The lines are explained in `github/job.sh`.

## By hand (4 CPUs, 16 GB)
```
bash ../installa.sh; source env.sh; bash setup.sh
python check_random.py; bash build_3x3.sh; bash check_3x3.sh; bash test_run_lr10.sh        # about an hour and a half; python: $PY
bash build_lr10.sh words-1 4 lane; bash first_lr10.sh lane; bash run_lr10.sh lane           # about an hour, 5 minutes, 2 hours and 40
```
