# Carrying the exchange back into the real circuit

E2 proved the CL with the v4 core and the exchange in a folder of its own. Now that circuit is in the real folders. Plan and results, in Italian:
`docs/rtl-fpga/cl-v4-merge/`. The tests of the circuit are in `../cl-v4-exchange/`.

| File | What it does |
| --- | --- |
| `same_as_e2.py` | the four files of the real folders are those that E2 proved, comments aside. `--at COMMIT`: as they were at that commit |
| `fault_in_real_file.py` | puts a fault in a real file, in a copy of the repository: every test that reads that file must see it, each one alone |
| `memory_mask_check.py` | which cores have a memory: the mask of the compiler written a second time, and the URAMs counted in the circuit that Vivado would read |
| `space_large.py` | K1: LUTs, block RAMs and URAMs with 256, 266, 306 and 324 cores, counted in two ways; `--stages 5` for the core with 5 stages |
| `results/` | last run of `fault_in_real_file.py`, `memory_mask_check.py` and `space_large.py` |
