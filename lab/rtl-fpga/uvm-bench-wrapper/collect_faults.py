"""Puts together the 32 runs of proof 4c, done on several machines. Usage: python3 -I collect_faults.py RESULTS LOG...
LOG: the log of a job of uvm-bench-wrapper.yml, or a file with the output of compare.py and the lines of runs.sh ("chip " or "wrapper "
in front). Writes RESULTS/4c-wrapper.txt and RESULTS/4c-lines.txt. A run that was cut off (its machine was given back: `NO END` in
the row of compare.py) is left out and named here, but only if it was the same up to there: a run that was already different stays in the
file, and so does the line of a wrapper that fell by itself. Exit 0 only if each of the 32 runs is there once and is the same, with one line for each side. That the two
lines say the same, and what the reference bench has saved, is looked at by check_results.py, that decides on the proof."""
import re
import sys

CUT = re.compile(r'NO END.*DIFFERENT at line (\d+) of (\d+) and (\d+), first fingerprint that differs: none \| ')
STOPPED = re.compile(r'\| exit (124|137|143)$')     # stopped from outside: out of time, or killed


def cut_off(row):
    """The first line that differs is the one after the end of the shorter log: all that was there was the same."""
    m = CUT.match(row)
    return m is not None and int(m.group(1)) > min(int(m.group(2)), int(m.group(3)))


out, rows, sides, lines, cut = sys.argv[1], [], set(), set(), []
for name in sys.argv[2:]:
    text = [re.sub(r'^\ufeff?\d{4}-\d\d-\d\dT[\d:.]+Z ', '', x) for x in open(name, encoding='utf-8', errors='replace').read().splitlines()]
    here = [x for x in text if re.search(r' \| t6_3_\S+ \| messages ', x)]
    if not here:
        sys.exit(f'{name}: no row of compare.py')
    cut += [x.split(' | ')[1] for x in here if cut_off(x)]
    rows += [x for x in here if not cut_off(x)]
    mine = {x for x in text if x.startswith('side B: ')}
    if len(mine) != 1:
        sys.exit(f'{name}: {len(mine)} wrappers')
    sides |= mine
    lines |= {re.sub(r' \| walltime [^|]*', '', x) for x in text if re.match(r'(chip|wrapper) (PASS|FAIL) \| ', x) and not STOPPED.search(x)}
if len(sides) != 1:
    sys.exit(f'the machines had {len(sides)} different wrappers')
missing = [x for x in cut if not any(x in r for r in rows)]
same = sum(x.startswith('same | ') for x in rows)
print(f'{len(rows)} runs, {same} the same; cut off: {", ".join(cut) or "none"}; of these not done again: {", ".join(missing) or "none"}')
asked = [(n, f) for n in '1248' for f in '01234567']
done = [re.search(r't6_3_(\d)_1__FAULT_(\d)_', x).groups() for x in rows]
told = [re.match(r'(\w+) .*\| agents (\d) \| seed 1 \| \+FAULT=(\d)', x).groups() for x in lines]     # one more is a wrapper that fell
good = same == len(rows) and sorted(done) == asked and sorted(told) == sorted((s, *r) for s in ('chip', 'wrapper') for r in asked)
open(f'{out}/4c-wrapper.txt', 'w').write('\n'.join([*sorted(rows), *sides, f'{"ALL THE SAME" if good else "NOT THE SAME"}: {same} of 32']) + '\n')
open(f'{out}/4c-lines.txt', 'w').write('\n'.join(sorted(lines)) + '\n')
sys.exit(not good)
