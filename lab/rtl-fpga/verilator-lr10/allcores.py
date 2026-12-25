"""Reads the runs of the stage "allcores" (docs/rtl-fpga/verilator-lr10/PIANO-97-CORE.md, section 3). Written again in allcores.awk.

Usage: python3 -I allcores.py allcores.txt REFERENCE     REFERENCE: kHz of the line REFERENCE of choose.py
A = mt-mm_32, one core works; B = the program where every core works. Ratio of a pair = speed of B / speed of A.
allcores.txt: PLAN|configuration|threads|placement                                          (what the stage must measure)
              PAIR|number|configuration|threads|placement|A or B|kHz|seconds|ok, wrong or late|notes
"""
import statistics
import sys

PAIRS = 5
SAME = (0.97, 1.03)

rows = [x.rstrip('\n').split('|') for x in open(sys.argv[1])]
reference = float(sys.argv[2])
plan = [tuple(r[1:4]) for r in rows if r[0] == 'PLAN']
runs = [r for r in rows if r[0] == 'PAIR']
missing = [] if plan else ['everything']
speeds = [reference]
for k in plan:
    mine = [r for r in runs if tuple(r[2:5]) == k]
    name = '-'.join(k)
    if any(r[8] == 'wrong' for r in mine):
        print(f'CHECK|{name}|a run gave a wrong result: nothing of this build counts here, and if the number above is of this build it must be checked too')
        missing.append(name)
        continue
    good = {(r[1], r[5]): float(r[6]) for r in mine if r[8] == 'ok'}
    ratio = [good[p, 'B'] / good[p, 'A'] for p, x in good if x == 'A' and (p, 'B') in good]
    medians = []
    for x in 'AB':
        v = [s for (_, program), s in good.items() if program == x]
        medians.append(f'{statistics.median(v):.4f} kHz' if v else 'none')
        if len(v) >= 3:
            speeds.append(statistics.median(v))
    print(f'SPEED|{name}|one core works {medians[0]}|all cores work {medians[1]}')
    if ratio:
        middle = statistics.median(ratio)
        apart = max(ratio) - min(ratio)
        if len(ratio) < PAIRS:
            says = f'NO ANSWER: {len(ratio)} whole pairs of {PAIRS}'
        elif min(ratio) >= SAME[0] and max(ratio) <= SAME[1]:
            says = 'SAME'
        elif (min(ratio) > 1 or max(ratio) < 1) and abs(middle - 1) > apart:
            says = 'CHANGES'
        else:
            says = 'NOT DECIDED: the runs are too far apart'
        print(f'RATIO|{name}|{" ".join(f"{r:.3f}" for r in ratio)}|median {100 * (middle - 1):+.1f}%|{says}')
    if len(ratio) < PAIRS:
        missing.append(name)
print(f'REFERENCE|{max(speeds):.4f} kHz|the highest of the reference above and of the medians of both programs here|5.5x = {5.5 * max(speeds):.2f} kHz')
print(f'MISSING|{" ".join(missing)}' if missing else 'MISSING|nothing')
