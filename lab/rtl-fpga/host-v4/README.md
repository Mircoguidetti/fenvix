# host-v4: the backend of the host program for the v4 core

The core of the host program (`../runtime-host`) knows names, snapshots, deposits and benches; this folder knows the machine: it checks an
ISA v4 program (V = 1), also with the fast lane (`isa` 5), builds the words that load it, finds the alternating places, runs it with batches and credits, on 1-8 FPGAs.
Plan and choices: `docs/rtl-fpga/host-v4/PIANO.md`; results: `RISULTATI.md` there. Contract: `docs/rtl-fpga/isa-v4/ISA-v4.md`, and for the lane `docs/rtl-fpga/corsia-v4/CORSIA-v4.md`: its tests are in `../host-lane`. Exchange: `docs/rtl-fpga/scambio-pcim/SCAMBIO.md`.

| File | What |
| --- | --- |
| `include/fnx_v4.h` | to open: a port in, the functions for `fnxrt_open` out |
| `include/fnx_port.h` | what is asked of whoever carries the words to the machines |
| `include/fnx_v4_map.h` | the register map, the only place with these numbers |
| `src/isa.c`, `isa_table.h` | instructions; the table is made by `make_isa_table.py` from `docs/rtl-fpga/isa-v4/isa-v4.csv` and from the table of the lane |
| `src/check.c` | the static rules of the contract: a program that breaks them is refused |
| `src/flight.c` | with `isa` 5, the rules between an instruction and those before it (K5, K9, K10) |
| `src/image.c` | tables and words, the same as `core-v4/modello/carica4.py`, and with the lane as `lane-circuit/loader5.py`, bit for bit |
| `src/places.c` | where a word of a register is at cycle k, and in which mailboxes |
| `src/run.c` | start, inputs, outputs, credits, stop, timeouts |
| `src/backend.c` | the functions of `runtime-host/include/fnx_backend.h` |
| `src/cl.c`, `src/aws.c`, `include/fnx_cl.h` | the port towards the real CL: BAR0, DMA, rings, reset |
| `machines/model.cpp` | test machine: the C++ model of the core behind the port, with journeys at random and things that go wrong |
| `machines/cl.cpp`, `tests/circuit.py` | test machine: the whole CL in Verilator under `cl.c` and `aws.c` as they are |
| `tests/chip.py` | names, reference and actions for the random sequences |
| `tests/filled.py` | programs with images and with memories in pieces, for the other tests |
| `tests/big.py`, `tests/circuits/` | a memory of 131,072 x 76 bits with an image, from the SystemVerilog to the model of the core, against Verilator |

## Tests

    make                                        # build/tests.so, build/tests-asan.so
    python3 src/make_isa_table.py --check
    python3 tests/loader.py                     # test 1: ours against the Python loader
    python3 tests/runs.py                       # test 2: random sequences on the C++ model of the core, 1-3 FPGAs
    python3 tests/cl.py                         # test 3: random sequences on the whole CL, only from the ports of the shell
    python3 tests/cl.py --often lost_access     # ... three actions in ten with an access that the shell ends by itself; also dead_state, dead_load, bad_loads, late_words, lost_clock
    python3 tests/cl.py --trouble 8             # ... of the things that go wrong in a run, only this one (TROUBLES)
    python3 tests/cl.py --openings 1            # ... an access lost, and a silence of 4 ms, at every point from the opening to the first run (8: one point in 8)
    python3 tests/reset.py                      # test 4: the reset with the exchange full
    python3 tests/pico.py                       # test 5: PicoRV32, its whole firmware on the model
    python3 tests/pico.py --cl                  # ... and a piece of it on the whole CL
    python3 tests/map.py                        # test 6: every number of fnx_v4_map.h tried on the circuit
    python3 tests/map.py --change               # ... and changed one at a time: the tests must see it
    python3 tests/filled.py words               # test 8: images and memories in pieces, with the lane: the words (without it: loader.py)
    python3 tests/filled.py runs                # ... random sequences on the model, as runs.py; runs5 with the lane, runs8 on 4-8 FPGAs; cl and cl5 on the whole CL, as cl.py
    python3 tests/big.py TREE WORK              # ... a memory cut in 20 banks, equal to Verilator from cycle 0, on 1 and 2 FPGAs; TREE: ../memory-images/build_tree.py
    python3 tests/same5.py OLD_TREE             # ... programs with the lane and without images: the words of the library of another tree (isa 4: ../host-lane/same.py)
    python3 tests/credits.py                    # what waiting for the credits costs
    python3 tests/faults.py                     # test 7: errors put in a copy of our sources, one at a time: all must be seen

The long ones run on free machines of GitHub, one for each line of `github/run.txt`, when that file changes (`.github/workflows/host-v4.yml`).
With the sanitizers: `FNXRT_LIB=$PWD/build/tests-asan.so LD_PRELOAD="$(gcc -print-file-name=libasan.so) $(gcc -print-file-name=libubsan.so)"
PYTHONMALLOC=malloc ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1 python3 tests/loader.py --programs 3 --broken 600`.
The tests on the CL need `AWS_FPGA` (sdk/userspace of aws-fpga at c0671419) and the sources of the shell (`fase3/f2/prendi_aws_cl.sh`).
The circuit is the one of this checkout; if it has the two clocks of `cl-v4-clock`, so has the bench. `HOST_V4_CIRCUIT` is the `lab/rtl-fpga` of another
checkout: the circuit of E2, with one clock, is the one of commit b1b6b9a1.
`HOST_V4_SOURCES` is another folder with our `src/` and `include/`, for the faults.
For `runs.py` also `HOST_V4_MODEL=$PWD/build/model-asan.so`. Before `pico.py`: `source /home/claude/strumenti/ambiente.sh` (`installa.sh`).
Nothing is written in the folders of the others: what the tests build goes to `/tmp/host-v4` (`HOST_V4_BUILD`).

## Memories filled from files, and bigger than a core
Programs with first contents for their memories (`isa` 104, and 105 with the lane: ISA §8.1) and with memories cut in pieces (`pezzi`, ISA §6) are loaded; the Python
loaders still refuse both. Of an image the library reads the words and nothing else: a document with a missing or odd `format`, `lsb`, `start`, `end` or `sha256`, or with
a key that nobody knows, is loaded, and the Python model refuses it. First the words of the program, with every memory at 0, then the images, then the derived registers computed again: the last two are done by
`../runtime-host`, with the functions that read and write a memory by name. Results: `docs/rtl-fpga/host-memories/RISULTATI.md`.

## Where our loader is stricter than the Python one
- With `voli` = 2 it says at once that it only handles one Vcycle in flight.
- The names of `condizioni` must be a list of texts; the width of an input goes from 1 to 2^24 bits (rules of `../runtime-host`).
- An output that is always the same (a constant) must fit in its width.
- A register and a memory cannot have the same name, a register is at least 1 bit wide, numbers must be written as integers and go up to 2^40
  (over that `Q`, `L` and `vcpl` are "wrong" for us, "not suitable" for Python).
- The instructions of a core can be as many as the machine says (register 20, `P`); in Python the limit is always 4,096.
- It also writes the words of the collection and delivery steps that the machine does not use, at 0.
