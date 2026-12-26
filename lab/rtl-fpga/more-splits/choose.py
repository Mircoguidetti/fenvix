"""Which partitions of the pool are worth a compilation (docs/rtl-fpga/more-splits/PIANO.md §1).

    python choose.py COST.pkl FOLDER [LOG...]       COST.pkl: `pool.py prepare cost`; FOLDER: partitions of `pool.py split`, with every one compiled among them;
                                                    LOG: of the jobs of lr10.sh, beside the four partitions compiled before

With the lane, the cycles of computation of an FPGA hardly depend on the seed. They are fitted here on the FPGAs of the partitions compiled (median of their
seeds): one line on the instructions, or one on the instructions inside and outside the processors of the chip. The FPGAs with less than FEW instructions
inside the processors are left out of the last line: they do not follow it, and what they take is not estimated. `left out` is the error on a
partition that the line has not seen. The pool is then printed from the shortest slowest FPGA.
"""
import collections
import gc
import glob
import json
import os
import pickle
import re
import statistics
import sys

import numpy as np

import pool

GITHUB = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'multi-fpga', 'github', 'results', 'run2-86c3a8fd2.txt')
KNOWN = 'ops-1', 'words-1', 'ops-2', 'words-2'
FEW = 300                                                               # thousands; 12 processors, the even share, are 436


def measured(logs):
    """{partition: median cycles of computation of its 8 FPGAs, with the lane}"""
    of = collections.defaultdict(list)
    for name in [GITHUB, *logs]:
        with open(name, encoding='utf-8', errors='replace') as f:
            for line in f:
                found = re.search(r'(?:^|\s)RESULT (\S+) \d+ lane \S+ (\{.*\})\s*$', line)
                if found and (report := json.loads(found[2]))['exchange'] == 1919:
                    of[found[1] + '-0.03' if found[1] in KNOWN else found[1]].append(list(report['computation'].values()))
    return {s: [statistics.median(c) for c in zip(*x)] for s, x in of.items()}


def loads(name, sinks, weights, inside):
    """thousands of instructions of each FPGA, (inside, outside) the processors; an operation used by several vertices is shared between them"""
    with open(name, encoding='utf-8') as f:
        where = json.load(f)['blocco_pozzo']
    assert [x[:2] for x in where] == [list(x[:2]) for x in sinks], name
    block = {v: b for (_t, _i, v), (_t2, _i2, b) in zip(sinks, where)}
    out = np.zeros((pool.F, 2))
    for v, b in block.items():
        out[b, 0 if inside[v] else 1] += weights[v] / 1000
    return out


def fit(what, X, Y, group):
    A = np.c_[np.ones(len(Y)), X]
    line = np.linalg.lstsq(A, Y, rcond=None)[0]
    out = [Y[group == g] - A[group == g] @ np.linalg.lstsq(A[group != g], Y[group != g], rcond=None)[0] for g in set(group)]
    print(f'{what}: cycles =', ' + '.join(f'{v:.3f}' for v in line), f'... on {len(Y)} FPGAs, error {np.std(Y - A @ line):.1f} cycles, left out {np.sqrt(np.mean(np.concatenate(out) ** 2)):.1f}')
    return line


def main():
    gc.disable()
    with open(sys.argv[1], 'rb') as f:
        kind, _ini, small = pickle.load(f)
        rest = pickle.load(f)
    assert kind == 'cost'
    weights, inside = small[6], pool.in_tile(rest['sinks'], rest['vertices'])
    of = {os.path.basename(n)[:-5]: loads(n, rest['sinks'], weights, inside) for n in glob.glob(os.path.join(sys.argv[2], '*.json')) if not n.endswith('.loads.json')}
    known = measured(sys.argv[3:])
    X, Y, group = np.vstack([of[s] for s in known]), np.concatenate(list(known.values())), np.arange(len(known) * pool.F) // pool.F
    fit('instructions', X.sum(1), Y, group)
    fit('instructions inside, outside', X, Y, group)
    many = X[:, 0] >= FEW
    line = fit(f'the same, with at least {FEW}000 inside', X[many], Y[many], group[many])
    share = np.array([sum(w for w, i in zip(weights, inside) if i), sum(w for w, i in zip(weights, inside) if not i)]) / 1000 / pool.F
    print(f'an FPGA with an eighth of both, {share[0]:.0f}000 and {share[1]:.0f}000: {line[0] + share @ line[1:]:.0f} cycles')
    guess = {s: line[0] + x @ line[1:] for s, x in of.items()}
    for s in sorted(guess, key=lambda s: (of[s][:, 0].min() < FEW, max(guess[s]))):
        with open(os.path.join(sys.argv[2], s + '.loads.json'), encoding='utf-8') as f:
            km1 = json.load(f)['km1']
        print(f'{s:14} slowest {max(g for x, g in zip(of[s], guess[s]) if x[0] >= FEW):.0f}' + (' OF THOSE ESTIMATED' if of[s][:, 0].min() < FEW else '') + f'; exchange weight {km1:.0f};', *(f'{g:.0f}' if x[0] >= FEW else '?' for x, g in zip(of[s], guess[s])),
              *(['; measured', *(f'{v:.0f}' for v in known[s])] if s in known else []))


if __name__ == '__main__':
    main()
