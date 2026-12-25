"""The results of the test on lr10 (docs/rtl-fpga/multi-fpga/gstack/03-plan-eng-review-prova-lr10.md) from the logs of its jobs, and what its rules say.

    python table.py LOG...
"""
import collections
import json
import statistics
import sys

VERILATOR = 19.96                                           # kHz of lr10, the fastest of the runs measured (docs/rtl-fpga/speed-ideas)
CLOCKS = 250, 229.9                                         # MHz, estimates
FASTER = 1.05                                               # rule 1: the lane, against the best program without it


def results(logs):
    """-> {(split, seed): {torus: report}} with the lane, the same without; only the programs that computed the same as the chip"""
    lane, none = collections.defaultdict(dict), collections.defaultdict(dict)
    for name in logs:
        waiting = None
        with open(name, encoding='utf-8', errors='replace') as f:
            for line in f:
                if ' RESULT ' in line:
                    if waiting:
                        sys.exit(f'{name}: {waiting[:3]} was not compared with the chip')
                    split, seed, kind, torus, report = line.split(' RESULT ', 1)[1].split(' ', 4)
                    waiting = split, int(seed), torus, kind, json.loads(report)
                elif 'EQUAL to the interpreter' in line and waiting:
                    split, seed, torus, kind, report = waiting
                    (lane if kind == 'lane' else none)[split, seed][torus] = report
                    waiting = None
        if waiting:
            print(f'{name}: {waiting[:3]} was not compared with the chip, left out')
    return lane, none


def main():
    lane, none = results(sys.argv[1:])
    best = {}
    for kind, of in (('lane', lane), ('none', none)):
        for key, by_torus in of.items():
            torus = min(by_torus, key=lambda t: by_torus[t]['cycles'])
            best[kind, *key] = by_torus[torus]['cycles']
            for t, r in sorted(by_torus.items()):
                print(*key, kind, t, r['cycles'], 'cycles,', max(r['computation'].values()), 'of computation,', r['counts']['in_the_lane'], 'in the lane,',
                      ' '.join(f'{f * 1000 / (r["cycles"] * VERILATOR):.2f}x at {f} MHz' for f in CLOCKS))
    for split in sorted({s for _k, s, _n in best}):
        both = [n for _k, s, n in best if (_k, s) == ('lane', split) and ('none', split, n) in best]
        if both:
            gain = {n: best['none', split, n] / best['lane', split, n] for n in sorted(both)}
            middle = statistics.median(gain.values())
            print(split, 'the lane is faster by', {n: round(g, 3) for n, g in gain.items()}, f'median {middle:.3f}',
                  'passes' if len(gain) >= 3 and middle >= FASTER and min(gain.values()) > 1 else 'does not pass' if len(gain) >= 3 else 'not all the seeds yet')
        for kind in ('lane', 'none'):
            some = [c for (k, s, _n), c in best.items() if (k, s) == (kind, split)]
            if some:
                print(split, kind, 'median', statistics.median(some), 'shortest', min(some), 'of', len(some))


if __name__ == '__main__':
    main()
