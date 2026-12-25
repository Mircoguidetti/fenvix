"""Puts together the 32 runs of proof 4c, done on several machines. Usage: python3 -I collect_faults.py RESULTS LOG...
LOG: the log of a job of uvm-bench-wrapper.yml, or a file with the output of compare.py and the lines of runs.sh ("chip " or "wrapper "
in front). Writes RESULTS/4c-wrapper.txt and RESULTS/4c-lines.txt. A run that was cut off (its machine was given back: `NO END` in
the row of compare.py) is left out and named here; a run that ended and is different stays in the file. check_results.py then looks for all 32."""
import re
import sys

out, rows, sides, lines, cut = sys.argv[1], [], set(), set(), []
for name in sys.argv[2:]:
    text = [re.sub(r'^\ufeff?\d{4}-\d\d-\d\dT[\d:.]+Z ', '', x) for x in open(name, encoding='utf-8', errors='replace').read().splitlines()]
    here = [x for x in text if re.search(r' \| t6_3_\S+ \| messages ', x)]
    if not here:
        sys.exit(f'{name}: no row of compare.py')
    cut += [x.split(' | ')[1] for x in here if x.startswith('NO END')]
    rows += [x for x in here if not x.startswith('NO END')]
    mine = {x for x in text if x.startswith('side B: ')}
    if len(mine) != 1:
        sys.exit(f'{name}: {len(mine)} wrappers')
    sides |= mine
    lines |= {re.sub(r' \| walltime [^|]*', '', x) for x in text if re.match(r'(chip|wrapper) (PASS|FAIL) \| ', x)}
if len(sides) != 1:
    sys.exit(f'the machines had {len(sides)} different wrappers')
cut = [x for x in cut if not any(x in r for r in rows)]
same = sum(x.startswith('same | ') for x in rows)
print(f'{len(rows)} runs, {same} the same; cut off and not done again: {", ".join(cut) or "none"}')
open(f'{out}/4c-wrapper.txt', 'w').write('\n'.join([*sorted(rows), *sides, f'{"ALL THE SAME" if same == len(rows) else "NOT THE SAME"}: {same} of {len(rows)}']) + '\n')
open(f'{out}/4c-lines.txt', 'w').write('\n'.join(sorted(lines)) + '\n')
