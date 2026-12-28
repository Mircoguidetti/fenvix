# multi-fpga: more FPGAs, words that may arrive late, and the fast lane

A compiler for F FPGAs (1 to 8) that writes a deadline for every batch of words between them, with or without the fast lane. Plan (Italian): `docs/rtl-fpga/multi-fpga/PIANO.md`.
The output is an `isa` = 4 program, or 5 with the lane. It uses `compilatore-v4/` and `lane-compiler/` from outside and changes neither.

    source /home/claude/strumenti/ambiente.sh          # see installa.sh
    export FNX_STRUMENTI=... FNX_KAHYPAR_INI=...       # as for compilatore-v4
    python compile_multi.py CHIP.fnx --fpgas 8 --torus 18x18 --memories-every 4 --seeds 1 2 3 --L 5 --exchange 1919 [--lane] [--processes 2] --out NAME
    python run_chip.py CHIP.fnx NAME --cycles 100      # the program against the chip, from random states

| File | What |
|---|---|
| `lane.py` | the lane compiler seen from here; its schedule with a first cycle for some nodes |
| `multi_graph.py` | the graph of one FPGA with the words of the others; the work behind each of those words |
| `deadlines.py` | the deadline of every word: the earliest that its sender can respect, the latest that its readers can wait for, and one between the two |
| `emit_multi.py` | one document for all the FPGAs, with the batches |
| `verify_multi.py` | the check of the finished program, written apart: it follows the name of every value through the batches too |
| `placement.py` | one FPGA split between its cores and the lane |
| `remedies.py` | the registers of the network when they are not enough; and other placements, only for a chip that would be refused |
| `lane_choice.py` | which instructions go to the lane, chosen by the native scheduler of `corsia-lr10` |
| `work_folder.py` | what takes long and can be used again (`--work FOLDER`), with what it was made from |
| `compile_multi.py` | everything together, and the report |
| `fast_multi.py`, `run_chip.py` | a finished program run fast, against the interpreter of the chip |
| `github/` | the test on lr10 on free machines: `run.txt` says the jobs, `lr10.sh` is one of them, `table.py` reads their logs and applies the rules |
| `fingerprints.py`, `fingerprints.txt` | 2,000 small chips whose programs must come out the same, byte for byte, after every change; `github/golden_lr10.txt`: those of lr10 |
| `tests.py`, `faults.py` | the proofs: `python tests.py random`, `spoiled`, `circuit` (Verilator), `rules`, `same`, `files`, `remedies`; `python faults.py` |
| `coverage_check.py`, `mutants.txt` | every statement changed by machine: a proof notices, or the change is listed with the reason why it is not an error |
| `github/checks.txt`, `check.sh` | the proofs above on free machines, one line each |

In the report: `cycles`, the Vcycle with the exchange inside; `exchange_tolerated`, how long the exchange may be before the engine waits; `exchange_bound` (with
`--transport`), the longest exchange that the circuit can make with that transport; `guaranteed`, whether the bound is within the exchange asked for and all the batches, inputs too, have the time to go in (never with the lane: its circuit is not there yet);
`placed_again`, there only for a chip that did not fit as it was placed at first: what was tried;
`cycles_reactive`, the Vcycle when the test bench needs the outputs of a cycle to choose the inputs of the next one.

Limits, all said by the tools: a memory of more than 32,768 words of 16 bits is refused (`compilatore-v4` splits it, this compiler does not); `run_chip.py` refuses a chip with first contents in its memories and a program with early reads (`early_reads` in the report), or files that were not written together. A host that
writes registers or memories of a program with early reads while it stands still has to write those too (`warnings`).
