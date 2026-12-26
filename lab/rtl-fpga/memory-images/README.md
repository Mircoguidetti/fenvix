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
    $P -I prove_circuits.py /tmp/tree /tmp/work --no-batches      # B, D: the circuits of ../circuits; that compiler is from before the batches
    $P -I pico_reference.py /tmp/tree /tmp/pico           # C, D: PicoRV32 with its memory inside
    $P -I pico_compiled.py /tmp/tree /tmp/pico 1          #       and with 2 instead of 1
    $P -I same.py /tmp/tree /tmp/base /tmp/same           # G: without images nothing changes
    $P -I opening.py /tmp/tree /tmp/base /tmp/work        # F, H: the opening proof (it also runs uvm.py, lane.py, host.py, stops.py, rom_values.py)
    $P -I host_faults.py /tmp/tree /tmp/base              # the faults of runtime-host, on the changed lines
    $P -I prefixes.py /tmp/base /tmp/work /tmp/stages     # I: every stage of the graft, with only the first patches
    $P -I faults.py /tmp/tree /tmp/base /tmp/work /tmp/pico       # E: one fault at a time. Since the graft of big-memories five of its lines are only in the real files: /tmp/tree made with --at, as below

Each program says at its top what it does and exits with 1 if something is wrong.

## The changes carried to the files of today
`patches/` stays as it is: it is made for the commits above, and `build_tree.py` without `--at` needs it. `ported/` has the same seven changes made again on the
common branch: 1, 2 and 3 at 73e28dc2 (graft A, with ISA.md in 1 and no more in 6); 4, 5, 6 and `host-v4.patch` at 35f024ff (graft B). `host-v4.patch` is what `lab/rtl-fpga/host-v4`
needs together with 5 and 6: its loader refuses a program with images and says so, its tests know of `loadable`. Only 7 is still to be grafted. Only 2 is really different: there it is written
again by hand. If those files have changed when the graft is made, they are carried once more, from a tree with the changes in it:
`build_tree.py --write TREE --patches ported`.

    PATCHES=$PWD/ported APPLY="7" STEPS="0 7" bash ../lavori-lanciabili/graft_check.sh SCRATCH      # the branches still running: COMMON, HOST, BRANCHES of the day

## How a graft is proved
The translator on the common branch is not the one that patch 7 opens. So a proof that starts from Verilog stops in the same way before and after, the compilers are
never reached, and everything looks equal. Until patch 7 is grafted the proofs run on two copies that have the front of 30076969 in them, never in the commit of
the graft; WORK is the folder of `prove_circuits.py`, `uvm.py`, `lane.py` and `stops.py` on the whole tree (`build_tree.py` without `--at`).

    $P -I build_tree.py /tmp/before --at COMMIT --front --base          # the common branch just before the graft
    $P -I build_tree.py /tmp/after --at GRAFTED --front --only 7        # the graft, and patch 7 so that the images arrive
    $P -I build_tree.py /tmp/stage --at GRAFTED --front --base          # the graft as it is
    make -C .../lab/rtl-fpga/runtime-host in each of them
    $P -I proofs/prove_circuits.py /tmp/after /tmp/circuits             # the only one that sees a mistake in the compiler carried by hand
    $P -I proofs/rom_values.py /tmp/after /tmp/circuits 1               #       and with 2
    $P -I proofs/stops.py /tmp/after /tmp/before /tmp/work --graft 3
    $P -I proofs/same.py /tmp/after /tmp/before /tmp/same               # it stops if in one of the compilers no circuit gets to the end
    $P -I proofs/prefixes.py /tmp/before /tmp/work /tmp/stages --tree 3=/tmp/stage
    $P -I proofs/faults.py /tmp/after /tmp/before /tmp/work /tmp/pico --graft 3

## When a patch is grafted
1. `build_tree.py FOLDER --at COMMIT`, with the last commit of the branch: if a patch does not fit any more it stops and says where. `--only 1,2,3` puts on only
   some of them (always the first ones), `--patches ported` takes the others.
2. The owner applies the patch with `git apply`, runs the proofs of the table below on the result, and the tests that the folder already has.
3. After patches 1, 2, 3 and 5, which change files that the lane compiler reads: the proofs of `lane-compiler/README.md` again, then `python sources.py write`
   (`sources.txt` is not in the patches: it says with which files those proofs were made). After 2: `coverage_check.py mutants` of `compilatore-v4`, about three hours,
   or only the lines that the graft changes, half an hour: `proofs/changed_mutants.py TREE BEFORE`, two folders.
4. After patches 3 and 5 the tests of `cl-v4-exchange` do not start any more: they keep the hashes of four files of `fase3/modello` and of five of 5 (and of
   `contratti/CL.md`, in 6). On the grafted tree the whole `github/run.txt` of that folder again, with `python make_rtl.py` before it to take the new files, then
   the same command in the graft itself: never before the tests have passed. Who works on that circuit at that moment goes first.
5. Before patch 7: `opening.py` must pass. A file that is not in `proofs/paths.txt` is a new path: it needs a line, with its proof. The tree of today needs the lines of `ported/paths.txt` too:
   `opening.py --more ported/paths.txt`; at the graft of patch 7 they move to `proofs/paths.txt`. New files keep coming: `--scan` alone takes a few seconds, on a
   tree made with `build_tree.py FOLDER --at COMMIT --front --only 7 --patches ported`.

| Patch | Owner | Proof, and what it must say |
| --- | --- | --- |
| 1 contracts, readers, interpreters | translator thread (within R2) | with 2 and 3: `prove_circuits.py`: 0 wrong (it needs 7 in the tree) |
| 2 compiler | compiler thread | `rom_values.py TREE WORK 1` and `2`: 68 51 34 17, then 1 2 3 4, through the compiler of today and the two of before (`phase2`, `phase3`) |
| 3 models | compiler thread, together with 2 | the same, and `stops.py`: 0 errors |
| 4 UVM | `g1-g2` | `uvm.py TREE WORK 1` and `2`: no errors |
| 5 core v4 and lane | `isa-v4`, `corsia-v4`, `core-v4`, `lane-compiler` | `lane.py`: no errors |
| 6 host | `runtime-host` | `host.py`: no errors; `tests/run_tests.py` of that folder, with the new test `images` |
| 7 translator, last | translator thread | all of them, `opening.py` too |

Circuits: `circuits/*.sv` (the first lines of each one say what is expected), `picorv32/pico_memory.sv`.
