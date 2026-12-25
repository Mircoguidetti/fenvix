# Second short run on one f2.6xlarge with the public FPGA image of AWS

The measures of December 21 again, to see whether they repeat on another day, and four things that run did not do: the fast barrier with 8 threads, the
`aws` command on the machine, the huge pages with the programs of the fake FPGAs built there, and the alarm of AWS that really terminates the machine.
Plan, results and limits, in Italian: `docs/rtl-fpga/f2-short-run/`. Nothing here has run on AWS yet. `launch.sh` spends money: only Mirco runs it.

| File | What it is |
| --- | --- |
| `aws/launch.sh` | turns the machine on, with its brakes, and waits for the start. Without `FNX_SPENDO=si` it prints the cost and stops |
| `aws/on_machine.sh` | runs on the machine: the old measures, then the new things, each with its own time limit |
| `aws/collect.sh`, `aws/judge.py` | save the results, fire the alarm, judge it, terminate what is still on. To be run again as often as one likes |
| `aws/files.txt`, `aws/limits.sh` | the files the machine downloads (each with its sha256); all the times |
| `aws/cost.py`, `aws/cost.awk` | what it costs, in two ways |
| `compare.py`, `compare.awk` | the 37 numbers against those of December 21, in two ways; `expected.txt`: what may change, written before the run |
| `tests/` | a fake AWS behind the real AWS CLI, a fake machine with the real measuring program on a simulated FPGA, one fault at a time in our files |
| `results/` | what the tests printed |

`misura.c`, `barriera.c`, `prepare_machine.sh` and the fake FPGAs are not copied: the machine downloads them from their folders, at the same commit.

```
bash lab/rtl-fpga/installa.sh && source <its ambiente.sh>      # Verilator 5.054
export AWS_FPGA=<aws-fpga at commit c0671419, SDK built>  FNX_AWSCLI=<a venv with awscli==1.46.3>
export MISURA_FINTA=<what lab/rtl-fpga/fase3a/banco/costruisci.sh prints>
python3 lab/rtl-fpga/f2-short-run/tests/run_tests.py --sweep    # about 3 minutes on 4 CPUs; a name runs one test
python3 lab/rtl-fpga/f2-short-run/tests/run_faults.py           # about 13 minutes; numbers (0-19) run a part
python3 lab/rtl-fpga/f2-short-run/compare.py <lines printed by collect.sh> [kHz of Verilator]
```
