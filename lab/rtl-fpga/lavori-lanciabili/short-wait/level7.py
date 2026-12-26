"""The 7-stage run stopped after 38 of 48 attempts (no memory left): its numbers from the log. Usage: level7.py results/L7.log"""
import re
import sys

plain, early = {}, {}
for line in open(sys.argv[1], encoding='utf-8'):
    m = re.match(r'  FPGA (\d) seme (\d) passi \d: VCPL (\d+), ultimo XSEND (\d+)', line)
    if m:
        p, seed, cycle, last = map(int, m.groups())
        e = re.search(r'early XSENDs: period (\d+)', line)
        (early if e else plain).setdefault(p, []).append((int(e[1]), cycle, last, seed) if e else (cycle, last, seed))
best = [min(early[p]) for p in range(8)]
print('attempts per FPGA', [len(early[p]) for p in range(8)])
print('exchange 1919: period', max(b[0] for b in best), 'cycle', max(b[1] for b in best), 'last send', max(b[2] for b in best), '  per FPGA', best)
print('X = 0: cycle', max(min(plain[p])[0] for p in range(8)), '  per FPGA', [min(plain[p])[0] for p in range(8)])
