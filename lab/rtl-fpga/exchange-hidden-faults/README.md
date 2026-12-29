# The 106 faults that the replay does not show

`f2-exchange-prep` replays recorded runs on one real FPGA among fakes. 106 of the 305 faults put in the circuit pass that replay unseen (`f2-exchange-prep/tests/not_shown.txt`).
Here each of them has a class, given by a run, and those that do harm have a drill that sees them, still with **one** real FPGA among fakes. Results, in Italian: `docs/rtl-fpga/exchange-hidden-faults/RISULTATI.md`.

| file | what it is |
|---|---|
| `board.py`, `bench/board.cpp` | one simulated FPGA as a program on the board sees it: host port, registers, memory pages, time. It includes the bench of `f2-exchange-prep` as it is |
| `party.py` | the other FPGAs and the host, written again from the contract. They tell the truth, or lie in the way a drill asks for |
| `family.py` | the programs of the drills, as instructions and as a few lines of numpy; `drills_test.py` compares the two with the C++ model of the core |
| `play.py` | plays a program on the board and checks every word, credit and error |
| `drills.py` | the drills. Each one says the faults it must see, what sizes it needs (`needs`), and the ingredient without which it must not see them |
| `run_drills.py` | runs them on the right circuit and on the broken ones |
| `refute.py` | the faults that change nothing, or only the times: the reason, and the stimuli made to prove it wrong |
| `storm.py` | programs, traffic and moments taken at random, within the contract: a search for faults that do worse than their own drill shows |
| `formal.py` | the same faults inside the proofs of branch `claude/extra-exchange-formal` |
| `check.py` | makes the table of the 106, and stops if a rule is broken |

How to do everything again (4 processors, about two and a half hours, plus the circuits to build; needs what `f2-exchange-prep` needs, and `F2X_BUILD` for the 115 circuits it builds):

    python3 build_all.py
    python3 run_drills.py --right --cut --places --out right.jsonl
    python3 run_drills.py --faults --cut --places --out faults.jsonl
    python3 refute.py --seeds 3 --out refute.jsonl
    cat right.jsonl faults.jsonl > runs.jsonl
    python3 run_drills.py --cross runs.jsonl --out cross.jsonl
    python3 storm.py runs.jsonl --out storms.jsonl
    python3 run_drills.py --measured --right --cut --places --out measured.jsonl
    python3 run_drills.py --measured --faults --cut --places --out measured.jsonl
    python3 drills_test.py runs.jsonl refute.jsonl storms.jsonl
    python3 check.py runs.jsonl refute.jsonl cross.jsonl storms.jsonl measured.jsonl --table ../../../docs/rtl-fpga/exchange-hidden-faults/TABELLA.md

The runs of the table are in `results/`, compressed; `check.py` and `drills_test.py` read them as they are. The version saved in each run depends also on the order of the folders: `F2X_BUILD` must be a folder that comes before the repository in alphabetical order
(here `/home/claude/build-f2x` and `/home/claude/fenvix`), or `check.py` says that the runs are of another version:

    cd results && python3 ../check.py runs.jsonl.gz refute.jsonl.gz cross.jsonl.gz storms.jsonl.gz measured.jsonl.gz

The text of a fault always comes from `circuit_faults.all_faults()`: if the circuit changes and a fault no longer applies, nothing here hides it.
