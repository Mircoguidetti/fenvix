"""Reads the paid measurement of 25/12/2026 (results/aws-c8a-2026-12-25.txt): what the number is worth, where the double of the paper comes from,
and what our estimated engine does against it. Measures nothing. Second way, written apart: read_c8a.awk (same lines).

What is counted: speed of the chip alone (lr10, 97 cores), Verilator on one c8a.16xlarge against the ESTIMATED engine on 8 FPGAs, 324 cores each.
Usage: python3 read_c8a.py
"""
import pathlib
import statistics

HERE = pathlib.Path(__file__).resolve().parent
PAPER_IX3, PAPER_AE4 = 9.27, 6.27                 # kHz, Parendi table 3, lr10: 28 threads on Xeon 6348, 32 threads on EPYC 9554 (reported)
GOAL = 5.5
CLOCKS = (210, 229.9, 250)
# engine cycles for one chip cycle, 324 cores for each FPGA: lavori-lanciabili/synthesis_speed.txt (ESTIMATED)
ENGINE = [x.split('|') for x in open(HERE.parent / 'lavori-lanciabili/synthesis_speed.txt') if x.startswith('speed|324|')]
rows = [x.rstrip('\n').split('|') for x in open(HERE / 'results/aws-c8a-2026-12-25.txt')]
runs = [(r[2], r[3], int(r[4]), r[5], float(r[6]), r[8], float(r[9].split('max=')[1])) for r in rows if r[1] == 'RUN']
pairs = [(r[4], r[7], float(r[8]), r[10], float(r[11].split('max=')[1])) for r in rows if r[1:3] == ['ALLCORES', 'PAIR']]
assert len(rows) == 114 and all(x[5] == 'ok' for x in runs) and all(x[3] == 'ok' for x in pairs)


def median(stage, conf, threads=64, place='auto'):
    return statistics.median(x[4] for x in runs if x[:4] == (stage, conf, threads, place))


def pair(program):
    return statistics.median(x[2] for x in pairs if x[1] == program)


number, usual, every = median('final', 'guide-gcc'), pair('A'), pair('B')
reference = max(number, usual, every, *(median('options', c) for c in ('paper', 'guide-gcc', 'thread-pgo', 'full-pgo')))
same = [x[4] for x in runs if x[1] == 'guide-gcc'] + [x[2] for x in pairs if x[1] == 'A']
print(f'runs|{len(runs) + len(pairs)} all right')
print(f'number|{number:.4f}|reference {reference:.4f}|{GOAL}x = {GOAL * reference:.2f} kHz')
print(f'same build and program|{len(same)} runs|{min(same):.4f} to {max(same):.4f}|{100 * (max(same) / min(same) - 1):.1f}% apart')
print(f'fastest single run of the whole measurement|{max(max(x[4] for x in runs), max(x[2] for x in pairs)):.4f}')
top = max(max(x[6] for x in runs), max(x[4] for x in pairs))
print(f'fastest 50,000 cycles of the whole measurement|{top:.4f}|{100 * (top / reference - 1):+.1f}% over the reference')
for c in ('paper', 'guide-gcc', 'thread-pgo', 'full-pgo'):
    v = [x[4] for x in runs if x[:2] == ('options', c)]
    print(f'option|{c}|median {statistics.median(v):.4f}|best {max(v):.4f}|{100 * (statistics.median(v) / median("select", "guide") - 1):+.1f}% over guide')
best = {n: max(x[4] for x in runs if x[0] == 'scan' and x[2] == n) for n in sorted({x[2] for x in runs if x[0] == 'scan'})}
for n, v in best.items():
    print(f'threads|{n}|{v:.4f}|{v / n:.3f} a thread')
later = [('selection runs against the scan', median('select', 'guide') / best[64]), ('g++ instead of clang', median('options', 'guide-gcc') / median('select', 'guide')),
         ('last runs against the option runs', reference / median('options', 'guide-gcc'))]
# the paper takes the best of 2 to 32 threads: 32 here; its 28 threads are the same number as in the paper, but our run is suspect
for start in (24, 28, 32):
    total = 1
    for name, x in [(f'{start} threads here, one run, against the paper (another processor, version, options)', best[start] / PAPER_IX3),
                    (f'from {start} to 64 threads', best[64] / best[start])] + later:
        total *= x
        print(f'step from {start}|{name}|x{x:.3f}')
    assert abs(total - reference / PAPER_IX3) < 1e-9
print(f'step|all together|x{total:.3f}')
print(f'options|guide (clang) against paper (g++ -Os), 64 threads|x{median("select", "guide") / median("options", "paper"):.3f}|guide-gcc against paper x{median("options", "guide-gcc") / median("options", "paper"):.3f}')
print(f'against the other processor of the paper, 32 threads|x{best[32] / PAPER_AE4:.2f}')
AGAINST = (('reference', reference), ('options of the paper, 64 threads', median('options', 'paper')), ('32 threads', best[32]), ('28 threads', best[28]))
for name, v in AGAINST:
    print(f'goal|{name}|{v:.4f} kHz|{GOAL}x = {GOAL * v:.1f} kHz|cycles allowed at 250 MHz {250e3 / (GOAL * v):.0f}')
for _, _, longer, road, cycles, *_ in ENGINE:
    c = int(cycles.split()[0])
    for mhz in CLOCKS:
        print(f'engine|{longer}|{road}|{mhz:.1f} MHz|{mhz * 1000 / c:.1f} kHz|' + '|'.join(f'{mhz * 1000 / c / v:.2f}x' for _, v in AGAINST))
    print(f'clock|{longer}|{road}|{c} cycles|{GOAL * reference * c / 1000:.0f} MHz for {GOAL}x')
L = dict(x.strip().split('=', 1) for f in ('limits.sh', 'prices.txt') for x in open(HERE / 'aws' / f) if '=' in x and x[0] != '#')
hour = (float(L['c8a.16xlarge']) + int(L['DISK_GB']) * .08 / 730 + .005) / 1.0855 * 1.22
# times reported by CloudShell and pasted by Mirco, not in the 114 lines: on from 09:45:16 (folder of the launch), run started 09:45:42, over after
# 55 min; found already off by the collection pasted at 11:12:39
for name, minutes in (('at least', 56), ('at most', 87.4)):
    print(f'cost|{name}|{minutes:.1f} min|{minutes / 60 * hour:.2f} EUR with VAT')
