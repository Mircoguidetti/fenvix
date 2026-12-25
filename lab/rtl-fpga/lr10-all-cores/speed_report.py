"""The rule of PIANO.md, section 3, on the runs of speed.sh. Usage: python3 -I speed_report.py RUNS.txt THREADS

ratio of a pair = speed of B (all the cores work) / speed of A (mt-mm_32, one core works).
spread = fastest / slowest run of the same program - 1, the larger of the two programs.
CHANGES if the median ratio is more than 10% away from 1 and more than the spread, or if every ratio is more than 10% away on the same side.
"""
import statistics
import sys

runs = {}
with open(sys.argv[1], encoding='ascii') as h:
    for x in (line.split() for line in h if line.startswith('RUN ')):
        if (int(x[1]), x[2]) in runs:
            sys.exit('a run is there twice')
        runs[int(x[1]), x[2]] = float(x[3])
pairs = sorted({p for p, _x in runs})
if len(pairs) < 3 or any((p, x) not in runs for p in pairs for x in 'AB'):
    sys.exit('fewer than 3 whole pairs')
ratio = [runs[p, 'B'] / runs[p, 'A'] for p in pairs]
spread = max(max(v) / min(v) - 1 for v in ([runs[p, x] for p in pairs] for x in 'AB'))
middle = statistics.median(ratio)
changes = abs(middle - 1) > max(0.10, spread) or all(r > 1.10 for r in ratio) or all(r < 0.90 for r in ratio)
print(f'THREADS {sys.argv[2]}: ratios B/A {" ".join(f"{r:.3f}" for r in ratio)}; median {middle:.3f}; spread of equal runs {spread:.1%}; '
      f'median kHz A {statistics.median(runs[p, "A"] for p in pairs):.4f}, B {statistics.median(runs[p, "B"] for p in pairs):.4f}: '
      f'{"CHANGES more than the threshold" if changes else "no change above the threshold"}')
