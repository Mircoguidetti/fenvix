"""Says if the result files of run_all.sh are what RISULTATI.md claims. Usage: python3 -I check_results.py RESULTS_DIR
Prints every difference; exit 1 if there is one."""
import collections
import re
import sys

R = sys.argv[1]
CLEAN = 'errors 0 fatal 0 warnings 0'
wrong = []
LR10 = '+WINDOW=100000 +MAX_OPEN=300000'    # options of the saved runs

# who must see each fault, by number of agents; '' = not seen, the run is clean
FAULTS = {
    0: {1: '', 2: '', 4: '', 8: ''},
    1: dict.fromkeys((1, 2, 4, 8), 'TIMEOUT TRAFFIC'),
    2: {1: '', 2: 'RESULT', 4: 'COHERENCE RESULT', 8: 'COHERENCE'},
    3: {1: '', 2: 'RESULT', 4: 'RESULT', 8: 'DATA RESULT'},
    4: {1: '', 2: 'RESULT', 4: 'RESULT', 8: 'RESULT'},
    5: dict.fromkeys((1, 2, 4, 8), 'TIMEOUT TRAFFIC'),
    6: {1: '', 2: '', 4: 'PROTOCOL', 8: 'PROTOCOL'},
    7: {1: '', 2: 'RESULT', 4: 'DATA', 8: 'DATA'},
}
SLOW, FAST = '+MEM_LAT=200 +STALL=50', '+MEM_LAT=0 +STALL=0'
GOOD = {
    '3x3-good.txt': [(n, s, 'defaults') for n in (1, 2, 4, 8) for s in (1, 2, 3)] + [(8, s, o) for s in (1, 2) for o in (SLOW, FAST)],
    '5x5-good.txt': [(n, s, 'defaults') for n in (14, 22, 24) for s in (1, 2, 3)],
}


def read(name):
    try:
        return open(f'{R}/{name}').read().splitlines()
    except OSError:
        wrong.append(f'{name}: missing')
        return []


def runs(name):
    """[(verdict, agents, seed, options, whole line)] of a file written by run.sh"""
    out = []
    for line in read(name):
        m = re.match(r'(PASS|FAIL) \| agents (\d+) \| seed (\d+) \| (.*?) \| ', line)
        if m:
            out.append((m.group(1), int(m.group(2)), int(m.group(3)), m.group(4), line))
        else:
            wrong.append(f'{name}: not a run: {line[:80]}')
    return out


def good(name, verdict, line, most_warnings=0):
    warnings = re.search(r'errors 0 fatal 0 warnings (\d+) \| \| ', line)      # no error name between the two bars
    if verdict != 'PASS' or not warnings or int(warnings.group(1)) > most_warnings \
            or '| test finished at cycle ' not in line or not line.endswith('| exit 0'):
        wrong.append(f'{name}: not clean: {line[:150]}')


def same(what, expected, found):
    if expected != found:
        wrong.append(f'{what}: expected {expected or "nothing"}, found {found or "nothing"}')


for name, expected in GOOD.items():
    rows = runs(name)
    same(f'{name}, runs', sorted(expected), sorted(r[1:4] for r in rows))
    for verdict, agents, seed, options, line in rows:
        good(name, verdict, line)

seen = collections.Counter()
for verdict, agents, seed, options, line in runs('3x3-faults.txt'):
    fault = int((re.search(r'\+FAULT=(\d+)', options) or [0, -1])[1])
    seen[fault, agents] += 1
    what = f'fault {fault} with {agents} agents'
    if fault not in FAULTS or agents not in FAULTS[fault]:
        wrong.append(f'{what}: not in the table')
        continue
    ids = FAULTS[fault][agents]
    found = dict(re.findall(r'\[([A-Z]+)\] ([1-9]\d*)', line))
    same(what, ids, ' '.join(sorted(found)))
    # nothing else may have gone wrong: every error has one of those names, no fatal, no crash
    if (seed, options) != (1, f'+FAULT={fault} +MAX_CYCLES=300000') or not line.endswith('| exit 0') \
            or f'errors {sum(map(int, found.values()))} fatal 0 ' not in line:
        wrong.append(f'{what}: the run ended badly: {line[:170]}')
    same(f'{what}, verdict', 'FAIL' if ids else 'PASS', verdict)
    same(f'{what}, clean', not ids, CLEAN in line)
    acted = re.search(rf'FAULT {fault} applied (\d+) times', line)
    same(f'{what}, fault acted', fault > 0, bool(acted and int(acted.group(1)) > 0))
same('3x3-faults.txt, runs', sorted((f, n) for f in FAULTS for n in FAULTS[f]), sorted(seen.elements()))

# lr10 runs on GitHub Actions: lr10.txt holds its lines, copied from the public log. A warning there says that +WINDOW is tight.
rows = runs('lr10.txt')
same('lr10.txt, runs', [(n, 1, LR10) for n in (1, 8, 22)], sorted(r[1:4] for r in rows))
for verdict, agents, seed, options, line in rows:
    good('lr10.txt', verdict, line, most_warnings=1)

# with all the cores watched, the check on shared data must have worked too (the bench itself only counts it)
rows = read('checks-and-silence.txt')
for chip, total in (('3x3', 16), ('5x5', 9)):
    checks = [(int(m.group(1)), r) for r in rows if (m := re.match(rf'{chip} x(\d+) \[CHECKS\] ', r))]
    same(f'{chip}, runs with a CHECKS line', total, sum(n for n, _r in checks))
    both = [r for _n, r in checks if 'private and shared' in r]
    if not both or any(re.search(r'\bshared 0,', r) for r in both):
        wrong.append(f'{chip}: the check on shared data never worked')
same('ports-3x3-lr10.md, last line', ['ports used by the bench that differ: 0'], read('ports-3x3-lr10.md')[-1:])

print('\n'.join(f'NOT AS EXPECTED: {w}' for w in wrong) or 'ALL CHECKS AS EXPECTED')
sys.exit(1 if wrong else 0)
