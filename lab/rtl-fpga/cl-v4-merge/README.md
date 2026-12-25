# Carrying the exchange back into the real circuit

E2 proved the CL with the v4 core and the exchange in a folder of its own. Now that circuit is in the real folders. Plan and results, in Italian:
`docs/rtl-fpga/cl-v4-merge/`. The tests of the circuit are in `../cl-v4-exchange/`.

| File | What it does |
| --- | --- |
| `same_as_e2.py` | the four files of the real folders are those that E2 proved, comments aside. `--at COMMIT`: as they were at that commit |
| `fault_in_real_file.py` | puts a fault in a real file, in a copy of the repository: every test that reads that file must see it, each one alone |
| `results/` | last run of `fault_in_real_file.py` |
