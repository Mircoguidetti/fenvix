# Roadmap: calendar and clock for 5.5x

Numbers behind `docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md`. All of them are estimates; nothing here is a new measurement.

**Dates redone on 25/12/2026, evening:** Verilator on lr10, measured by us, does 19.96 kHz; the engine is at 3.5x on paper at 250 MHz and the new road (allowed delays, 5 stages, lane) at 5.6x. `works.csv` has that road and the works closed so far. The dates hold only if Mirco says yes to the lane circuit and the clock gets to 250 MHz.

`works-early-lane.csv`: the lane circuit starts right after the trial on three divisions (`calendar-early-lane.txt`, same two commands). `slack.py LIST > slack.txt`: how late a work can be before the number (F2) or the product (P2) moves; way 2 is `sh slack-way2.sh LIST slack.txt`.

```
python3 -I calendar.py > calendar.txt                 # calendar, way 1
awk -F, -f calendar.awk works.csv                     # calendar, way 2: same starts and ends
python3 -I clock55.py > clock55.txt                   # times Verilator and clock for 5.5x, way 1
awk -f clock55.awk ../compilatore-v4/unfinished/part2/logs/batches-measure.txt > clock55-awk.txt   # way 2, new programs
```

`works-late-use.csv` is the same calendar with the 32 vCPU used only in stage 5: `python3 -I calendar.py works-late-use.csv > calendar-late-use.txt` (way 2: `awk -F, -f calendar.awk works-late-use.csv`). `quota32.py` and `quota32.awk`: cost of the early use, two ways.

`python3 -I uvm55.py > uvm55.txt` and `awk -f uvm55.awk`: speed seen by a customer with a UVM bench, two ways.

`campaign.py` and `campaign.awk`: confidence of the exam, days to fix and FPGA cost of the campaign on 150 work chips and the exam on 60, two ways (`campaign.txt`).
