# speed-ideas: free tests behind docs/rtl-fpga/speed-ideas/IDEE.md (25/12/2026)

Nothing of the compiler, of the engine or of other folders is changed. Everything heavy stays outside the repository, in `/tmp/lr10p`.

| File | What it does |
| --- | --- |
| `weighted_split.py` | runs compiler v4 as it is, with another seed of the split (`SPLIT_SEED`) and, if asked, with the split among the FPGAs weighted on 16-bit words instead of operations (four small replacements in `dividi_fpga.py`, in memory only); `SPLIT_WEIGHT=ops` is the control, `SPLIT_SEED` another seed of KaHyPar |
| `run.sh` | lr10, 8 FPGAs of 324 cores, compiler at the pinned commit `2041ae2c`; latency, seeds and exchange on the command line |
| `read_reports.py`, `read_reports.jq`, `read_reports.awk` | the reports of the compiler, one line per FPGA; second way from the report with another tool, third way from the logs |
| `make_results.sh` | every printed file of `results/` made again in both ways; stops at the first difference |
| `no_bell.py`, `no_bell.awk`, `numbers.csv` | the exchange without the read of the bell |
| `balance_gain.py`, `balance_gain.awk`, `lane_numbers.csv` | estimate of the balanced split with the lane |
| `compare.py`, `compare.jq` | two reports side by side: differences, percentages, last sends of every seed |
| `late_send.py`, `late_send.awk` | the weak second hint behind idea 3 |
| `bound_gap.py` | distance of the lane schedules from their bound (second way: the jq line in `make_results.sh`) |
| `check_numbers.py`, `cited.csv` | every number of the sheet is in a printed result or in `cited.csv` with its file |
| `speed.py`, `speed.awk` | cycles to times Verilator |
| `results/` | logs and reports of the compilations, the weighted split (`split-words.json.xz`, sha256 of the json `bfb3fb4a…`), the printed lines of every calculation |

## From nothing
```
bash ../installa.sh; source /home/claude/strumenti/ambiente.sh
python3 -m venv /home/claude/strumenti/venv-o8 && /home/claude/strumenti/venv-o8/bin/pip install --only-binary :all: kahypar==1.3.7 numpy==2.2.6
git clone https://github.com/epfl-vlsc/parendi-paperspace-demo /home/claude/ext/demo && git -C /home/claude/ext/demo checkout 46cb8a77c078a2ff19369894f2f8b80c55cd0037
bash ../lr10-program/convert.sh BigRocket10x10CoreMeshConfig /tmp/lr10p/10x10               # chip.fnx, sha256 219896a3...
SPLIT_WEIGHT=ops   bash run.sh /tmp/lr10p/10x10/chip.fnx /tmp/lr10p/si/ops-L14 14 "1"            # control: 2862, as lr10-program/results/lr10-compile.txt
SPLIT_WEIGHT=words bash run.sh /tmp/lr10p/10x10/chip.fnx /tmp/lr10p/si/words-L14 14 "1"
SPLIT_WEIGHT=ops   bash run.sh /tmp/lr10p/10x10/chip.fnx /tmp/lr10p/si/ops-L5 5 "1 2 3" 1919             # control with 5 stages
SPLIT_WEIGHT=words bash run.sh /tmp/lr10p/10x10/chip.fnx /tmp/lr10p/si/words-L5 5 "1 2 3" 1919
SPLIT_WEIGHT=words bash run.sh /tmp/lr10p/10x10/chip.fnx /tmp/lr10p/si/words-L5-X1386 5 "1 2 3" 1386
SPLIT_SEED=2 SPLIT_WEIGHT=words bash run.sh /tmp/lr10p/10x10/chip.fnx /tmp/lr10p/si/words-L5-split2 5 "1" 1919   # another split, one seed
SPLIT_SEED=2 SPLIT_WEIGHT=ops   bash run.sh /tmp/lr10p/10x10/chip.fnx /tmp/lr10p/si/ops-L5-split2 5 "1" 1919
cp /tmp/lr10p/si/*.log /tmp/lr10p/si/*.rapporto.json results/ && bash make_results.sh
```
Do not edit `run.sh` while it runs: bash reads it as it goes. That is how the log of `ops-L5` was lost (its last command ran again from the middle of a line and emptied the log); the report of that run is whole.
Each compilation takes 27 to 55 minutes on 4 cores and peaks at 11 GB.

The logs of `ops-L14`, `words-L14`, `words-L5` and `words-L5-X1386` were made before `SPLIT_SEED` was added to `weighted_split.py`: their first line does not name the seed of the split. Without `SPLIT_SEED` the replacement is the identity (`seme=1`), so those runs are the same.
