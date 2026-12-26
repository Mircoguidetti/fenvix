# host-lane: the host program with the fast lane

Tests of what `runtime-host` and `host-v4` do with a program of `isa` 5 (`docs/rtl-fpga/corsia-v4/CORSIA-v4.md`) and with a machine that has the lane. The code is in
those two folders; here there are only programs and tests. Plan and results: `docs/rtl-fpga/host-lane/`.

| File | What |
| --- | --- |
| `programs5.py` | where the programs come from, their three files, and the Python loader that says what is right (`lane-circuit/loader5.py`) |
| `same.py` | proof 2: without the lane, the same words in the same order as the library of the starting commit |
| `words.py` | proof 1: the words in C against those in Python; programs broken on purpose, by rule and at random |
| `chip5.py` | programs and reference for the random sequences of `host-v4/tests` |
| `runs5.py` | proof 3: those sequences on `host-v4/machines/model.cpp` with the lane |
| `cl_lane.py` | proof 4: those sequences on the whole CL in Verilator with the lane on, only from the ports of the shell |
| `lr10.py` | proof 6: a program as big as lr10 on 8 FPGAs through the C host program; the chip and its programs stay outside the repository |
| `faults.py` | proof 7: errors put on purpose, at least one for each rule and each write |

    source /home/claude/strumenti/ambiente.sh; P=/home/claude/strumenti/venv/bin/python3        # with kahypar==1.3.7 and numpy==2.2.6
    make -C ../runtime-host; make -C ../host-v4
    $P words.py; $P runs5.py; $P faults.py; $P same.py OLD_TREE       # OLD_TREE: a checkout of the starting commit, with both libraries built
    AWS_FPGA=... AWS_FPGA_CL=... $P cl_lane.py                                                  # as for `host-v4/tests/cl.py`
    $P ../host-v4/tests/map.py --groups lane                                                    # proof 5: the numbers of the map; with --change --only V4_R_LANE ...
    $P lr10.py NAME WORDS.hex --cycles 10000                                                    # NAME: what `multi-fpga/compile_multi.py --lane` has written

With the sanitizers: `FNXRT_LIB` and `LD_PRELOAD` as in `../host-v4/README.md`.
