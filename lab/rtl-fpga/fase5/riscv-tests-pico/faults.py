"""Faults made on purpose: run_tests.py must see them all (PIANO.md §2).

Usage:  source /home/claude/strumenti/ambiente.sh
        $FNX_STRUMENTI/venv/bin/python lab/rtl-fpga/fase5/riscv-tests-pico/faults.py [--work DIR] [--write FILE]
Exits with 1 if a fault is not seen as expected.
"""
import argparse
import concurrent.futures
import copy
import os
import random
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import run_tests as P  # noqa: E402
from run_tests import CV, TESTS, veloce  # noqa: E402

SEED, N_INSTR = 1, 40
INSTR_PROGRAMS = ('add', 'lb', 'sh', 'bge')
THRESHOLD = 16                  # 70% of the 23 Differenza measured by the two reviewers of the plan (gstack/01 and 02)
FW = {}
LINES = []


def say(s):
    print(s, flush=True)
    LINES.append(s)


def expect(what, ok, seen):
    say(f'{"caught    " if ok else "NOT CAUGHT"} {what}: {str(seen)[:230]}')
    return bool(ok)


def stop_message(fn):
    """the message with which fn stops (SystemExit), or None if it does not stop."""
    try:
        fn()
    except SystemExit as x:
        return str(x)
    return None


class Broken(CV.ModelloComeInterprete):
    """the model with one bit of a register changed at one cycle, as the comparison sees it."""
    fault = None                                                  # (register, cycle, bit)

    def __init__(self, f, m):
        super().__init__(f, m)
        self.k = 0

    def stato(self):
        s = super().stato()
        name, cycle, bit = self.fault
        if self.k == cycle:
            s[name] ^= 1 << bit
        self.k += 1
        return s


def changed_instruction(p, core, j):
    """copy of the compiled program with bit 0 of the first field among v, k, b, a of instruction j inverted (the
    recipe of fase2/modello/test/test_confronto_verilator.py)."""
    q = copy.copy(p)
    q.core = dict(p.core)
    q.core[core] = dict(p.core[core], prog=list(p.core[core]['prog']))
    cycle, name, val, text = q.core[core]['prog'][j]
    field = next(c for c in ('v', 'k', 'b', 'a') if c in val)
    q.core[core]['prog'][j] = (cycle, name, dict(val, **{field: val[field] ^ 1}), text + ' (fault)')
    return q


def text_alone(q, name):
    """what the program would say by itself, without Verilator: passed, not passed or model error."""
    try:
        bench, _k = P.run_model_alone(q, FW[name])
    except veloce.ErroreModello:
        return 'error'
    return 'not passed' if P.judge(name, bench) else 'passed'


def one_instruction(x):
    """(seen by the comparison with Verilator, seen by the text alone, program and message)."""
    core, j = x
    pr = P.READY['base']
    q = changed_instruction(pr['program'], core, j)
    text = {n: text_alone(q, n) for n in INSTR_PROGRAMS}
    for n in INSTR_PROGRAMS:
        r = P.test_one(pr, n, FW[n], q)
        if r['errors']:
            return r['kind'] or 'not passed', text, f'{n}: {r["errors"][0][:90]}'
    return 'none', text, ''


def instruction_faults(pool):
    p = P.READY['base']['program']
    every = [(c, j) for c in p.core for j, i in enumerate(p.core[c]['prog']) if i[1] != 'NOP']
    chosen = random.Random(SEED).sample(every, N_INSTR)
    counts, alone, ok = {}, {'wrong text': 0, 'model error only': 0, 'nothing': 0}, True
    for (core, j), (kind, text, msg) in zip(chosen, pool.map(one_instruction, chosen)):
        counts[kind] = counts.get(kind, 0) + 1
        how = ('wrong text' if 'not passed' in text.values() else
               'model error only' if 'error' in text.values() else 'nothing')
        alone[how] += 1
        if how != 'nothing' and kind == 'none':
            ok = expect(f'instruction {j} of core {core}', False, f'seen without Verilator and not by the comparison: {text}')
        say(f'  core {core} instruction {j}: {kind}; without Verilator: {how}; {msg}')
    return expect(f'{N_INSTR} instructions changed (seed {SEED}, programs {INSTR_PROGRAMS}), at least {THRESHOLD} differences from '
                  f'Verilator', counts.get('difference', 0) >= THRESHOLD and set(counts) <= {'difference', 'model error',
                                                                                            'none'},
                  f'{counts}; without Verilator: {alone}') and ok


