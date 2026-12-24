# Lane compiler

From an FNX-IR chip to a program with the lane, `isa` = 5 (contract: `docs/rtl-fpga/corsia-v4/CORSIA-v4.md`). The lane is a ninth kind of place next to the
normal cores: 8 slots per cycle, short latency, for the instructions of the critical chain. One FPGA only.
Plan and results, in Italian: `docs/rtl-fpga/lane-compiler/`.

```
python compile_lane.py CHIP.fnx --torus 8x8 --memories-every 4 --seeds 1 2 3 [--no-lane] [--keep-dead-state] --out NAME
```

The program is the shorter of the two ways, with the lane and without; the report gives the cycles of both.

It is off by default: no other compiler calls it, and nothing in the other folders has changed. `--no-lane` makes the `isa` = 4 program of the same chip with
the same priority corrections, which is the fair comparison.

| File | What it does |
| --- | --- |
| `paths.py` | loads the modules of other folders, from outside |
| `graph.py` | nodes and latencies: the graph of the phase 2 compiler, plus XRCV, XSEND and the lane; carry chains |
| `schedule.cpp`, `schedule.py` | issue cycle, slot, port and bank of every node |
| `search.py` | which instructions go to the lane |
| `lane_registers.py` | the place of every value inside its lane bank |
| `emit_v5.py` | instruction words and document |
| `verify_program.py` | separate check of the finished program: follows the name of every value |
| `compile_lane.py` | puts it all together; writes files only when every check passes |
| `fast_run.py` | runs a finished program as C |

Only the v4 needs `emit_v5.py` and the XRCV / XSEND part of `graph.py`; the rest does not depend on the instruction set.

## Proofs

Tools: `lab/rtl-fpga/installa.sh`, `lab/rtl-fpga/installa-rocket.sh`, and a Python with `kahypar==1.3.7 numpy==2.2.6` (`venv-o8`, made as in
`lab/rtl-fpga/o8-memorie/esegui.sh`). First `source /home/claude/strumenti/ambiente.sh`.

| Proof | Command |
| --- | --- |
| tests of the rules | `python tests.py` |
| P1 schedule against the Python reference | `python proofs.py p1`, and with `--chip FILE.fnx --torus 8x8` |
| P2 random circuits against the interpreter | `python proofs.py p2` |
| P3 spoiled programs | `python proofs.py p3` |
| P4 one fault at a time in the code | `python mutations.py --results FILE` |
| P5 carry chains (C4) | `python proofs.py p5`, and with `--chip` |
| P6 fast run against the reference machine | `python proofs.py p6`, `python chips.py mid pico WORK` |
| P7 whole chips against Verilator (C5a) | `python chips.py compile pico WORK`, then `python chips.py run pico WORK` |
| P8 lane words in the real circuit | `python chips.py words pico WORK` |
| P9 no big chip is refused without a reason | `python proofs.py p9` |

`sources.txt` has the fingerprint of every file of other folders that was used: `python sources.py check` says whether one has changed since the proofs.
