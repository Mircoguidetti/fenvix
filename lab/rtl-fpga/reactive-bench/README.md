# Test benches that answer at every cycle

Study of public UVM and cocotb benches: how many drivers depend on the outputs of the previous cycle, whether packets are enough, and how fast lr10 would run with such a bench. Results: `docs/rtl-fpga/reactive-bench/RISULTATI.md`. Rules of the votes: `PIANO.md`, same folder.

| File | What it is |
| --- | --- |
| `repos.csv` | the 17 repositories, with the commit (cocotb itself has no driver to count) |
| `list_uvm.py`, `list_uvm_components.py`, `list_cocotb.py`, `list_cocotb_through.py` | list every candidate class; they parse the files, never run them |
| `drivers.csv` | 204 drivers, votes A, B, C, `reads_back`, and the line where the vote starts from |
| `discarded.csv` | the other 1,011 classes, with the reason |
| `rereads/` | three blind readings of 24 drivers each, and the votes as they were before each |
| `speed.csv` | output of `speed.py` |

```
# clones: one folder per repository, named owner__name, at the commit of repos.csv
python3 check.py CLONES                            # files, lines, rules, totals (25 s)
awk -F';' -f check.awk drivers.csv                 # totals again
python3 sample.py compare rereads/reread-3.csv rereads/votes-before-reread-3.csv
python3 check_sheet.py                             # the numbers written in RISULTATI.md
python3 speed.py | diff - speed.csv
awk -f speed.awk ../multi-fpga/github/results/run2-86c3a8fd2.txt | diff - speed.csv
```
