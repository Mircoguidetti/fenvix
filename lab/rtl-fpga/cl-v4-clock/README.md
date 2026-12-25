# The CL with the clock of the cores apart

The bridge and the cores run on a clock chosen when the circuit is built (170 to 250 MHz, given to `lancia.sh` as `FNX_MHZ`), the exchange and the ports of
the shell on the fixed 250 MHz. Plan and results, in Italian: `docs/rtl-fpga/cl-v4-clock/`. **The circuit is not here any more:** since 25/12/2026 it is in
`core-v4-shell/rtl/` and its AWS commands in `core-v4-shell/aws/`; these tests read it there.

| File | What it is |
| --- | --- |
| `../core-v4-shell/rtl/fnxk_cross.sv` | the only modules in which a signal goes from one clock to another: register, Gray pointer, queue |
| `../core-v4-shell/rtl/fnxk_crossing.sv`, `fnxk_control.sv`, `fnxk_flush.sv` | everything that crosses; start, stop and lost clock; register 0x30 empties the queues |
| `../core-v4-shell/rtl/fnxk_clock.sv`, `fnxk_clock_cfg.vh` | the MMCM, and its numbers |
| `../core-v4-shell/aws/make_clock.py` | `--mhz F`: the numbers of the MMCM, in the header the top reads and in the constraints Vivado reads. `--crossing 0`: one clock, only for the tests |
| `../core-v4-shell/aws/check_crossings.tcl`, `kit_clock.py` | the check that stops Vivado if the constraints are not there; the program that puts both in the scripts of the AWS kit. Tried by `prova_clock.py` there |
| `make_rtl.py`, `frozen/` | the list of the files for the tests; bridge and top as they were before, to compare them with the crossing off |
| `aws/try_constraints.py`, `fake_vivado.tcl`, `fake_build.tcl` | the constraints and their check on the netlist of Yosys; the commands of Vivado that run the real scripts of the kit |
| `run_tests.py`, `run_faults.py` | the tests, and the faults that they must see. The long ones run on GitHub Actions: one machine for each line of `github/run.txt` |
| `measure_crossing.py`, `space.py`, `measure_forms.py` | what the crossing costs: time, LUTs; the exchange at 250 MHz or on the clock of the cores |
| `bench/clock_cores.py`, `xilinx_models.sv` | the programs of `cl-v4-exchange` on 1 to 4 whole CLs with two clocks |
| `bench/control_sweep.*` | the clock lost at every cycle around a reset of the shell |
| `bench/crossing_alone.*`, `fifo_alone.*`, `start_pcis.*`, `bridge_tests.py` | crossing, queue, starts with PCIS writes under way, bridge |
| `bench/crossings.py` | the list of every wire that goes from one clock to the other, from the netlist |
| `bench/top_wires.py` | every port around the crossing goes where it must, from the netlist |
| `results/` | last run of each |

New register (OCL): **0x34**, read only: bit 0 the cores have their clock and are up, bit 1 the clock was lost while the cores were up (until the next reset of the shell),
bits 31-16 the frequency in tenths of MHz; 0 without the crossing. After a reset of the shell, or a new image, the host waits for
bit 0: 100 us, up to 400 if the generator has to be started again; after 1 ms without it the clock is not there. With
the clock lost every other register of the bridge reads `0xBAADC1DF`, the registers of the exchange (0x200-0x3FF) go on, and the PCIS answers with an
error, which **the shell of AWS does not pass on to the host**: reads give all ones and a DMA says that all is well. So the host reads 0x34 after a DMA,
and before it uses the data: only `bit 0 = 1, bit 1 = 0` makes them good (but see `Not covered`, below).

**When 0x34 says that the clock was lost** the results of the run are to be thrown away. The host turns the exchange off, waits until its registers say it has
stopped (they still answer), and loads the image again: only a reset of the shell brings the cores back, and the host has no command for it on F2.

Register 0x30 (reset of the cores): the host writes 1 and reads 0x30 back, writes 0 and reads it back, as today. The bridge answers the first reading only
when the queues of the exchange are empty and open again. 0x34 and the registers of the exchange do not wait.

Not covered: a clock that stops while the MMCM says `locked` and the cores are up. The MMCM drops `locked` when its input goes (UG572), so it takes a
broken MMCM; the requests under way would then wait for ever.
