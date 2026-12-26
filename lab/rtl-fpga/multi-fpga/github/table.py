"""The results of the test on lr10 from the logs of its jobs, and what the rules written before it say
(docs/rtl-fpga/multi-fpga/gstack/03-plan-eng-review-prova-lr10.md). A program counts only if it computed the same as the chip.

    python table.py LOG...
"""
import collections
import json
import re
import statistics
import sys

VERILATOR = 19.96                                           # kHz of lr10 (docs/rtl-fpga/verilator-lr10/RISULTATI-MISURA.md)
CLOCKS = 250, 229.9                                         # MHz, estimates
TORUSES = {'lane': {'18x17'}, 'none': {'18x18', '22x15'}}   # what lr10.sh makes for each seed: without one of them the best is not known
CHOICE, CONFIRM = (1, 2, 3), (4, 5, 6)                      # seeds
SPLITS = 'ops-1', 'words-1', 'ops-2', 'words-2'             # the first is the one of the compiler
EXCHANGE = 1919                                             # the rules are read with this one; with the others, what they would say
LANE, SPLIT = 1.05, 1.03                                    # rule 1: the lane against the best without; rule 2: the split chosen against the one of the compiler
RESULT = re.compile(r'(?:^|\s)RESULT (\S+) (\d+) (lane|none) (\S+) (\{.*\})\s*$')


def results(logs):
    """-> {exchange: {(split, seed, kind): {torus: report}}}"""
    out = collections.defaultdict(lambda: collections.defaultdict(dict))
    for name in logs:
        waiting = compiler = None
        with open(name, encoding='utf-8', errors='replace') as f:
            for line in f:
                sha = re.search(r'^(?:\S+Z )?([0-9a-f]{40})\s*$', line)              # what `git log -1` of the checkout says
                found = RESULT.search(line)
                if sha:
                    compiler = sha[1][:9]
                elif 'RESULT ' in line and not found:
                    sys.exit(f'{name}: a result that cannot be read: {line[:200]}')
                elif found:
                    if waiting:
                        sys.exit(f'{name}: {waiting} was not compared with the chip')
                    split, seed, kind, torus = found.groups()[:4]
                    report = dict(json.loads(found[5]), compiler=compiler)
                    waiting, done = (split, int(seed), kind, torus), out[report['exchange']]
                elif 'EQUAL to the interpreter' in line and waiting:
                    if waiting[3] in done[waiting[:3]]:
                        sys.exit(f'{name}: {waiting} is there twice')
                    done[waiting[:3]][waiting[3]], waiting = report, None
        if waiting:
            print(f'{name}: {waiting} was not compared with the chip, left out')
    return out


def best(of, split, seed, kind):
    """cycles of the shortest program; None when one is missing"""
    by_torus = of.get((split, seed, kind), {})
    return min(r['cycles'] for r in by_torus.values()) if set(by_torus) == TORUSES[kind] else None


def rule(what, before, after, seeds, limit, in_all):
    """`before`, `after`: cycles for a seed. Is it faster by `limit` as the median of the seeds, and in all of them if `in_all`?"""
    gain = {n: before(n) / after(n) for n in seeds if before(n) and after(n)}
    text = ' '.join(f'{n}: {g:.3f}' for n, g in gain.items())
    if len(gain) < len(seeds):
        return print(f'{what}: seeds {text or "none"}; not all of {seeds} yet')
    middle = statistics.median(gain.values())
    print(f'{what}: seeds {text}; median {middle:.3f}, {"passes" if middle >= limit and (not in_all or min(gain.values()) > 1) else "does not pass"}')


def main():
    out = results(sys.argv[1:])
    if not any(out.values()):
        sys.exit('no result in these logs')
    for exchange, of in sorted(out.items()):
        print(f'--- exchange {exchange}' + ('' if exchange == EXCHANGE else f': beside, the rules are read at {EXCHANGE}'))
        tell(of)


def tell(of):
    for key, by_torus in sorted(of.items()):
        for torus, r in sorted(by_torus.items()):
            print(*key, torus, r['cycles'], 'cycles,', max(r['computation'].values()), 'of computation,', r['counts']['in_the_lane'], 'in the lane, exchange', r['exchange_tolerated'], 'tolerated and at most', r['exchange_bound'], 'in the circuit' + (' (MORE THAN ASKED FOR)' if r['exchange_bound'] > r['exchange'] else '') + '; compiler', r['compiler'],
                  *(f'{f * 1000 / (r["cycles"] * VERILATOR):.2f}x at {f} MHz' for f in CLOCKS))
    splits = sorted({s for s, _n, _k in of})
    for s in splits:
        for kind in TORUSES:
            for seeds in (CHOICE, CONFIRM):
                some = [best(of, s, n, kind) for n in seeds]
                if all(some):
                    print(s, kind, 'seeds', seeds, 'median', statistics.median(some), 'shortest', min(some))
    for s in splits:
        rule(f'the lane, {s}' + ('' if s == SPLITS[0] else ' (beside, rule 1 looks only at ops-1)'), lambda n: best(of, s, n, 'none'), lambda n: best(of, s, n, 'lane'), CHOICE, LANE, True)
    medians = {s: statistics.median(x) for s in SPLITS if all(x := [best(of, s, n, 'lane') for n in CHOICE])}
    if len(medians) < len(SPLITS):
        print('the split: no choice yet, on seeds', CHOICE, 'with the lane there are only', medians)
    else:
        chosen = min(medians, key=lambda s: (medians[s], s != SPLITS[0]))
        print('the split chosen on seeds', CHOICE, 'with the lane:', chosen, medians)
        if chosen != SPLITS[0]:
            rule(f'{chosen} against {SPLITS[0]}', lambda n: best(of, SPLITS[0], n, 'lane'), lambda n: best(of, chosen, n, 'lane'), CONFIRM, SPLIT, False)
    compilers = {r['compiler'] for x in of.values() for r in x.values()}
    if len(compilers) > 1:
        print('MORE THAN ONE COMPILER:', *sorted(map(str, compilers)))


if __name__ == '__main__':
    main()
