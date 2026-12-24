# The FPGA-to-FPGA exchange behind the AWS F2 shell

What is needed to use `scambio-pcim/` (the exchange over PCIM) in a CL and from a host program, whatever the core is: the v4 one or the
alternative ("road B"). Plan, results and limits, in Italian: `docs/rtl-fpga/exchange-shell/`. Contract: `docs/rtl-fpga/scambio-pcim/SCAMBIO.md`.
Nothing here has run on a real F2 yet.

| File | What it is |
| --- | --- |
| `rtl/exchange_shell.sv` | the module to put in the CL: `fnxs_exchange`, its registers on the OCL, its AXI on the PCIM ports |
| `rtl/exchange_ocl_tap.sv` | sits on the OCL in front of the CL: 0x200-0x3FF to the exchange, the rest goes through unchanged |
| `rtl/exchange_skid.sv` | the register slice, one per PCIM channel |
| `host/exchange_platform.{h,c}` | finds the FPGAs, turns them all off, maps the rings, turns the bus masters on, fills in `struct fnxs_host` |
| `host/prepare_machine.sh` | once per boot, as root: huge pages and hugetlbfs |
| `run_tests.py`, `run_faults.py` | every test, and one fault at a time in our files; results in `results/` |
| `tests/huge_pages.sh` | the test on real huge pages; runs only in `.github/workflows/exchange-shell.yml` |
| `tests/patches.py` | how the benches of `scambio-pcim` are copied and changed at build time; the originals are never written |

```
bash lab/rtl-fpga/installa.sh && source <its ambiente.sh>      # Verilator 5.054
bash lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh                    # cl_ports.vh and the CL template
export AWS_FPGA=<aws-fpga at commit c0671419> XS_BUILD=<a folder outside the repository>
python3 lab/rtl-fpga/exchange-shell/run_tests.py               # --quick: a tenth of the cases
python3 lab/rtl-fpga/exchange-shell/run_faults.py
```

A host program:
```c
struct xs_machine m;
struct xs_config c = {.fpgas = 8, .machine_fpgas = 8};
if (xs_open(&m, &c)) die(m.error);        /* every FPGA is off, the rings are mapped */
/* reset every core here: that bit belongs to the CL */
if (fnxs_turn_on(&m.host)) die("...");    /* then load the cores, then fnxs_send, fnxs_receive, ... */
xs_close(&m);
```
Call `xs_open` before reserving a lot of memory: the AWS call that maps the rings locks in RAM everything the program has.
Link with `libfpga_mgmt` of the AWS SDK; run as root. To load an AFI again: `xs_close` before, `xs_open` after.
