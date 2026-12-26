# Big memories: a memory of more than 64 KiB in many cores

The rule and the plan: `docs/rtl-fpga/big-memories/PIANO.md`. The results: `docs/rtl-fpga/big-memories/RISULTATI.md`. The six
changes are in the real files since 25/12/2026 (`docs/rtl-fpga/big-memories/INNESTO.md`). `patches/` and `ported/` are how they were made and proved on copies.

A memory that does not fit in the 32,768 words of a core is cut in the circuit, just before it becomes words: slices of 16 bits, then banks of 32,768 entries. In the
compiled program it is still one memory, with `banco` and `pezzi` in the place of `fpga`, `core` and `base` (`ISA.md`, section 6). The rule is in one file,
`fase1/fnxir/split_memories.py`.

## Build the tree and prove it
`installa.sh` first, and `numpy==2.2.6` in the same Python (`P` below). Everything is written outside the repository, but for `speed.json` if `--out` says so. Clone with the whole history.

    source /home/claude/strumenti/ambiente.sh
    $P -I build_tree.py /tmp/tree                                  # the project, the changes of memory-images, and these
    $P -I build_tree.py /tmp/before --base                         # without these
    make -C /tmp/tree/lab/rtl-fpga/runtime-host && make -C /tmp/before/lab/rtl-fpga/runtime-host
    cd proofs
    $P -I verilog.py /tmp/tree /tmp/work all                       # 1, 2, 4: ../circuits against Verilator, two images, 1 and 2 FPGAs
    $P -I small.py /tmp/tree ir 0 5000 /tmp/small                  # 2b: random circuits with tiny banks; also v4, p2, v2, lane
    $P -I placement.py /tmp/tree /tmp/before                       # 2c: a memory in every core: if there is place it is found
    $P -I callers.py /tmp/tree /tmp/work                           # 2c: who does not ask for the cut stops
    $P -I outside.py /tmp/tree /tmp/work all /tmp/before           # 3: UVM, host, model of the v4, malformed documents, readers of yesterday
    $P -I runner.py /tmp/tree /tmp/runner                          # 3: lr10-program/run_model.cpp
    $P -I speed.py /tmp/tree /tmp/speed --out /tmp/speed.json        # 5: cycles of the FPGA for one cycle of the chip, ten seeds
    $P -I same.py /tmp/tree /tmp/before /tmp/same --one-in 24      # 6: nothing changes without a big memory
    $P -I faults.py /tmp/tree /tmp/work                            # 7: one broken line at a time
    $P -I stages.py /tmp/work /tmp/stages                          # 6b, 8: the changes one after the other, with the tests that the folders already have
    $P -I owners_faults.py /tmp/tree                               # 8: the faults that the project puts in its files still find their line
    for k in 1 2 3 4; do $P -I owners_faults.py /tmp/tree --host $k/4; done     # 8: every fault in every new line of the host library
    bash ../graft_check.sh /tmp/graft                              # 8: do they fit on the branches of today?

Each program says at its top what it does and exits with 1 if something is wrong. `github/run.sh` runs the long ones on a free machine.

## The proofs on the project of today
Until change 7 of `memory-images` is in the real files, a proof that starts from Verilog with first contents needs its translator: two trees, as in its README, "How a graft is proved".

    $P -I ../memory-images/build_tree.py /tmp/before --at bb6db3f5 --front --only 7   # the last commit before the graft; for `same.py` alone, any commit to compare with
    $P -I ../memory-images/build_tree.py /tmp/tree --at HEAD --front --only 7
    $P -I proofs/readers.py /tmp/tree /tmp/readers                 # 3d: who reads a .fnxm by itself stops on a memory in pieces; who uses motore.cpp compiles (not the two benches of fase3/banco)
    bash proofs/by_name.sh /tmp/by_name                            # 3e: registers written by name (`genera.py --backdoor`) in a chip with a memory in pieces

Then `verilog.py`, `small.py`, `callers.py`, `outside.py` (its BEFORE has to be of before the graft: its readers must not know the pieces), `runner.py`, `placement.py`, `same.py` and `faults.py`, as above.
Not `stages.py` and `graft_check.sh`, which are about the graft, and not `owners_faults.py`: it looks at what a tree changes over its last commit, and here nothing is changed. That one, and the
tests of the owners before and after, go through `github/run.sh "graft compiler 1/1"`, `lane-faults 1/1`, `host-faults 1/2`, `every 1/4`, ..., which makes the right trees; `github/parts.txt` is
the list of what a push starts.

Who changes `lane-compiler`, or a file that it reads, runs its proofs again and `python sources.py write`; for `cl-v4-exchange` the same with `make_rtl.py`. `readers.py` stops on a new program that has
the word MEM, the name of the section of the memories in a `.fnxm`: if it reads that file it has to know the pieces, or stop; then it goes in one of the lists there.

| Change | Owner | Proof, and what it must say |
| --- | --- | --- |
| 1 rule and contracts | contracts | `small.py ir`: 0 wrong; the memories still stop in `legalizza` |
| 2 compiler | compiler | `callers.py`, `same.py`: 0 different; before 3 a big memory compiles and the models of yesterday stop on it |
| 3 models | compiler | `verilog.py` `v4` and `p2`, `runner.py`: `errors: []` |
| 4 UVM | `g1-g2` | `outside.py uvm`: `errors: []` |
| 5 core v4 and lane | v4 format | `verilog.py lane`, `outside.py v4`: `errors: []` |
| 6 host | host | `outside.py host` and `documents host`, also with the sanitizers: `errors: []` |

## What stops with a big memory
`esegui.py --fpga P` of `compilatore-v4`, which runs one FPGA alone from its own working files: there the pieces are not yet one memory, and it says that the memory is in the
chip and not in the program. The whole program runs. The readers of before these changes stop as soon as they open the program.

## Files
| File | What it is |
| --- | --- |
| `patches/`, `ported/` | the changes; the two written again for the common branch of today, and the new lines for the faults of `memory-images` |
| `circuits/` | one circuit for each form; the first line says why it is there |
| `shapes.py` | cores, reads and messages of the two ways of cutting, counted twice |
| `speed.json` | the numbers of the slowdown, all the seeds |
| `graft_check.txt` | what `graft_check.sh` said on 25/12/2026 |
