"""Idea 1, ESTIMATE with the lane: the cycle of the machine if the fullest FPGA had fewer instructions. No schedule with the lane was made on
the new split: it is an extrapolation between two bounds read in the files of corsia-lr10 (lane_numbers.csv, lr10 without memory).
  HIGH bound: the cycle follows the instructions per core (over the eight FPGAs it is 1.21-1.28 cycles per instruction per core).
  LOW bound: the cycle moves by ELASTICITY x the change of the load, as when FPGA 6 goes from 315 to 420 cores (ELASTIC_* below).
Change of the load: MEASURED today on lr10 with memory, the fullest FPGA from mean x 1.068 to mean x 1.028 (results/reports.txt); and a
perfect split (mean x 1.068 to 1.000).
Usage: python3 balance_gain.py lane_numbers.csv OLD_SPREAD:NEW_SPREAD [...]
"""
import csv
import sys

rows = [(int(r['nodes']), int(r['cycle'])) for r in csv.DictReader(open(sys.argv[1]))]
CORES = 315
ELASTIC_NODES, ELASTIC_CORES, ELASTIC_CYCLE = 552618, 420, 1933   # corsia-lr10/risultati/p6-k420-N4-s1.json
ratio = [c / (n / CORES) for n, c in rows]
mean = sum(n for n, _c in rows) / len(rows)
today = max(c for _n, c in rows)
slow = max(rows, key=lambda r: r[1])
elasticity = (ELASTIC_CYCLE / slow[1] - 1) / ((ELASTIC_NODES / ELASTIC_CORES) / (slow[0] / CORES) - 1)
print(f'today {today}; fullest FPGA {max(n for n, _c in rows)} = mean x {max(n for n, _c in rows) / mean:.3f}; cycles per instruction per core {min(ratio):.3f}-{max(ratio):.3f}; elasticity {elasticity:.2f}')
for pair in sys.argv[2:]:
    old, new = map(float, pair.split(':'))
    change = new / old - 1
    print(f'fullest from mean x {old:.3f} to {new:.3f}|load {100 * change:+.1f} %|cycle {today * (1 + elasticity * change):.0f} to {today * (1 + change):.0f} '
          f'({100 * elasticity * change:+.1f} to {100 * change:+.1f} %)|2272 becomes {2272 * (1 + elasticity * change):.0f} to {2272 * (1 + change):.0f}')
