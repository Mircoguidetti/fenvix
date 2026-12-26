"""What the rule written before the runs says (docs/rtl-fpga/rich-instructions/PIANO.md §2), from the logs of `measure.py` and of `longest_path.py`.

    python table.py results/longest-path.txt LOG...
"""
import json
import os
import re
import statistics
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TODAY = os.path.join(HERE, '..', 'multi-fpga', 'github', 'results', 'run2-86c3a8fd2.txt')
SEEDS, EXCHANGE = (1, 2, 3), 1919
PLACE = {'lane': ('words-1', '18x17'), 'none': ('words-1', '18x18')}
WIRE = 1                                                    # of the three values of the wire: 0.3 ns


def cycles_today():
    out = {}
    with open(TODAY, encoding='utf-8') as f:
        for m in re.finditer(r'RESULT (\S+) (\d+) (lane|none) (\S+) (\{.*\})', f.read()):
            split, seed, kind, torus, report = m.groups()
            report = json.loads(report)
            if (split, torus) == PLACE[kind] and report['exchange'] == EXCHANGE:
                out[kind, int(seed)] = report['cycles']
    return out


def cycles_new(logs):
    """{(lane or none, plain or rich or rich-cores, seed): report}"""
    out = {}
    for name in logs:
        with open(name, encoding='utf-8') as f:
            for line in f:
                m = re.match(r'RESULT (\S+) (\S+) (\d+) (.*)', line)
                if not m:
                    continue
                if m[4].startswith('refused'):              # the seed is missing: see main
                    print(f'{name}: {line[:300].strip()}')
                    continue
                r = json.loads(m[4])
                if r['exchange'] != EXCHANGE or r['L'] != 5:
                    continue
                key = 'lane' if r['lane'] else 'none', m[1], int(m[3])
                if key in out and out[key]['cycles'] != r['cycles']:
                    sys.exit(f'{key}: two different results')
                if m[2] != PLACE[key[0]][1]:
                    sys.exit(f'{key}: torus {m[2]}')
                out[key] = r
    return out


def clock_lost(name):
    """{(lane or none, program, reading): how much of the clock is lost}. `rich-cores` leaves the lane as it is. `sheet`: today is the circuit as it is; `strict`: today with its ALU in the best place"""
    path = {}
    with open(name, encoding='utf-8') as f:
        for line in f:
            p = [x.strip() for x in line.split('|')]
            if p[0] in ('core', 'lane'):
                path.setdefault((p[0], p[1]), []).append(float(p[3].split('/')[WIRE]))
    out = {}
    core, lane = min(path['core', 'field step']), min(path['lane', 'field step'])
    for kind, program, what, new in (('lane', 'rich', ('core', 'lane'), max(core, lane)), ('lane', 'rich-cores', ('core', 'lane'), max(core, path['lane', 'today'][0])), ('none', 'rich', ('core',), core)):
        for reading, choose in (('sheet', lambda x: x[0]), ('strict', min)):        # the first line of each circuit is the one of today
            out[kind, program, reading] = max(0, 1 - max(choose(path[w, 'today']) for w in what) / new)
    return out


def verdict(x):
    return 'propose the whole work' if x >= .08 else 'reserve' if x >= .04 else 'close'


def main():
    today, new, lost = cycles_today(), cycles_new(sys.argv[2:]), clock_lost(sys.argv[1])
    proven = set()                                          # with the instructions of today the instrument has to give the cycles of today
    for (kind, what, seed), r in sorted(new.items()):
        if what == 'plain':
            if r['cycles'] != today[kind, seed]:
                sys.exit(f'{kind} seed {seed}: {r["cycles"]} cycles with the instructions of today, the compiler gave {today[kind, seed]}: the instrument is wrong')
            proven.add(kind)
            print(f'instrument: {kind} seed {seed}: {r["cycles"]} cycles, the compiler gave {today[kind, seed]}')
    for kind in 'lane', 'none':
        for what in ('rich', 'rich-cores') if kind == 'lane' else ('rich',):
            have = [s for s in SEEDS if (kind, what, s) in new]
            fewer = {s: 1 - new[kind, what, s]['cycles'] / today[kind, s] for s in have}
            print(f'{kind} {what}: ' + ', '.join(f'seed {s}: {today[kind, s]} -> {new[kind, what, s]["cycles"]} ({-100 * fewer[s]:+.1f} %)' for s in have))
            if len(have) < len(SEEDS):
                print('   a seed is missing: the rule is not read')
                continue
            if kind not in proven:
                print('   no run with the instructions of today: the instrument is not proven, the rule is not read')
                continue
            for reading in 'sheet', 'strict':
                k = lost[kind, what, reading]
                x = statistics.median(fewer.values()) - k
                print(f'   {reading}: median {100 * statistics.median(fewer.values()):.1f} % - clock {100 * k:.1f} % = {100 * x:.1f} %: {verdict(x)}' + ('   <- decides' if (kind, what, reading) == ('lane', 'rich', 'sheet') else ''))

    # what a better compiler gives without a new circuit is not a merit of the new instructions: the rule does not look at this, the sheet writes it beside
    have = [s for s in SEEDS if ('lane', 'joined', s) in new]
    for s in have:
        print(f'lane joined seed {s}: {today["lane", s]} -> {new["lane", "joined", s]["cycles"]} ({100 * (new["lane", "joined", s]["cycles"] / today["lane", s] - 1):+.1f} %) with the instructions of today')
    for what in 'rich', 'rich-cores':
        if len(have) == len(SEEDS) and all(('lane', what, s) in new for s in SEEDS):
            less = [1 - new['lane', what, s]['cycles'] / new['lane', 'joined', s]['cycles'] for s in SEEDS]
            print(f'lane {what} against joined: ' + ', '.join(f'{-100 * x:+.1f} %' for x in less) + f', median {-100 * statistics.median(less):+.1f} %')


if __name__ == '__main__':
    main()
