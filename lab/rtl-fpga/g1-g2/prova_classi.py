#!/usr/bin/env python3
"""Test of the classes of fuzz_comb.py (order, race, unstable): can they hide a wrong wrapper? In the wrapper of a seed that
fuzz_comb.py has already made, one bit of a node of an output is wrong only when some bits of a register have the value N,
with N from 0 to 255. Each run that differs from the chip must be WRONG; it exits with 1 if one has another class.

Usage: prova_classi.py --work DIR (the one of fuzz_comb.py) SEED:VARIANT:NODE:REGISTER ...
       for example  193:0:fnx_n_316:fnx_r_4  334:0:fnx_n_442:fnx_r_7  522:0:fnx_n_227:fnx_r_5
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


def lines(text):
    return '\n'.join(x for x in text.splitlines() if re.match(r'\d+ ', x))


def one(work, seed, v, node, register):
    d = os.path.join(work, f'classes{seed}v{v}')
    shutil.rmtree(d, ignore_errors=True)
    shutil.copytree(os.path.join(work, f's{seed}'), d)
    path = os.path.join(d, 'gen', 'guscio_fz.sv')
    text = open(path).read()
    text, n = re.subn(rf'(?m)^(  wire \[\d+:0\] {node} = )(.*);$', lambda m: '  int fnx_bad; initial if (!$value$plusargs("BAD=%d", fnx_bad)) '
                      f'fnx_bad = -1;\n{m[1]}({m[2]}) ^ ({register}[7:0] == fnx_bad);', text)
    assert n == 1
    open(path, 'w').write(text)
    lib = os.path.join(work, 'lib')
    b = subprocess.run(E.VL + ['-Mdir', 'obj', 'gen/guscio_fz.sv', 'gen/guscio_fz.cpp', *(os.path.join(E.HERE, x) for x in ('guscio_comune.cpp', 'nomi.cpp')),
                               f'tb{v}.sv', '-CFLAGS', f'-I{E.HERE}', '-CFLAGS', '-std=c++17', '-LDFLAGS', f'-L{lib}', '-LDFLAGS', '-lmotore',
                               '-LDFLAGS', f'-Wl,-rpath,{lib}'], capture_output=True, text=True, cwd=d)
    assert b.returncode == 0, b.stderr[-800:]
    real, known = E.build_run, {}

    def build_run(folder, name, *a):        # the runs of the chip are the same for each N
        if name not in known:
            kind, out = real(folder, name, *a)
            known[name] = kind, lines(out)
        return known[name]
    E.build_run = build_run
    chip, count = E.build_run(d, f'chip{v}', ['fz.v', f'tb{v}.sv'], [])[1], collections.Counter()
    for bad in range(-1, 256):
        x = subprocess.run([os.path.join(d, 'obj', 'Vtb'), f'+BAD={bad}'], capture_output=True, text=True, cwd=d)
        got = lines(x.stdout)
        kind = 'same' if got == chip else F.explained(d, v, chip, got)
        if bad < 0:
            right, right_class = got, kind
        else:
            count['as without the defect' if got == right else kind] += 1
    E.build_run = real
    print(f'seed {seed} variant {v}, {node}, without a defect: {right_class}; 256 defects: {dict(count)}', flush=True)
    return set(count) <= {'as without the defect', 'WRONG'} and count['WRONG'] > 0


if __name__ == '__main__':
    assert sys.argv[1] == '--work' and len(sys.argv) > 3, __doc__
    ok = [one(os.path.abspath(sys.argv[2]), int(s), int(v), n, r) for s, v, n, r in (x.split(':') for x in sys.argv[3:])]
    sys.exit(not all(ok))
