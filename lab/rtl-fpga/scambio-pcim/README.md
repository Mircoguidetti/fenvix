# scambio-pcim: the FPGAs exchange their lots by themselves, through the memory of the host

The documents are in Italian: the contract is `docs/rtl-fpga/scambio-pcim/SCAMBIO.md`, the design and the reviews are in `PROGETTO-scambio.md`,
the measurements in `RISULTATI-scambio.md`.

- `rtl/`: the module (`fnxs_exchange.sv`, with `fnxs_send.sv` and `fnxs_receive.sv`). `fnxs_crc.svh` is written by `make_crc.py`.
- `host/fnxs_host.h`: the host part, in C. It knows nothing about AWS: whoever uses it gives it three functions (write and read a register, wait).
- `bench/`: the fake host memory (delays, answers out of order, spoiled lines, checks of the AXI protocol) and the tests.
- `all_tests.py`: every test. `faults.py`: one fault at a time, to see whether the tests notice. `yosys_area.sh`: the area.

```
bash lab/rtl-fpga/installa.sh          # Verilator 5.054, without root; prints the folder of ambiente.sh
source <folder>/ambiente.sh
python3 lab/rtl-fpga/scambio-pcim/all_tests.py --quick       # a few minutes
python3 lab/rtl-fpga/scambio-pcim/all_tests.py               # everything
python3 lab/rtl-fpga/scambio-pcim/faults.py
```

**Verilator tests neither the real AWS shell nor the clock.** The latencies of the fake memory are those measured in phase 3a.
