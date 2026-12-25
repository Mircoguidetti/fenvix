#!/usr/bin/env python3
"""Test of the classes of fuzz_comb.py (order, unstable): can they hide a wrong wrapper? In the wrapper of a seed a defect is
put, and each run whose lines are not those of the wrapper without it must be WRONG. Two kinds of defect:
  SEED:VARIANT:NODE:REGISTER  one bit of a node of an output is wrong only when some bits of a register have the value N, for
                              N from 0 to 255
  SEED:VARIANT:early          the registers and the outputs change with `=` at the edge, not with `<=`: a bench that reads at
                              the edge can get the new value, and at the end of the instant every value is right
It exits with 1 if a run has another class, or if a defect is never seen.

Usage: prova_classi.py --work DIR [DEFECT ...]     (without defects, those of ALL; the seeds that DIR does not have are made
                                                    with fuzz_comb.py, about a minute each)
"""
import collections
import os
import re
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fuzz_comb as F  # noqa: E402
E = F.E
ALL = ['193:0:fnx_n_316:fnx_r_4', '334:0:fnx_n_442:fnx_r_7', '522:0:fnx_n_227:fnx_r_5', '193:0:early', '22:1:early', '554:2:early']
FLAG = '  int fnx_bad; initial if (!$value$plusargs("BAD=%d", fnx_bad)) fnx_bad = -1;\n'


def lines(text):
    return '\n'.join(x for x in text.splitlines() if re.match(r'\d+ ', x))


def with_defect(text, where):
    if where != ['early']:
        node, register = where
        text, n = re.subn(rf'(?m)^(  wire \[\d+:0\] {node} = )(.*);$', lambda m: f'{FLAG}{m[1]}({m[2]}) ^ ({register}[7:0] == fnx_bad);', text)
        assert n == 1
        return text, range(256)
    i = text.index('  always @(posedge clk) begin\n    if (fnx_g == null)')
    j = text.index('\n  end\n', i)
    block, n = re.subn(r'(?m)^    ((?:if \(\w+\) )?)(\w+(?:\[\w+\])?) <= (fnx_t_\w+);$', r'    \1if (fnx_bad < 0) \2 <= \3; else \2 = \3;', text[i:j])
    assert n
    return text[:i] + FLAG + block + text[j:], range(1)


def one(work, name):
    seed, v, *where = name.split(':')
    if not os.path.exists(os.path.join(work, f's{seed}', 'gen', 'guscio_fz.sv')):
        # its exit code is 1 too when no variant is `same`; a wrapper that is not there stops the copy below
        subprocess.run([sys.executable, '-I', F.__file__, '--genera', os.path.join(E.HERE, 'genera.py'), '--work', work, '--seeds', f'{seed}:{seed}'])
    d = os.path.join(work, 'classes-' + name.replace(':', '-'))
    shutil.rmtree(d, ignore_errors=True)
    shutil.copytree(os.path.join(work, f's{seed}'), d)
    path = os.path.join(d, 'gen', 'guscio_fz.sv')
    text, values = with_defect(open(path).read(), where)
    open(path, 'w').write(text)
    lib = os.path.join(work, 'lib')
    b = subprocess.run(E.VL + ['-Mdir', 'obj', 'gen/guscio_fz.sv', 'gen/guscio_fz.cpp', *(os.path.join(E.HERE, x) for x in ('guscio_comune.cpp', 'nomi.cpp')),
                               f'tb{v}.sv', '-CFLAGS', f'-I{E.HERE}', '-CFLAGS', '-std=c++17', '-LDFLAGS', f'-L{lib}', '-LDFLAGS', '-lmotore',
                               '-LDFLAGS', f'-Wl,-rpath,{lib}'], capture_output=True, text=True, cwd=d)
    assert b.returncode == 0, b.stderr[-800:]
    real, known = E.build_run, {}

    def build_run(folder, what, *a):        # the runs of the chip are the same for each N
        if what not in known:
            kind, out = real(folder, what, *a)
            known[what] = kind, lines(out)
        return known[what]
    E.build_run = build_run
    chip, count = E.build_run(d, f'chip{v}', ['fz.v', f'tb{v}.sv'], [])[1], collections.Counter()
    for bad in range(-1, len(values)):
        x = subprocess.run([os.path.join(d, 'obj', 'Vtb'), f'+BAD={bad}'], capture_output=True, text=True, cwd=d)
        got = lines(x.stdout)
        kind = 'same' if got == chip else F.explained(d, int(v), chip, got)
        if bad < 0:
            right, right_class = got, kind
        else:
            count['as without the defect' if got == right else kind] += 1
    E.build_run = real
    print(f'{name}: without a defect {right_class}; runs with a defect {dict(count)}', flush=True)
    return right_class != 'WRONG' and set(count) <= {'as without the defect', 'WRONG'} and count['WRONG'] > 0


if __name__ == '__main__':
    assert sys.argv[1:2] == ['--work'] and len(sys.argv) > 2, __doc__
    os.makedirs(sys.argv[2], exist_ok=True)
    ok = [one(os.path.abspath(sys.argv[2]), x) for x in sys.argv[3:] or ALL]
    print('every run that differs is WRONG' if all(ok) else 'NOT AS EXPECTED')
    sys.exit(not all(ok))
