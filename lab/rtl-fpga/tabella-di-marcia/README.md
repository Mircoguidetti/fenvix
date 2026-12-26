# Roadmap: calendar and clock for 5.5x

Numbers behind `docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md`. All of them are estimates; nothing here is a new measurement.

**Dates redone on 26/12/2026:** the lane circuit has started (yes of Mirco on 26/12), the compiler with deadlines and lane is done, and the whole programs of lr10 give 6.1x at 250 MHz with the lane and 5.6x without. The dates hold only if the clock is at least 236 MHz with a full FPGA; between 227 and 236 they slip (see `mid_clock.py`).

`mid_clock.py` writes `works-mid-clock-yes-*.csv`: clock between 227 and 236 MHz, 20 of the 30 syntheses wait for the exchange measured on 8 FPGAs, yes to the 32 vCPU on 28/12 or on 02/01 (`calendar-mid-clock-yes-*.txt`, same two commands).

`works-no-lane.csv`: the lane is stopped after its first two days (`calendar-no-lane.txt`, same two commands); then 245 MHz are needed (margins: `slack-no-lane.txt`). `works-early-lane.csv` and `calendar-early-lane.txt` are the list of 25/12, kept as history. `slack.py LIST > slack.txt`: how late a work can be before the number (F2) or the product (P2) moves; way 2 is `sh slack-way2.sh LIST slack.txt`.

```
python3 -I calendar.py > calendar.txt                 # calendar, way 1
awk -F, -f calendar.awk works.csv                     # calendar, way 2: same starts and ends
python3 -I clock55.py > clock55.txt                   # times Verilator and clock for 5.5x, way 1
awk -f clock55.awk ../compilatore-v4/unfinished/part2/logs/batches-measure.txt > clock55-awk.txt   # way 2, new programs
```

`works-late-use.csv` is the same calendar with the 32 vCPU used only in stage 5: `python3 -I calendar.py works-late-use.csv > calendar-late-use.txt` (way 2: `awk -F, -f calendar.awk works-late-use.csv`). `quota32.py` and `quota32.awk`: cost of the early use, two ways.

`python3 -I uvm55.py > uvm55.txt` and `awk -f uvm55.awk`: speed seen by a customer with a UVM bench, two ways.

`campaign.py` and `campaign.awk`: confidence of the exam, days to fix and FPGA cost of the campaign on 150 work chips and the exam on 60, two ways (`campaign.txt`).
