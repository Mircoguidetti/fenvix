"""How full a chip with many memories can be before the compiler refuses it: searches, not proofs, so it is measured.

usage: python memory_limits.py [--processes 4]
1. small memories (2 words of 64 bits, each with its own register) for each core with memory, beside 0-4 big ones for each core, on 1 or 2 FPGAs: how many chips
   compile with 3 seeds, and how many of the others with 6 more.
2. one core with memory and 400 of them, which share 32 registers: refused with the other cores almost empty.
3. groups of memories cut from the memory cores of 2-8 FPGAs, so that they have room: how often the compiler finds a split. `sure_split`: each core in its own way;
   `same_mix`: the same mix of sizes in every core; `full_cores`: banks of memories so big that at most 1, 2 or 3 go in a core: they count as cores and not as words.
5. `dividi4._anywhere` against its three ways alone, on 80,000 lists of memories cut from the cores of one FPGA.
4. how level `dividi4._level` keeps the instructions of the memories, against the best arrangement of small cases.
"""
import argparse
import collections
import random

import prove as P


def cut(r, room, pieces):
    """big memories that fill `room` words."""
    cuts = sorted(r.sample(range(1, room), pieces - 1))
    return [b - a for a, b in zip([0, *cuts], [*cuts, room])]


def why(e):
    return 'registers' if 'registri' in str(e) else 'program' if 'programmi oltre' in str(e) else 'room'


def chip(a):
    """-> (row of the table, what comes out)."""
    N, small, s = a
    r = random.Random(f'{N} {small} {s}')
    M, F = r.choice([1, 2]), r.choice([1, 1, 2])                 # cores with memory of an FPGA
    big = [x for _ in range(M * F) for x in (cut(r, int(((32768 if N == 4 else 16384) - 8 * small) * r.uniform(.3, .9)), r.randint(1, 4)) if s % 4 else [])]
    f, tried = P.many_memories(big, [], small * M * F, True), []
    for seeds in ((1, 2, 3), tuple(range(4, 10))):
        try:
            P.C.compila(f, F, P.C.Opzioni(M * N, 1, N, seeds))
            return (N, small), 'compiles' if not tried else 'compiles with one of 6 more seeds'
        except P.C.ErroreCompila4 as e:
            tried.append(why(e))
    return (N, small), f'refused, {tried[0]}'


def full_core():
    f, o = P.many_memories([], [], 400), P.C.Opzioni(4, 1, 4, (1, 2, 3))
    n = len(P.fronte.prepara(f, 1).fpga[0].W.istr)
    try:
        P.C.compila(f, 1, o)
        what = 'compiles'
    except P.C.ErroreCompila4 as e:
        what = f'refused, {why(e)}'
    return f'400 small memories in 1 core of 4: {n} instructions, {n / 4 / 4096:.0%} of the programs of the 4 cores: {what}'


def level(seeds):
    return [P.level_against_best(s) for s in seeds]


def splits(a):
    shape, fill, seeds = a
    return (shape.__name__, fill), collections.Counter(P.split_found(shape(s, fill)) for s in seeds)


def cores(a):
    each, M, spare, seeds = a
    return (each, M, spare), collections.Counter(P.split_found(P.full_cores(s, spare, M, each)) for s in seeds)


