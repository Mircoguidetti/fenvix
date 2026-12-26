"""Which partitions of the pool are worth a compilation (docs/rtl-fpga/more-splits/PIANO.md §1).

    python choose.py COST.pkl FOLDER        COST.pkl: `pool.py prepare cost`; FOLDER: partitions of `pool.py split`, with the four compiled before among them

With the lane, the cycles of computation of an FPGA hardly depend on the seed. They are fitted here on the 32 FPGAs of the four partitions compiled before
(median of their seeds): one line on the instructions, or one on the instructions inside and outside the processors of the chip. `left out` is the error on a
partition that the line has not seen. The pool is then printed from the shortest slowest FPGA.
"""
import collections
import gc
import glob
import json
import os
import pickle
import statistics
import sys

import numpy as np

import pool

GITHUB = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'multi-fpga', 'github', 'results', 'run2-86c3a8fd2.txt')
KNOWN = 'ops-1', 'words-1', 'ops-2', 'words-2'


def measured():
    """{partition: median cycles of computation of its 8 FPGAs, with the lane}"""
    of = collections.defaultdict(list)
    with open(GITHUB, encoding='utf-8') as f:
        for line in f:
            if line.startswith('RESULT ') and line.split()[3] == 'lane':
                report = json.loads(line[line.index('{'):])
                if report['exchange'] == 1919:
                    of[line.split()[1]].append(list(report['computation'].values()))
    return {s: [statistics.median(c) for c in zip(*of[s])] for s in KNOWN}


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


def fit(what, X, Y):
    A = np.c_[np.ones(len(Y)), X]
    line, group = np.linalg.lstsq(A, Y, rcond=None)[0], np.arange(len(Y)) // pool.F
    out = [Y[group == g] - A[group == g] @ np.linalg.lstsq(A[group != g], Y[group != g], rcond=None)[0] for g in set(group)]
    print(f'{what}: cycles =', ' + '.join(f'{v:.3f}' for v in line), f'... error {np.std(Y - A @ line):.1f} cycles, left out {np.sqrt(np.mean(np.concatenate(out) ** 2)):.1f}')
    return line


def main():
    gc.disable()
    with open(sys.argv[1], 'rb') as f:
        kind, _ini, small = pickle.load(f)
        rest = pickle.load(f)
    assert kind == 'cost'
    weights, inside = small[6], pool.in_tile(rest['sinks'], rest['vertices'])
    of = {os.path.basename(n)[:-5]: loads(n, rest['sinks'], weights, inside) for n in glob.glob(os.path.join(sys.argv[2], '*.json')) if not n.endswith('.loads.json')}
    X, Y = np.vstack([of[s + '-0.03'] for s in KNOWN]), np.concatenate(list(measured().values()))
    fit('instructions', X.sum(1), Y)
    line = fit('instructions inside, outside', X, Y)
    guess = {s: line[0] + x @ line[1:] for s, x in of.items()}
    for s in sorted(guess, key=lambda s: max(guess[s])):
        with open(os.path.join(sys.argv[2], s + '.loads.json'), encoding='utf-8') as f:
            km1 = json.load(f)['km1']
        print(f'{s:14} slowest {max(guess[s]):.0f}, mean {np.mean(guess[s]):.0f}; exchange weight {km1:.0f};', *(f'{v:.0f}' for v in guess[s]))


if __name__ == '__main__':
    main()
