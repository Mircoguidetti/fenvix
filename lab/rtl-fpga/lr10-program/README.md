# lr10-program: a real program on lr10, from reset, in the engine model

What was proven and what was not: `docs/rtl-fpga/lr10-program/RISULTATI.md` (Italian). Plan: `PIANO.md` there.
Everything heavy stays outside the repository, in `/tmp/lr10p`; here only scripts, logs and fingerprints (`results/`).

| File | What it does |
| --- | --- |
| `prepare_original.py`, `count_cycles.sh` | the published chip in Verilator: cycle of "Test passed", both buses at every cycle |
| `harness.py`, `convert.sh` | the chip with memory, load port, mmio responder and `test_done` inside; Verilog to FNX-IR |
| `compile.sh`, `export_program.py` | FNX-IR to a program for 8 FPGAs with compiler v4 at a5e90ee0 |
| `run_model.cpp`, `stimulus.h`, `run_long.sh` | the engine model with that program; long runs in pieces that can be taken up again |
| `run_verilator.cpp`, `build_verilator.sh` | the converted Verilog in Verilator, same inputs |
| `compare.py`, `compare_state.py` | outputs at every cycle; whole final state by name |
| `faults.py`, `fault_chip.sh`, `test_compare.sh` | faults put in on purpose; broken traces that `compare.py` must refuse |
| `check_3x3.sh`, `check_lr10.sh`, `check_memory.py` | all the checks of one program: 3x3, whole lr10; the memory of the program at the end |
| `check_engine.sh` | the fast engine against the reference one on lr10: same state |

## From nothing
```
bash ../installa.sh                                  # tools in /home/claude/strumenti
git clone https://github.com/epfl-vlsc/parendi-paperspace-demo /home/claude/ext/demo   # checkout 46cb8a77c078a2ff19369894f2f8b80c55cd0037
python3 -m venv /home/claude/strumenti/venv-o8       # then: pip install --only-binary :all: kahypar==1.3.7 numpy==2.2.6
mkdir -p /tmp/lr10p; g++ -std=c++17 -O3 -march=native -Wall -pthread run_model.cpp -o /tmp/lr10p/run_model
T=/tmp/lr10p; P=/home/claude/ext/demo/workloads/src/chipyard-common/bench/mt-mm

bash convert.sh BigRocket3x3CoreMeshConfig $T/3x3                                # 65 s
bash compile.sh $T/3x3/chip.fnx $T/3x3/all 6x6 --tieni-stato-morto                # 100 s
bash build_verilator.sh $T/3x3
bash check_3x3.sh 2; bash check_3x3.sh 4; bash check_3x3.sh 32
python3 -I faults.py $T/run_model $T/3x3/all.fnxm $P/mt-mm_2.hex $T/3x3/check-2.reference $T/original-3x3/bus-2.txt $T/faults
bash fault_chip.sh $T/3x3/chip.fnx $P/mt-mm_2.hex $T/3x3/check-2.reference $T/fault-chip

JOBS=2 bash count_cycles.sh BigRocket10x10CoreMeshConfig $T/original-10x10 2 4 32 | tee $T/count.log     # build: 6 min + 35 min of C++, 4.5 GB per compiler
LIMIT=12 bash convert.sh BigRocket10x10CoreMeshConfig $T/10x10                        # 11 min, 5 GB
LIMIT=14 bash compile.sh $T/10x10/chip.fnx $T/10x10/prog 18x18                        # alone on the machine
bash run_long.sh $T/10x10/prog.fnxm $P/mt-mm_2.hex $T/10x10/m2 20000 100000
bash check_lr10.sh 2 $T/count.log        # the same for mt-mm_32 (about an hour with 4 threads)
bash check_engine.sh $T/10x10/prog.fnxm $P/mt-mm_2.hex 60 $T/engine         # fast engine against the reference, from reset or from a save
```
