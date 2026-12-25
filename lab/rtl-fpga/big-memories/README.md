# Big memories: a memory of more than 64 KiB in many cores

The rule and the plan: `docs/rtl-fpga/big-memories/PIANO.md`. The results: `docs/rtl-fpga/big-memories/RISULTATI.md`. Nothing here changes the files of the other
folders: the changes are in `patches/`, one for each owner, to be applied in the order of their numbers **after** those of `memory-images`.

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

## When a patch is grafted
1. First the changes of `memory-images`, from its `ported/`: 1, 2 and 3 are already on the common branch (df35b2e0), 4, 5, 6 and `host-v4.patch` are its graft B (its `PASSAGGIO.md`), which waits for the host program: nothing of these goes in before B. Then `graft_check.sh` with the commits of the day (COMMON, IMAGES, BRANCHES): it says what does not fit.
2. On the compiler with batches, which is now on the common branch (73e28dc2), change 2 does not fit in `compila4.py` and `fronte.py`: `ported/2-compiler.patch` is the same change written again for it (and `ported/1-rule-contracts.patch` is change 1 with its sentence in the `ISA.md` of today: the other four are those of `patches/`). There
   `fits` and `spread_memories` count the pieces and not the whole memory. `graft_check.sh` leaves that tree in SCRATCH/today, and the same without these changes in SCRATCH/before:
   `verilog.py` runs on it with the WORK of the tree above (`v4`, `p2`, `lane`: they start from the translated circuit), and so do `small.py`, `every_test.py` and `owners_faults.py`.
3. The owner applies the patch with `git apply` and runs what the table says. **Changes 2 and 3 go in the same commit:** with 2 alone `prove.py mano` and `prove.py golden` stop, because they run a big memory on
   the models of 3.
4. `memory-images/proofs/faults.py` looks for five lines that changes 3 and 5 write again: `ported/memory-images-faults.patch` puts the new ones.
5. After 1, 2, 3 and 5 the lane compiler wants its proofs again and `python sources.py write`. `coverage_check.py mutants` of `compilatore-v4` (`fronte`, `compila4`, `controlla4`) was run with change 2 on 73e28dc2 (2,336 faults, `today-mutants` of `github/run.sh`): the two that change 2 hid have a test now;
   one is not seen without these changes either (`Opzioni.__init__`, the limit of the decimals of `row_cost` moved from 10^9 to 11^9).

| Patch | Owner | Proof, and what it must say |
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
