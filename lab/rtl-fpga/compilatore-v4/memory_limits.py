"""How full a chip with many memories can be before the compiler refuses it: searches, not proofs, so it is measured.

usage: python memory_limits.py [--processes 4]
1. small memories (2 words of 64 bits, each with its own register) for each core with memory, in half of the chips beside a big one: how many chips compile.
2. how level `dividi4._level` keeps the instructions of the memories, against the best arrangement of small cases.
"""
import argparse
import collections
import random

import prove as P


def chip(a):
    """-> (row of the table, what comes out)."""
    N, small, s = a
    r, M = random.Random(f'{N} {small} {s}'), 2 if N == 4 else 4                                      # cores with memory: 2 of 8, or all 4
    big = [r.randint(2000, (32768 if N == 4 else 16384) - 8 * small - 500) for _ in range(M if s % 2 else 0)]
    try:
        P.C.compila(P.many_memories(big, [], small * M, True), 1, P.C.Opzioni(M * N, 1, N, (1, 2, 3)))
        return (N, small), 'compiles'
    except P.C.ErroreCompila4 as e:
        return (N, small), 'registers' if 'registri' in str(e) else 'program' if 'programmi oltre' in str(e) else 'room'


def level(seeds):
    return [P.level_against_best(s) for s in seeds]


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--processes', type=int, default=4)
    x = a.parse_args()
    P.tempi.libreria()
    table = collections.defaultdict(collections.Counter)
    for _a, (row, what) in P.PR.in_processi(chip, [(N, n, s) for N in (4, 1) for n in (40, 60, 80, 100, 120, 150, 200) for s in range(12)], x.processes):
        table[row][what] += 1
    print('memories in 1 core of N | small ones for each core with memory | 12 chips, 3 seeds')
    for (N, n), c in sorted(table.items()):
        print(f'{N} | {n} | {dict(c)}')
    found = [y for _a, some in P.PR.in_processi(level, [range(s, s + 250) for s in range(1000, 7000, 250)], x.processes) for y in some]
    ratio = [y for y in found if y]
    print(f'instructions of the fullest core against the best arrangement: {len(ratio)} cases, {sum(y > 1.11 for y in ratio)} over 1.11, the worst {max(ratio):.2f}; '
          f'none found {found.count(0)}, no arrangement {found.count(None)}, wrong {found.count(-1)}')


if __name__ == '__main__':
    main()