def one_fpga(a):
    """the memories of one FPGA that fill its cores: the same few mixes in all of them, or each core cut in its own way. -> which way finds an arrangement."""
    s, mixed = a
    r, words = random.Random(s), []
    if mixed:
        room, places, mixes = 32768, r.choice([2, 4, 8, 12, 20, 40]), []
        used = max(1, round(places * r.uniform(.85, 1)))
        for _ in range(r.choice([1, 1, 2, 3])):
            k, fill, kind = r.choice([2, 3, 3, 4, 5]), r.uniform(.75, 1), r.randrange(3)
            if kind == 1:
                parts = [r.uniform(.3, 1) for _ in range(k)]
                parts = [y / sum(parts) for y in parts]
            else:
                big = r.uniform(.34, .75) if kind == 0 else r.uniform(.2, .45)
                parts = [big] + [(1 - big) / (k - 1)] * (k - 1) if kind == 0 else [big, big] + ([(1 - 2 * big) / (k - 2)] * (k - 2) if k > 2 else [])
            mixes.append([max(1, int(y * fill * room)) for y in parts if y > .005])
        words = [x for q in range(used) for x in mixes[q % len(mixes)]]
    else:
        places, room = r.choice([1, 2, 3, 4, 8, 12, 24]), r.choice([16384, 32768])
        for _ in range(places):
            left, k = int(room * r.uniform(.8, 1)), r.choice([1, 2, 3, 3, 4, 6, 12])
            words += cut(r, left, k) if r.random() < .5 else [left * (j + 1) // k - left * j // k for j in range(k)]
    words.sort(reverse=True)
    places = range(places)
    one = [P.dividi4._pack(words, places, room, limit=1000, fullest=x)[0] is not None for x in (True, False)]
    one.append(P.dividi4._core_by_core(words, places, room) is not None)
    many = one[0] or P.dividi4._pack(words, places, room)[0] is not None
    return collections.Counter({'cases': 1, 'fullest first misses': not one[0], 'the same with 100,000 choices': not many, 'emptiest first misses': not one[1],
                                'one core at a time misses': not one[2], 'all three miss': not any(one)})


def ways(some):
    return sum(map(one_fpga, some), collections.Counter())


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--processes', type=int, default=4)
    x = a.parse_args()
    P.tempi.libreria()
    table = collections.defaultdict(collections.Counter)
    for _a, (row, what) in P.PR.in_processi(chip, [(N, n, s) for N in (4, 1) for n in (20, 40, 60, 80, 100, 120) for s in range(16)], x.processes):
        table[row][what] += 1
    print('memories in 1 core of N | small ones for each core with memory | 16 chips')
    for (N, n), c in sorted(table.items()):
        print(f'{N} | {n} | {dict(c)}')
    print(full_core())
    table = collections.defaultdict(collections.Counter)
    for _a, (fill, c) in P.PR.in_processi(splits, [(shape, x, range(s, s + 20)) for shape, fills in ((P.sure_split, (.8, .9, .92, .94, .97)), (P.same_mix, (.7, .8, .85, .9, .94)))
                                                   for x in fills for s in range(3000, 3300, 20)], x.processes):
        table[fill] += c
    print('shape | words in the cores with memory of all the FPGAs | 300 cases that have room')
    for (shape, fill), c in sorted(table.items()):
        print(f'{shape} | {fill:.0%} | {dict(c)}')
    table = collections.defaultdict(collections.Counter)
    for _a, (row, c) in P.PR.in_processi(cores, [(each, M, spare, range(s, s + 10)) for each, M, last in ((1, 24, 3300), (2, 24, 3100), (3, 24, 3040), (1, 81, 3100)) for spare in (0, 1, 2)
                                                for s in range(3000, last, 10)], x.processes):
        table[row] += c
    print('`full_cores`, 8 FPGAs | at most so many in a core | memory cores in each | of which free | cases that have room')
    for (each, M, spare), c in sorted(table.items()):
        print(f'full_cores | {each} | {M} | {spare} | {dict(c)}')
    found = [y for _a, some in P.PR.in_processi(level, [range(s, s + 250) for s in range(1000, 7000, 250)], x.processes) for y in some]
    print('one FPGA:', dict(sum((c for _a, c in P.PR.in_processi(ways, [[(s, mixed) for s in range(t, t + 1000)] for mixed in (True, False) for t in range(50000, 90000, 1000)],
                                                                 x.processes)), collections.Counter())))
    ratio = [y for y in found if y]
    print(f'instructions of the fullest core against the best arrangement: {len(ratio)} cases, {sum(y > 1.11 for y in ratio)} over 1.11, the worst {max(ratio):.2f}; '
          f'none found {found.count(0)}, no arrangement {found.count(None)}, wrong {found.count(-1)}')


if __name__ == '__main__':
    main()
