# Roadmap: calendar and clock for 5.5x

Numbers behind `docs/rtl-fpga/tabella-di-marcia/TABELLA-DI-MARCIA.md`. All of them are estimates; nothing here is a new measurement.

**The dates are suspended since 25/12/2026:** Verilator on lr10, measured by us, does 19.96 kHz and not 9.27, so the engine is at 3.2-3.4x on paper at 250 MHz. `works.csv` is the list of before: V1, A1, A2, GA, E3, EG, U1, U2 and LF are done too, SY is suspended, and the new road to 5.5x is not in it. `clock55` and `uvm55` use 19.96.

```
python3 -I calendar.py > calendar.txt                 # calendar, way 1
awk -F, -f calendar.awk works.csv                     # calendar, way 2: same starts and ends
python3 -I clock55.py > clock55.txt                   # times Verilator and clock for 5.5x, way 1
awk -f clock55.awk ../compilatore-v4/unfinished/part2/logs/batches-measure.txt > clock55-awk.txt   # way 2, new programs
```

`works-late-use.csv` is the same calendar with the 32 vCPU used only in stage 5: `python3 -I calendar.py works-late-use.csv > calendar-late-use.txt` (way 2: `awk -F, -f calendar.awk works-late-use.csv`). `quota32.py` and `quota32.awk`: cost of the early use, two ways.

`python3 -I uvm55.py > uvm55.txt` and `awk -f uvm55.awk`: speed seen by a customer with a UVM bench, two ways.

`campaign.py` and `campaign.awk`: confidence of the exam, days to fix and FPGA cost of the campaign on 150 work chips and the exam on 60, two ways (`campaign.txt`).
