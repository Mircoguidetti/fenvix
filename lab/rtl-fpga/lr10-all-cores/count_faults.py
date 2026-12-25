"""Adds up the faults of all_3x3.sh from the lists saved in results/. Usage: python3 -I count_faults.py RESULTS [--unseen]

For every changed instruction: seen with mt-mm_2 (one core works), with the short program (all work), from random states; and how many nobody saw.
Stops if a list is not whole. --unseen: also prints the ones nobody saw.
"""
import os
import re
import sys

SEEDS = {1: 12, 2: 50, 3: 50}
folder, total, unseen = sys.argv[1], {}, []


def program(name, seed):
    with open(os.path.join(folder, f'faults-{name}-{seed}.txt'), encoding='utf-8') as h:
        rows = [x.rstrip('\n') for x in h if x.startswith('instruction: ')]
    if len(rows) != SEEDS[seed] or not all(re.search(r': (SEEN in the outputs|SEEN, the model refuses|outputs equal, \d+ words|NOT SEEN: )', x) for x in rows):
        sys.exit(f'{name}, seed {seed}: the list is not whole')
    return [x.split(': ')[1] for x in rows], [': SEEN' in x for x in rows], [': NOT SEEN: ' not in x for x in rows]


for seed, n in SEEDS.items():
    what, old_out, old = program('mt-mm_2', seed)
    what_new, new_out, new = program('short', seed)
    if what != what_new:
        sys.exit(f'seed {seed}: the two lists are not of the same instructions')
    states = {}
    with open(os.path.join(folder, f'faults-states-{seed}.txt'), encoding='utf-8') as h:
        for x in h:
            m = re.match(r'(\d+) (random|low|many) (NOT SEEN$|SEEN: )', x)
            if m:
                states[int(m[1]), m[2]] = m[3] == 'SEEN: '
    if len(states) != 3 * n:
        sys.exit(f'states, seed {seed}: the list is not whole')
    drawn = [any(states[i, s] for s in ('random', 'low', 'many')) for i in range(n)]
    row = {'instructions': n, 'seen with mt-mm_2': sum(old), 'in its outputs': sum(old_out), 'seen with the short program': sum(new),
           'in the outputs of the short program': sum(new_out), 'seen from random states': sum(drawn), 'seen by at least one': sum(map(any, zip(old, new, drawn))),
           'seen with mt-mm_2 and not with the short program': sum(a and not b for a, b in zip(old, new)),
           'by the checks lr10 had on 24/12 (outputs of the new program, 2 series of 60 cycles)':
           sum(new_out[i] or states[i, 'random'] or states[i, 'low'] for i in range(n)),
           'by those and the series of 300 cycles': sum(map(any, zip(new_out, drawn))),
           'seen with a program and not from random states': sum((a or b) and not c for a, b, c in zip(old, new, drawn))}
    unseen += [f'seed {seed}, number {i}: {what[i]}' for i in range(n) if not (old[i] or new[i] or drawn[i])]
    total = {k: total.get(k, 0) + v for k, v in row.items()}
for k, v in total.items():
    print(f'{k}: {v}')
print(f'seen by nobody: {len(unseen)}')
if '--unseen' in sys.argv:
    print('\n'.join(unseen))
