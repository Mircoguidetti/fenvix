# The CL with the v4 core and the exchange between FPGAs

The circuit that goes in the F2: the exchange (`exchange-shell/`, `scambio-pcim/`) in the place of the test ring, and program and local memory of
every core in the URAMs. Since 25/12/2026 the cores have their own clock (`cl-v4-clock/`): here the crossing is off (`CROSSING=0`), so there is one clock and
every cycle is as before; the same programs with the two clocks run there. Plan and results, in Italian: `docs/rtl-fpga/cl-v4-exchange/`. **The circuit is not here any more:** since 24/12/2026 it is in
the real folders (`core-v4/rtl/`, `core-v4-shell/rtl/`, `docs/rtl-fpga/cl-v4-merge/`), and these tests read it there. Here are its tests, and frozen copies to compare it with.

| File | What it is |
| --- | --- |
| `sources.txt` | every file of the CL, in order, and every file that the tests use, with its sha256 |
| `make_rtl.py` | the list of the files for the tests. `--check`: none has changed since the hashes were written, and the files of the CL are those that go to AWS (`core-v4-shell/sorgenti.txt`). Without arguments, after a change made on purpose: writes the hashes again. It does not make any circuit any more |
| `frozen/` | copies that are **not** the circuit: see its README |
| `run_tests.py`, `run_faults.py` | the tests, and the faults that they must see. The long ones run on GitHub Actions: one machine for each line of `github/run.txt` |
| `space.py` | Yosys: block RAMs, URAMs, longest path against the core before the URAMs and the one of E2, the paths of the queue, signals driven twice in the top |
| `lint.sh` | the top on the ports of AWS, with no warning from our files |
| `XCL_RTL` | a folder: a file in it takes the place of the real one with the same name. It is how one fault at a time is tried |
| `bench/` | `cl_cores.py`, `cl_patches.py`, `cl_top.sv`: programs on 1 to 4 whole CLs. `core_alone.py`: the core, against the model and side by side with the two cores before it (`pair`: before the URAMs; `pair-e2`: before the queue went to LUTs). `bridge.py`, `reset_bench.cpp`: the bridge and register 0x30 |
| `results/` | last run of each |

New in the registers of the CL (OCL): **0x30**, bit 0 = 1 holds machine and cores in reset, the bridge and the exchange go on. The host writes 1, reads it
back, writes 0, reads it back, with the exchange off and `stopped`. **0x08**, bit 4: a request was lost in that reset.
