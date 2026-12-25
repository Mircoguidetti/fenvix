"""One answer from the pieces of hard_states.sh. Usage: python3 -I merge.py FIRST STATES LOG...
Stops if the pieces are not all of the same run (same files, style, seed and faults), or if together they are not exactly the states asked for."""
import re
import sys

first, states, logs = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3:]
pieces, what, faults = [], set(), {}
for name in logs:
    with open(name, encoding='utf-8') as h:
        text = h.read()
    x = re.search(r'^EQUAL: (\d+) states from (\d+), (style \S+, seed \d+), (\d+) words at each; change (\d+) of (\d+) registers and (\d+) of (\d+) memories', text, re.M)
    if not x:
        sys.exit(f'{name}: no answer')
    pieces.append((int(x[2]), int(x[1]), int(x[5]), int(x[7])))
    files = re.search(r'^files: program \w+, chip \w+, faults \w+$', text, re.M)
    what.add((x[3], x[4], x[6], x[8], files[0] if files else sys.exit(f'{name}: which program?')))
    here = re.findall(r'^(\S+-\d+) (SEEN by (\d+) of (\d+) states, first (\d+): (.*)|NOT SEEN in (\d+) states.*)$', text, re.M)
    total = re.search(r'^(\d+) of (\d+) faults seen', text, re.M)
    if len(here) != (int(total[2]) if total else 0) or total and int(total[1]) != sum(bool(y[2]) for y in here):
        sys.exit(f'{name}: the list of the faults is not whole')
    if len(pieces) == 1:
        faults = {y[0]: [] for y in here}
    if [y[0] for y in here] != list(faults):
        sys.exit(f'{name}: another list of faults')
    for label, _all, _by, _of, at, how, _not in here:
        if at:
            faults[label].append((int(at), how))
pieces.sort()
at = first
for start, n, *_ in pieces:
    if start != at:
        sys.exit(f'the states from {at} are missing or done twice')
    at += n
if at != first + states:
    sys.exit(f'the states from {at} are missing or done twice')
if len(what) != 1:
    sys.exit('the pieces are not of one run')
(style, words, registers, memories, files), = what
print(files)
print(f'EQUAL: {states} states from {first}, {style}, {words} words of registers, outputs and memories at each: 0 differences; in one piece change up to '
      f'{max(p[2] for p in pieces)} of {registers} registers and {max(p[3] for p in pieces)} of {memories} memories')
for label, x in faults.items():
    print(f'{label} SEEN, first at state {min(x)[0]}: {min(x)[1]}' if x else f'{label} NOT SEEN')
if faults:
    print(f'{sum(map(bool, faults.values()))} of {len(faults)} faults seen')
