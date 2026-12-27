# Core of the host program

A C library: it reads an ISA v4 program (V = 1), also with the fast lane (`isa` 5, with a third file, `NAME.fnxc.bin`), reads and writes registers and memories by name, recomputes the derived registers, takes
and restores snapshots, and runs the machine with a test bench. By itself it talks to no machine: underneath it needs a "backend"
(`include/fnx_backend.h`). Design and choices (in Italian): `docs/rtl-fpga/runtime-host/PROGETTO-runtime.md`. Results and durations:
`docs/rtl-fpga/runtime-host/RISULTATI-runtime.md`.

| What | Where |
| --- | --- |
| The interface for whoever uses it | `include/fnx_rt.h` |
| What it asks of whoever sits underneath | `include/fnx_backend.h` |
| The sources | `src/` |
| Fake machine, reference, tests, faults | `tests/` |

```
make                                         # build/libfnxrt.a, and the two libraries of the tests
python3 tests/run_tests.py                   # all the tests
python3 tests/run_tests.py --asan            # the same ones with AddressSanitizer and UBSan
python3 tests/run_tests.py bounds memory     # only these
python3 tests/faults.py                      # breaks one line at a time
```
Only `gcc`, `make` and `python3` are needed. The tests use `fase1/fnxir` (interpreter) and `fase2/compilatore/anticipa.py` from outside.

A short example:
```c
fnxrt *rt;
if (fnxrt_open(&rt, "chip", &backend) || fnxrt_load(rt)) { puts(fnxrt_error(rt)); fnxrt_close(rt); return 1; }
fnxrt_bench b = {.x = &mine, .inputs = give_inputs, .outputs = watch_outputs};
fnxrt_outcome o;
if (fnxrt_run(rt, 1000000, 0, &b, &o)) puts(fnxrt_error(rt));
uint32_t pc[2];
fnxrt_read(rt, fnxrt_find(rt, FNXRT_STATE, "cpu.pc"), 0, 1, pc);
fnxrt_close(rt);
```
