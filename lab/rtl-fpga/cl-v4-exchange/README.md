# The CL with the v4 core and the exchange between FPGAs

The circuit that goes in the F2: the exchange (`exchange-shell/`, `scambio-pcim/`) in the place of the test ring, and program and local memory of
every core in the URAMs. Plan and results, in Italian: `docs/rtl-fpga/cl-v4-exchange/`. The files of the other folders are used as they are.

| File | What it is |
| --- | --- |
| `make_rtl.py` | writes the generated files of `rtl/` with a list of exact changes, which is also what has to be carried back. `--check`: nothing has changed, here or in the files of the others |
| `sources.txt` | every file of the CL, in order, and every file of the others that the tests use, with its sha256 |
| `rtl/fnx4_per_cl.sv` | the machine without the ring (written by hand) |
| `rtl/fnx4_cl.sv`, `fnx_cl_f2.sv`, `fnx4_core.sv` | generated: bridge, top, core |
| `run_tests.py`, `run_faults.py` | the tests, and the faults that they must see. The long ones run on GitHub Actions: one machine for each line of `github/run.txt` |
| `space.py` | Yosys: block RAMs, URAMs, longest path, signals driven twice in the top |
| `lint.sh` | the top on the ports of AWS, with no warning from our files |
| `bench/` | `cl_cores.py`, `cl_patches.py`, `cl_top.sv`: programs on 1 to 4 whole CLs. `core_alone.py`: the core. `bridge.py`, `reset_bench.cpp`: the bridge and register 0x30 |
| `results/` | last run of each |

New in the registers of the CL (OCL): **0x30**, bit 0 = 1 holds machine and cores in reset, the bridge and the exchange go on. The host writes 1, reads it
back, writes 0, reads it back, with the exchange off and `stopped`. **0x08**, bit 4: a request was lost in that reset.
