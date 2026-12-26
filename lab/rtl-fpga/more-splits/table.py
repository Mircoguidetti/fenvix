"""The results of the partitions of lr10 from the logs of their jobs, and what the rules written before say (docs/rtl-fpga/more-splits/PIANO.md §2).
A program counts only if it computed the same as the chip (`../multi-fpga/github/table.py`, which reads the logs).

    python table.py LOG...          the measurements of `words-1` made before (../multi-fpga/github/results/run2-86c3a8fd2.txt) are always there
"""
import importlib.util
import os
import statistics
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
GITHUB = os.path.join(os.path.dirname(HERE), 'multi-fpga', 'github')
spec = importlib.util.spec_from_file_location('multi_table', os.path.join(GITHUB, 'table.py'))
old = importlib.util.module_from_spec(spec)
spec.loader.exec_module(old)
BEFORE, REFERENCE = os.path.join(GITHUB, 'results', 'run2-86c3a8fd2.txt'), 'words-1-0.03'
CHOICE, CONFIRM, LIMIT = (1, 2, 3), (4, 5, 6), 1.02


def gain(of, split, seeds, kind='lane'):
    """median of the ratios seed by seed, cycles of the reference / cycles of `split`; None if one is missing"""
    pairs = [(old.best(of, REFERENCE, n, kind), old.best(of, split, n, kind)) for n in seeds]
    return statistics.median(a / b for a, b in pairs) if all(a and b for a, b in pairs) else None


def print_control(before, now):
    """rule 2: the reference made again has to give the numbers of before, at every exchange; without it no rule is read"""
    seen, different = set(), False
    for exchange, of in sorted(now.items()):
        for (split, seed, kind), by_torus in sorted(of.items()):
            for torus, again in by_torus.items() if split == REFERENCE else ():
                r = before[exchange].get(('words-1', seed, kind), {}).get(torus)
                if r:
                    same = all(again[k] == r[k] for k in ('cycles', 'computation', 'counts', 'exchange_bound', 'deadlines'))
                    different |= not same
                    seen.add(exchange)
                    print(f'control {REFERENCE} {seed} {kind} {torus} exchange {exchange}: before {r["cycles"]}, now {again["cycles"]},', 'the same program numbers' if same else 'DIFFERENT')
    if different:
        sys.exit('the control is DIFFERENT: the measurements made before cannot be compared, no rule is read')
    if seen != set(now):
        sys.exit(f'the control is missing at exchange {sorted(set(now) - seen)}: no rule is read')


def main():
    before, now = old.results([BEFORE]), old.results(sys.argv[1:])
    print_control(before, now)                                          # rule 2, at both exchanges, before anything is read
    for exchange, of in sorted(now.items()):
        print(f'--- exchange {exchange}' + ('' if exchange == old.EXCHANGE else f': beside, the rules are read at {old.EXCHANGE}'))
        for (split, seed, kind), by_torus in before[exchange].items():
            if split == 'words-1':
                for torus, r in by_torus.items():
                    of[REFERENCE, seed, kind].setdefault(torus, r)
        for (split, seed, kind), by_torus in sorted(of.items()):
            for torus, r in sorted(by_torus.items()):
                loads = list(r['computation'].values())
                print(split, seed, kind, torus, r['cycles'], 'cycles; computation', *loads, f'mean {statistics.mean(loads):.0f}, slowest {max(loads)}, the exchange adds {r["cycles"] - max(loads)}; words between the FPGAs {r["words_between_fpgas"]}; exchange at most',
                      r['exchange_bound'], *(f'{f * 1000 / (r["cycles"] * old.VERILATOR):.2f}x at {f} MHz' for f in old.CLOCKS), f'compiler {r["compiler"]}')
        gains = {}
        for split in sorted({s for s, _n, _k in of}):
            for kind in 'lane', 'none':
                for seeds in CHOICE, CONFIRM:
                    some = [old.best(of, split, n, kind) for n in seeds]
                    if all(some):
                        g = gain(of, split, seeds, kind)
                        print(split, kind, 'seeds', seeds, some, 'median', statistics.median(some), f'gain on {REFERENCE} {g:.4f}' if g else '')
                        if kind == 'lane' and seeds == CHOICE and split != REFERENCE:
                            gains[split] = statistics.median(some), -g
        if exchange != old.EXCHANGE or not gains:
            continue
        waiting = {s: [n for n in CHOICE if not old.best(of, s, n, 'lane')] for s in sorted({s for s, _n, k in of if k == 'lane'})}
        for split, seeds in waiting.items():
            if seeds:
                print(f'{split}: seeds {seeds} with the lane are missing, it is NOT in the choice')
        chosen = min(gains, key=gains.get)
        first, second = -gains[chosen][1], gain(of, chosen, CONFIRM)
        print(f'the shortest of {len(gains)} on seeds {CHOICE} with the lane: {chosen}, gain {first:.4f}, on seeds {CONFIRM}', f'{second:.4f}' if second else 'not yet;',
              'not enough' if first < LIMIT or second and second < LIMIT else 'passes' if second else 'to be confirmed', f'(limit {LIMIT})')


if __name__ == '__main__':
    main()
