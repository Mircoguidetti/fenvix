"""The list of the faults for hard_states, picked in the compiled program with the rules of lr10-program/faults.py.

Usage: python3 -I pick_faults.py PROGRAM.fnxm GROUP [--write DIR]
  GROUP  old: seeds 1, 2, 3 as in lr10-all-cores, the same picks from the same seeds (checked against its saved lists)
         training: seeds 21-24; exam: seeds 11-14, 50 each, without the copies (AND, OR, MUX with two equal inputs), never one of another group
         SEEDS:N, for example 15,16,17,18:50, as training and exam
  --write DIR  also the changed programs, DIR/LABEL.fnxm, for run_states and run_model
Or: python3 -I pick_faults.py PROGRAM.fnxm --one "LINE OF A LIST" OUT.fnxm      one changed program
One line each: LABEL ROW op=... or a=... b=... or f=...; ROW: number of the instruction in the .fnxm, from 0. LABEL: seed-number.
"""
import os
import random
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SWAP = {'AND': 'OR', 'OR': 'AND', 'XOR': 'OR', 'ADD': 'SUB', 'SUB': 'ADD', 'SEQ': 'SLTU'}
GROUPS = {'exam': ((11, 50), (12, 50), (13, 50), (14, 50)), 'training': ((21, 50), (22, 50), (23, 50), (24, 50))}
OLD = ((1, 12), (2, 50), (3, 50))


def read(program):
    with open(program, encoding='ascii') as h:
        rows = h.read().split('\n')
    names = next(r for r in rows if r.startswith('OPS ')).split()[2:]
    first = next(i for i, r in enumerate(rows) if r.startswith('E ')) + 1
    return rows, names, first, int(rows[first - 1].split()[1])


def pick(program, group):
    rows, names, first, count = read(program)
    pickable = [i for i in range(first, first + count) if names[int(rows[i].split()[2])] in (*SWAP, 'MUX', 'LUT')]

    def draw(seeds, among):
        return {s: sorted(random.Random(s).sample(among, n)) for s, n in seeds}
    old = draw(OLD, pickable)
    if group == 'old':
        for s, n in OLD:
            with open(f'{HERE}/../lr10-all-cores/results/faults-mt-mm_2-{s}.txt', encoding='utf-8') as h:
                saved = re.findall(r'^instruction: slot (\d+), engine core (\d+), (\w+) ', h.read(), re.M)
            if [(x[0], x[1], names[int(x[2])]) for x in (rows[i].split() for i in old[s])] != saved:
                sys.exit(f'seed {s}: not the faults of the saved list')
        taken = old
    else:
        def copy(i):
            x = rows[i].split()
            return names[int(x[2])] in ('AND', 'OR', 'MUX') and x[4] == x[5]
        among = [i for i in pickable if not copy(i)]
        used = {i for x in old.values() for i in x}
        if group != 'exam':                              # the exam keeps its own: a double is taken from the others
            used |= {i for x in draw(GROUPS['exam'], among).values() for i in x}
        if group in GROUPS:
            seeds = GROUPS[group]
        else:
            seeds = [(int(s), int(group.split(':')[1])) for s in group.split(':')[0].split(',')]
            if {s for s, _n in seeds} & {1, 2, 3, *(s for g in GROUPS.values() for s, _n in g)}:
                sys.exit('those seeds are of another group')
        taken = {}
        for s, x in draw(seeds, among).items():
            taken[s] = [i for i in x if i not in used]
            used |= set(x)
    out = []
    for s, x in taken.items():
        for n, i in enumerate(x):
            e = rows[i].split()                          # cycle core op rd a b c d k lo w v f base core slot text
            op = names[int(e[2])]
            if op == 'MUX':
                what = f'a={e[5]} b={e[4]}'
                e[4], e[5] = e[5], e[4]
            elif op == 'LUT':
                e[12] = str(int(e[12]) ^ 1)
                what = f'f={e[12]}'
            else:
                e[2] = str(names.index(SWAP[op]))
                what = f'op={SWAP[op]}'
            out.append((f'{s}-{n}', i - first, what, i, ' '.join(e), op))
    return rows, out


def one(program, line, out):
    """the program with one fault of a list"""
    lines, names, first, _count = read(program)
    _label, row, *what = line.split()
    e = lines[first + int(row)].split()
    for w in what:
        field, to = w.split('=')
        e[{'op': 2, 'a': 4, 'b': 5, 'f': 12}[field]] = str(names.index(to)) if field == 'op' else to
    if ' '.join(e) == lines[first + int(row)]:
        sys.exit(f'{line}: changes nothing')
    lines[first + int(row)] = ' '.join(e)
    with open(out, 'w', encoding='ascii') as h:
        h.write('\n'.join(lines))


if __name__ == '__main__':
    if sys.argv[2] == '--one':
        one(sys.argv[1], sys.argv[3], sys.argv[4])
        sys.exit(0)
    lines, picked = pick(sys.argv[1], sys.argv[2])
    if '--write' in sys.argv:
        where = sys.argv[sys.argv.index('--write') + 1]
        os.makedirs(where, exist_ok=True)
        for label, _row, _what, at, changed, _op in picked:
            with open(f'{where}/{label}.fnxm', 'w', encoding='ascii') as f:
                f.write('\n'.join(lines[:at] + [changed] + lines[at + 1:]))
    for label, row, what, *_ in picked:
        print(label, row, what)
