"""Test of collect_faults.py with made-up logs. Usage: python3 -I collect_faults_test.py      (the folders are made in a temporary one)
Two runs were cut off and done again in a second log. The 32 runs close the proof only if the cut ones were the same up to the cut."""
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.realpath(__file__))
RUNS = [(n, f) for n in (1, 2, 4, 8) for f in range(8)]
SIDE = 'side B: wrapper engine-program 1 systemverilog 2 c++ 3'


def row(run, what='same'):
    return f'{what} | t6_3_{run[0]}_1__FAULT_{run[1]}__MAX_CYCLES_300000 | messages 7 and 7 | output a a | engine 0 and 9 | cycles 9 fingerprint b'


def line(side, run, end=0):
    return f'{side} PASS | agents {run[0]} | seed 1 | +FAULT={run[1]} | walltime 1 s allocated 2 MB | exit {end}'


def check(name, wanted, first, second, wrapper_end=143):
    """first: what compare.py says of the run 2 5 that was cut off; second: the runs of the second log"""
    log = [row(r) for r in RUNS if r != (2, 5)] + [row((2, 5), first), SIDE] + [
        line(s, r, wrapper_end if (s, r) == ('wrapper', (2, 5)) else 0) for r in RUNS for s in ('chip', 'wrapper')]
    again = [row(r) for r in second] + [SIDE] + [line(s, r) for r in second for s in ('chip', 'wrapper')]
    with tempfile.TemporaryDirectory() as d:
        for f, text in (('1', log), ('2', again)):
            open(f'{d}/{f}', 'w').write('\n'.join('2026-12-25T10:00:00.0000000Z ' + x for x in text) + '\n')
        r = subprocess.run([sys.executable, '-I', f'{HERE}/collect_faults.py', d, f'{d}/1', *([f'{d}/2'] if second else [])], capture_output=True, text=True)
        rows, lines = (open(f'{d}/4c-{x}.txt').read().splitlines() for x in ('wrapper', 'lines'))
    assert len(lines) >= 63
    good = r.returncode == 0 and rows[-1] == 'ALL THE SAME: 32 of 32' and len(rows) == 34
    print(f'{"ok" if good == wanted else "FAIL"} {name}')
    return good == wanted


CUT = 'NO END; NO UVM REPORT; DIFFERENT at line {} of 345 and {}, first fingerprint that differs: {}'
results = [
    check('cut off, the same up to there, done again', True, CUT.format(257, 256, 'none'), [(2, 5)]),
    check('cut off and not done again', False, CUT.format(257, 256, 'none'), []),
    check('a fingerprint was already different', False, CUT.format(200, 256, '28000'), [(2, 5)]),
    check('a message was already different, after the last fingerprint', False, CUT.format(256, 256, 'none'), [(2, 5)]),
    check('the wrapper fell by itself', False, CUT.format(257, 256, 'none'), [(2, 5)], 139),
    check('it ended and is different', False, CUT.format(300, 345, 'none').replace('NO END; NO UVM REPORT; ', ''), [(2, 5)]),
]
print(f'{"PASS" if all(results) else "FAIL"}: {sum(results)} of {len(results)}')
sys.exit(not all(results))
