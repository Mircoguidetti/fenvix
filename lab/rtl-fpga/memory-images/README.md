# Memory images: memories filled from files, from the translator to the models

The rule and the plan: `docs/rtl-fpga/memory-images/PIANO.md`. The results: `docs/rtl-fpga/memory-images/RISULTATI.md`. Nothing here changes the files of the
other folders: the changes are in `patches/`, one for each owner, to be applied in the order of their numbers. The last one opens the translator.

## Build the tree and prove it
`installa.sh` first, and `numpy==2.2.6` in the same Python (`P` below); `FNX_STRUMENTI` and the paths of Verilator as in `lab/rtl-fpga/fase0`. Everything is
written outside the repository. Clone with the whole history: the commits c63cefc3 and 30076969 are needed.

    $P -I build_tree.py /tmp/tree                         # the project with the changes
    $P -I build_tree.py /tmp/base --base                  # the project as it was
    make -C /tmp/tree/lab/rtl-fpga/runtime-host && make -C /tmp/base/lab/rtl-fpga/runtime-host
    cd proofs
    $P -I prove_reader.py /tmp/tree                       # A: the reader of the files against Verilator
    $P -I prove_circuits.py /tmp/tree /tmp/work           # B, D: the circuits of ../circuits
    $P -I pico_reference.py /tmp/tree /tmp/pico           # C, D: PicoRV32 with its memory inside
    $P -I pico_compiled.py /tmp/tree /tmp/pico 1          #       and with 2 instead of 1
    $P -I same.py /tmp/tree /tmp/base /tmp/same           # G: without images nothing changes
    $P -I opening.py /tmp/tree /tmp/base /tmp/work        # F, H: the opening proof (it also runs uvm.py, lane.py, host.py, stops.py, rom_values.py)
    $P -I host_faults.py /tmp/tree /tmp/base              # the faults of runtime-host, on the changed lines
    $P -I prefixes.py /tmp/base /tmp/work /tmp/stages     # I: every stage of the graft, with only the first patches
    $P -I faults.py /tmp/tree /tmp/base /tmp/work /tmp/pico       # E: one fault at a time

Each program says at its top what it does and exits with 1 if something is wrong.

## When a patch is grafted
1. `build_tree.py FOLDER --at COMMIT`, with the last commit of the branch: if a patch does not fit any more it stops and says where. `--only 1,2,3` puts on only
   some of them (always the first ones).
2. The owner applies the patch with `git apply`, runs the proofs of the table below on the result, and the tests that the folder already has.
3. After patches 1, 2, 3 and 5, which change files that the lane compiler reads: the proofs of `lane-compiler/README.md` again, then `python sources.py write`
   (`sources.txt` is not in the patches: it says with which files those proofs were made). After 2: `coverage_check.py mutants` of `compilatore-v4`, about three hours.
4. Before patch 7: `opening.py` must pass. A file that is not in `proofs/paths.txt` is a new path: it needs a line, with its proof.

| Patch | Owner | Proof, and what it must say |
| --- | --- | --- |
| 1 contracts, readers, interpreters | translator thread (within R2) | with 2 and 3: `prove_circuits.py`: 0 wrong (it needs 7 in the tree) |
| 2 compiler | compiler thread | `rom_values.py TREE WORK 1` and `2`: 68 51 34 17, then 1 2 3 4 |
| 3 models | compiler thread, together with 2 | the same, and `stops.py`: 0 errors |
| 4 UVM | `g1-g2` | `uvm.py TREE WORK 1` and `2`: no errors |
| 5 core v4 and lane | `isa-v4`, `corsia-v4`, `core-v4`, `lane-compiler` | `lane.py`: no errors |
| 6 host | `runtime-host` | `host.py`: no errors; `tests/run_tests.py` of that folder, with the new test `images` |
| 7 translator, last | translator thread | all of them, `opening.py` too |

Circuits: `circuits/*.sv` (the first lines of each one say what is expected), `picorv32/pico_memory.sv`.
