# unseen-faults: which faults change something in the chip, and tests from random states that see them

What was proven and what was not: `docs/rtl-fpga/unseen-faults/RISULTATI.md` (Italian). Plan, seeds and target fixed before measuring: `PIANO.md` there.
The chip, its conversion, the compiler and the engine model are those of `../lr10-program` and `../lr10-all-cores`, used as they are. Everything heavy stays in
`/tmp/lr10p` (`W`); here only scripts, logs and lists (`results/`).

## The one command for a compiled chip
```
bash hard_states.sh OUT PROGRAM.fnxm CHIP.fnx STATES JOBS [--removed NAME.tolti.txt] [--faults LIST]
```
Every state has all the registers, inputs and memories written again; after one cycle every register, output and memory word of the compiled program is
compared with the chip. Exit 0 only if all the pieces were compared to the end and are equal. For lr10 in its final form change the three files and nothing else:
PROGRAM, CHIP (the chip given to the compiler) and `--removed`, the list of what the compiler removed. If the program reads memories one cycle early (registers `anticipa/...`) CHIP must
be the one rewritten by the compiler, `NAME.lavoro/chip.fnx`: the command says so by stopping with "not in the chip: anticipa/...".

| File | What it does |
| --- | --- |
| `hard_states.cpp`, `.sh`, `merge.py` | the command above; the engine is `../lr10-program/run_model.cpp`, included as it is |
| `chip.h` | FNX-IR interpreter in C++; `check_interpreter.py` compares it with the one of the project |
| `states.h` | how the states are made: `uniform`, `mixed`, `paths:N` (the one used, N = 1000), `run:FILE` (a real run from the reset) |
| `cone.h` | quick answer for a fault at a state; only proposes, the engine confirms |
| `pick_faults.py` | lists of faults, or one changed program |
| `fault_effect.py` (z3), `fault_effect_2.py` (bits and CaDiCaL) | can the fault change anything in one cycle, from any state? Two ways that share no code |
| `witness_states.py`, `check_witnesses.sh` | the states found by the first way, in the engine |
| `verdicts.py`, `verdicts.awk` | one answer per fault and the share that counts; two counts written apart |
| `reach.sh` | does the chip get there from the reset? Real runs, the whole state compared at every cycle |
| `old_tests.sh` | what the tests of `lr10-all-cores` see of the same list |
| `wild_program.py`, `sw/wild.S`, `sw/directed.S` | programs for `reach.sh`: random instructions in user and supervisor mode, and two written for the old unseen faults |
| `check_lr10.sh`, `.github/workflows/unseen-faults.yml` | the command on lr10 in four pieces, with 20 faults as counter-test |
| `check_text.py` | the numbers of RISULTATI.md, counted again from `results/`; stops if the text says another one |
| `test_hard_states.sh`, `test_solvers.sh`, `test_compile_sh.sh` | each of the above fails when an error is put in on purpose |

## What is in `results/`
| File | What it holds |
| --- | --- |
| `old`, `training`, `exam` `.list` | the faults: label, row of the program, change. `unseen-with-effect.list`: the 18 of the old ones nobody saw; `exam-not-seen.list`: the 5 of the exam |
| `*-effect-1.txt`, `*-effect-2.txt` | answers of the two solvers |
| `exam-states.txt`, `training-and-old-states.txt` | what the 20,000 states see |
| `exam-old-tests.txt`, `exam-old-tests-more.txt` | what the tests of `lr10-all-cores` see of the exam: 140, and 3 more with the four series of `more_states.sh` |
| `unseen-uniform-states.txt` | those 18 in 2,000 states all at random, in how many the instruction gives another value: `hard_states $P $C --style uniform --seed 1 --states 2000 --faults results/unseen-with-effect.list --reach --drop 0` |
| `old-shown.txt`, `exam-shown.txt` | the states of the first solver, in the engine |
| `reach.txt`, `reach-runs.txt`, `exam-not-seen-reach.txt` | real runs from the reset |
| `lr10-seed-1.txt`, `lr10-seed-2.txt` | lr10 on GitHub Actions, four machines each |
| `test-*.txt` | the tests that must fail when an error is put in |

## By hand, on the 3x3 (4 CPUs)
```
bash ../installa.sh; bash ../lr10-all-cores/setup.sh; bash ../lr10-all-cores/build_3x3.sh
python3 -m venv /tmp/z3env; /tmp/z3env/bin/pip install --only-binary :all: z3-solver==5.5.0 python-sat==1.9.dev27
P=/tmp/lr10p/3x3/all.fnxm; C=/tmp/lr10p/3x3/all.lavoro/chip.fnx; O=/tmp/lr10p/hard
bash hard_states.sh $O/exam $P $C 20000 4 --faults results/exam.list                       # 4 minutes
/tmp/z3env/bin/python fault_effect.py $P results/exam.list $O/exam-1 --jobs 4              # an hour; UNKNOWN: again on those alone with --seconds 3000
/tmp/z3env/bin/python fault_effect_2.py $P results/exam.list $O/exam-2.txt --jobs 4        # 2 minutes
python3 -I verdicts.py results/exam.list $O/exam-1.txt $O/exam-2.txt $O/exam.txt
bash check_witnesses.sh results/exam.list $O/exam-1 $O/exam-shown.txt
bash reach.sh results/unseen-with-effect.list $O/reach 60000 4 directed:1 directed:2 wild:21 wild:22      # about 40 minutes
bash test_hard_states.sh; bash test_solvers.sh results/old.list results/training-and-old-states.txt; bash test_compile_sh.sh
```