def program_faults(work):
    base, muldiv = P.READY['base'], P.READY['muldiv']
    ok = []
    # 1. wrong expected value in a copy of add.S: the program says ERROR, the two simulators stay equal
    broken = os.path.join(work, 'broken-tests')
    shutil.rmtree(broken, ignore_errors=True)
    shutil.copytree(TESTS, broken)
    with open(os.path.join(broken, 'add.S')) as f:
        s = f.read()
    line = 'TEST_RR_OP( 4,  add, 0x0000000a,'
    if s.count(line) != 1:
        raise SystemExit('add.S does not have the line to change')
    with open(os.path.join(broken, 'add.S'), 'w') as f:
        f.write(s.replace(line, line.replace('0a', '0b')))
    r = P.test_one(base, 'add', P.compile_program('add', os.path.join(work, 'broken'), broken))
    ok.append(expect('wrong expected value in add.S', r['kind'] is None and r['text'] == 'add..ERROR\n' and
                     len(r['errors']) == 2, r['errors']))
    # 2. multiplications and divisions on the chip that does not have them
    for n in P.WITH_M:
        r = P.test_one(base, n, FW[n])
        ok.append(expect(f'{n} on the base chip (trap)', r['kind'] is None and r['text'] == f'{n}..' and
                         r['cycles'] < P.LIMIT and len(r['errors']) == 2, r['errors']))
    # 3. cycle limit, list of the programs, sources of another commit
    r = P.test_one(base, 'add', FW['add'], limit=500)
    ok.append(expect('limit of 500 cycles', any('limit' in e for e in r['errors']), r['errors']))
    m = stop_message(lambda: P.check_list(TESTS))
    ok.append(expect('right list: it does not stop', m is None, m))
    os.remove(os.path.join(broken, 'xor.S'))
    m = stop_message(lambda: P.check_list(broken))
    ok.append(expect('program removed from the folder', m and "missing ['xor']" in m, m))
    commit, P.FNX_COMMIT = P.FNX_COMMIT, '924dc4a9'              # end of phase 2: fase1/ changed afterwards
    m = stop_message(P.check_sources)
    P.FNX_COMMIT = commit
    ok.append(expect('fase1 different from the fixed commit', m and 'fase1' in m, m))
    # 4. multiplier and divider: one bit changed halfway through the program
    run = CV.corri
    for name, reg in (('mul', 'mul/rd'), ('div', 'div/quotient')):
        g = type('G', (Broken,), {'fault': (reg, 500, 3)})
        P.CV.corri = lambda pr, p, c, g=g: run(pr, p, c, adattatore=g)
        r = P.test_one(muldiv, name, FW[name])
        ok.append(expect(f'{reg} changed at cycle 500 in {name}', r['kind'] == 'difference' and 'ciclo 500:' in
                         r['errors'][0] and reg in r['errors'][0], r['errors']))
    P.CV.corri = run
    # 5. a name that Verilator does not have: a limit of the bench, reported as such
    fake = dict(muldiv, fnx=copy.deepcopy(muldiv['fnx']))
    next(d for d in fake['fnx'].regs.values() if d['nome'] == 'mul/rd')['nome'] = 'mul/invented'
    r = P.test_one(fake, 'simple', FW['simple'])
    ok.append(expect('register with an invented name', r['kind'] == 'coverage' and 'mul/invented' in r['errors'][0],
                     r['errors']))
    # 6. the second run different from the first (here: with another program in the bench)
    alone = P.run_model_alone
    P.run_model_alone = lambda q, fw, t: alone(q, FW['sub'], t)
    r = P.test_one(base, 'add', FW['add'])
    P.run_model_alone = alone
    ok.append(expect('second run different', len(r['errors']) == 1 and 'model alone' in r['errors'][0], r['errors']))
    # 7. the verdict on the whole chip
    good = {'errors': [], 'never_strict': set(P.CHIPS['base']['never_strict'])}
    rr = [dict(good, name=n) for n in P.WITHOUT_M + P.OURS]
    for what, xs, word in (
            ('right verdict: no error', rr, None),
            ('verdict: a program not run', rr[1:], 'expected'),
            ('verdict: a program not passed', [dict(rr[0], errors=['x']), *rr[1:]], 'not passed'),
            ('verdict: one more never-strict name', [dict(r, never_strict=r['never_strict'] | {'reg_pc'}) for r in rr],
             'never-strict')):
        e = P.verdict('base', xs)[1]
        ok.append(expect(what, e == [] if word is None else len(e) == 1 and word in e[0], e))
    return all(ok)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--work', default='/tmp/riscv-tests-pico-faults')
    a.add_argument('--write')
    a = a.parse_args()
    P.mark_unfinished(a.write)
    P.check_sources()
    say(f'# Faults made on purpose in run_tests.py (faults.py; fase1 and fase2 at commit {P.FNX_COMMIT[:8]}); everything MEASURED')
    FW.update({n: P.compile_program(n, os.path.join(a.work, 'programs')) for n in P.WITHOUT_M + P.WITH_M + P.OURS})
    veloce.libreria()
    for chip in P.CHIPS:
        P.READY[chip] = P.prepare_chip(chip, a.work)
    with concurrent.futures.ProcessPoolExecutor(os.cpu_count()) as pool:
        ok = instruction_faults(pool)
    ok = program_faults(a.work) and ok
    say(f'outcome: {"ALL CAUGHT" if ok else "SOME NOT CAUGHT"}')
    if a.write:
        with open(a.write, 'w') as f:
            f.write('\n'.join(LINES) + '\n')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
