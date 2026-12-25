"""One answer per fault from the two solvers and from what the tests saw, and the share of the faults that count which is seen.

Usage: python3 -I verdicts.py FAULTS ANSWERS_1.txt ANSWERS_2.txt SEEN...      SEEN: files with lines "LABEL SEEN...", of any test
  no effect   only if both ways say so
  effect      if a test sees it, or if a way found a state (shown in the engine by check_witnesses.sh)
  no answer   the rest; it counts as an effect, so that the hard ones are not thrown away
Stops (exit 1) if a seen fault has "no effect", if the two ways contradict each other, or if a list is not whole. Second count: verdicts.awk
"""
import re
import sys

labels = [x.split()[0] for x in open(sys.argv[1], encoding='ascii') if x.strip()]


def answers(name):
    out = {}
    with open(name, encoding='ascii') as h:
        for x in h:
            m = re.match(r'(\S+) (EFFECT|NO EFFECT|UNKNOWN): ', x)
            if not m or m[1] in out:
                sys.exit(f'{name}: line not understood or repeated: {x}')
            out[m[1]] = m[2]
    if set(out) != set(labels):
        sys.exit(f'{name}: not the same faults as the list: {sorted(set(out) ^ set(labels))[:5]}')
    return out


one, two, seen = answers(sys.argv[2]), answers(sys.argv[3]), {}
for name in sys.argv[4:]:
    here = set()
    with open(name, encoding='utf-8') as h:
        for x in h:
            m = re.match(r'(\d+-\d+) (NOT )?SEEN', x)
            if m and m[1] in one:
                here.add(m[1])
                if not m[2]:
                    seen.setdefault(m[1], []).append(name)
    print(f'{name}: {sum(name in x for x in seen.values())} seen of {len(here)} tried')
count, wrong = {'no effect': 0, 'seen': 0, 'effect, never seen': 0, 'no answer': 0}, []
for x in labels:
    a, b = one[x], two[x]
    if {a, b} == {'EFFECT', 'NO EFFECT'}:
        wrong.append(f'{x}: the two ways contradict each other')
    if x in seen and 'NO EFFECT' in (a, b):
        wrong.append(f'{x}: seen by {seen[x][0]} and "no effect"')
    kind = 'seen' if x in seen else 'no effect' if a == b == 'NO EFFECT' else 'effect, never seen' if 'EFFECT' in (a, b) else 'no answer'
    count[kind] += 1
    if kind != 'seen':
        print(f'{x}: {kind}' + (f' ({a.lower()}, {b.lower()})' if kind == 'no answer' else ''))
if wrong:
    print(*wrong, sep='\n')
    sys.exit(1)
matter = len(labels) - count['no effect']
print(f'{len(labels)} faults: ' + ', '.join(f'{v} {k}' for k, v in count.items()))
print(f'seen {count["seen"]} of the {matter} that count: {100 * count["seen"] / matter:.1f} %')
