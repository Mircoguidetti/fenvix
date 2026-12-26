# Getting ready to try the FPGA exchange on one real FPGA

One f2.6xlarge has one FPGA; the exchange needs at least two. Here: the commands that turn a synthesis into our FPGA image (AFI), the spending
limits for a run of about 20 hours, and the program that plays the other 1-7 FPGAs. Plan, results and limits, in Italian:
`docs/rtl-fpga/f2-exchange-prep/`. Contract of the exchange: `docs/rtl-fpga/scambio-pcim/SCAMBIO.md`.
Nothing here has run on AWS or on a real FPGA yet. The commands in `aws/` spend money or create things in an account: only Mirco runs them.

| File | What it is |
| --- | --- |
| `aws/storage.sh create\|delete` | the S3 bucket and the write-only IAM role that carry a synthesis off its machine |
| `aws/save_dcp.sh` | on the synthesis machine: `check` before the build, `save` after it |
| `aws/make_afi.sh`, `aws/delete_afi.sh` | makes the AFI and waits for it; deletes it |
| `aws/launch.sh`, `aws/on_machine.sh`, `aws/collect.sh` | a long run: turns the machine on with the brakes, runs the payload, brings the results back |
| `aws/limits.sh`, `aws/cost.py`, `aws/cost.awk` | the times, in one place; what they cost, in two ways |
| `host/peers.{h,c}` | the fake FPGAs: their registers, and their side of the rings |
| `host/mixed_platform.{h,c}` | `mx_open`/`mx_close`: `xs_open` for the real FPGA, one more huge page for each fake, one `struct fnxs_host` for all |
| `host/replay.{h,c}` | a recorded run played again around the real FPGA, as many times as one likes, every word compared |
| `bench/`, `tests/` | the benches (Verilator) and the tests; `tests/record_replay.py` makes a recording |
| `tests/programs.py` | the programs to be recorded: written by hand, and those with which core-v4 tries its own limits |
| `tests/circuit_faults.py` | 305 faults, the lists of the core and of the exchange and ours, put in the real circuit: does the replay see them? (on GitHub). `not_shown.txt`: those that no program shows |
| `tests/stuck.py` | every bit of every register of the real circuit held at 0, one at a time: which ones do the replays not notice? It writes them in `not_seen.txt` (on GitHub, 12 parts). `--check`: the tool itself, two minutes |
| `tests/moved.py`, `not_moved.txt` | superseded by the line above, and the list is known to be wrong: it counts part of the power-up as movement |
| `run_tests.py`, `run_faults.py` | every test, and one fault at a time in our files; results in `results/` (the wide run of GitHub is `results/circuit_faults.txt`) |

```
bash lab/rtl-fpga/installa.sh && source <its ambiente.sh>      # Verilator 5.054
export AWS_FPGA=<aws-fpga at commit c0671419> F2X_BUILD=<a folder outside the repository>
export FNX_AWSCLI=<a venv with awscli==1.46.3>                 # only for the tests of aws/; they never reach the network
python3 lab/rtl-fpga/f2-exchange-prep/run_tests.py             # --quick, or some groups: lint aws platform peers replay sweep
python3 lab/rtl-fpga/f2-exchange-prep/run_faults.py
```

A host program:
```c
struct mx_machine m;
struct mx_config c = {.participants = 8, .real = 3, .xs = {.machine_fpgas = 1}};
if (mx_open(&m, &c)) die(m.error);        /* the real FPGA is off, the rings are mapped */
/* reset the cores of the real FPGA here */
if (fnxs_turn_on(&m.host)) die("...");
struct recording rec; struct replay r;
if (recording_load(&rec, "run.fnxr", e, sizeof e) || replay_open(&r, &rec, &m.peers, &m.host, 3)) die("...");
/* board: how to load, start and check the cores (replay.h); `check` must also read the Vcycles counted (register 5 of the core). It stops at the first thing wrong. At least REPLAY_TRIALS (24) rounds: in each one another
   participant keeps its credits, another one is late, some lots come before the start or at the last moment, and some messages
   are wrong at first, so an FPGA that does not wait or does not check is seen. replay_rereads(&r) goes next to the result.
   What is seen depends on the program: do it with every program of tests/circuit_faults.py, made again for the shape of the
   circuit in the image (the loader takes no other), and with the real FPGA at every number. What is never tried is in tests/not_seen.txt and not_shown.txt.
   first_run 65527 and then 32759: the run number (16 bits) goes over its turn, and over its half, in the first rounds.
   A real run goes on until replay_positions(&r) > 1 << 24: the position in the rings (24 bits) has then gone all the way round */
if (replay_many(&r, &board, rounds, first_run, 5000000) != rounds) die(r.error);
replay_close(&r); recording_free(&rec); mx_close(&m);
```
