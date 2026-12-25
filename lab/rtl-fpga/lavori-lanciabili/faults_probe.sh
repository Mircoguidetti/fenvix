#!/bin/bash
# faults_probe.py on the 112 changed instructions of lr10-all-cores, joined with who saw them there. Feasibility trial: 8 minutes with 4 CPUs.
# Usage: bash faults_probe.sh > faults_probe.txt      after lr10-all-cores/setup.sh and build_3x3.sh. PYTHON: a Python with z3-solver 5.5.0
# The faulty programs are made as in lr10-program/faults.py (same picks from the same seeds); the slots are compared with the saved lists.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); export HERE W=${W:-/tmp/lr10p} PYTHON=${PYTHON:-/tmp/z3env/bin/python}
export OUT=$W/probe; mkdir -p "$OUT"
python3 -I - <<'EOF'
import os, random, re
swap = {'AND': 'OR', 'OR': 'AND', 'XOR': 'OR', 'ADD': 'SUB', 'SUB': 'ADD', 'SEQ': 'SLTU'}
rows = open(f'{os.environ["W"]}/3x3/all.fnxm', encoding='ascii').read().split('\n')
names = next(r for r in rows if r.startswith('OPS ')).split()[2:]
first = next(i for i, r in enumerate(rows) if r.startswith('E ')) + 1
pickable = [i for i in range(first, first + int(rows[first - 1].split()[1])) if names[int(rows[i].split()[2])] in (*swap, 'MUX', 'LUT')]
for seed, count in ((1, 12), (2, 50), (3, 50)):
    saved = re.findall(r'^instruction: slot (\d+), engine core (\d+), (\w+) ', open(f'{os.environ["HERE"]}/../lr10-all-cores/results/faults-mt-mm_2-{seed}.txt', encoding='utf-8').read(), re.M)
    mine = []
    for n, i in enumerate(sorted(random.Random(seed).sample(pickable, count))):
        x = rows[i].split()
        op = names[int(x[2])]
        mine.append((x[0], x[1], op))
        if op == 'MUX':
            x[4], x[5] = x[5], x[4]
        elif op == 'LUT':
            x[12] = str(int(x[12]) ^ 1)
        else:
            x[2] = str(names.index(swap[op]))
        with open(f'{os.environ["OUT"]}/{seed}-{n}.fnxm', 'w', encoding='ascii') as h:
            h.write('\n'.join(rows[:i] + [' '.join(x)] + rows[i + 1:]))
    assert mine == saved, f'seed {seed}: not the faults of the saved list'
EOF
find "$OUT" -name '*-*.fnxm' | xargs -P 4 -I{} sh -c 'echo "$(basename {} .fnxm) $("$PYTHON" "$HERE/faults_probe.py" "$W/3x3/all.fnxm" {} --seconds 120 2>&1 | tail -1)"' > "$OUT/said.txt"
python3 -I - <<'EOF'
import collections, os, re
results = f'{os.environ["HERE"]}/../lr10-all-cores/results/'
listed = {(int(a), int(b)): t for a, b, t in re.findall(r'^seed (\d+), number (\d+): (.*)$', open(results + 'faults-count.txt').read(), re.M)}
later = {(int(a), int(b)) for a, b in re.findall(r'seed (\d+) number (\d+) SEEN', open(results + 'faults-more-states.txt').read())}
said = {tuple(map(int, x.split(' ')[0].split('-'))): x.split(' ', 1)[1].strip() for x in open(f'{os.environ["OUT"]}/said.txt')}
assert len(said) == 112
unseen = {k: listed[k] for k in listed if k not in later}
for name, keys in (('seen by some test of lr10-all-cores', [k for k in said if k not in unseen]), ('never seen', list(unseen))):
    print(f'{name}: {len(keys)}:', ', '.join(f'{v} {k}' for k, v in sorted(collections.Counter(said[k].split(':')[0] for k in keys).items())))
with open(f'{os.environ["OUT"]}/unseen.txt', 'w') as h:
    h.writelines(f'{k[0]}-{k[1]}\n' for k in sorted(unseen) if said[k].startswith('EFFECT'))
for k in sorted(said):
    print(f'seed {k[0]}, number {k[1]}: {"never seen, " + unseen[k] if k in unseen else "seen"} | {said[k]}')
EOF
# the unseen ones with an effect again, from states with the memories at zero: those that run_states.cpp can load
echo "== the unseen ones with an effect, memories at zero"
while read -r k; do echo "$k $("$PYTHON" "$HERE/faults_probe.py" "$W/3x3/all.fnxm" "$OUT/$k.fnxm" --seconds 120 --zero 2>&1 | tail -1)"; done < "$OUT/unseen.txt"
