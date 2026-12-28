"""The operations that nomi.cpp calculates for the address of a read done one cycle before, against the table of the FNX-IR (fase1/fnxir/ops.py): each one
with random and special values, at the widths around 1, 16, 32, 64, 96 bits and at random ones. An operation of the table that nomi.cpp does not
know is an error. Usage: venv/bin/python -I prova_operations.py WORK"""
import collections
import os
import random
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'fase1', 'fnxir'))
from ops import OPS  # noqa: E402

ONE_BIT = {'eq', 'ne', 'ult', 'ule', 'ugt', 'uge', 'slt', 'sle', 'sgt', 'sge'}
WIDTHS = [1, 2, 3, 15, 16, 17, 31, 32, 33, 63, 64, 65, 95, 96, 97, 130]


def main():
    work, r = os.path.abspath(sys.argv[1]), random.Random(1)
    os.makedirs(work, exist_ok=True)
    exe = os.path.join(work, 'operations')
    subprocess.run(['g++', '-std=c++17', '-O1', '-fsanitize=address,undefined', '-fno-sanitize-recover=all', f'-I{HERE}/../g1-g2', os.path.join(HERE, 'operations.cpp'),
                    os.path.join(HERE, '..', 'fase2', 'modello', 'motore.cpp'), '-o', exe], check=True)

    def value(w):
        k = r.randrange(6)
        return [0, 1, (1 << w) - 1, 1 << (w - 1), r.getrandbits(w), r.getrandbits(min(w, 5))][k] & (1 << w) - 1
    cases, count = [], collections.Counter()
    for op, (_n, _k, f) in OPS.items():
        if op in ('const', 'memr'):         # a constant is in the text, and there is no memory in an address
            continue
        for _ in range(3000):
            w = r.choice(WIDTHS) if r.random() < .8 else r.randint(1, 200)
            to, number = w, 0
            if op in ONE_BIT:
                to, ws = 1, [w, w]
            elif op == 'mux':
                ws = [1, w, w]
            elif op == 'extract':
                number, ws = r.randrange(w), [w]
                to = r.randint(1, w - number)
            elif op == 'concat':
                ws = [r.choice(WIDTHS) for _ in range(r.randint(1, 5))]
                to = sum(ws)
            elif op == 'repl':
                ws = [r.choice(WIDTHS[:9])]
                to = ws[0] * r.randint(1, 9)
            else:
                ws = [w, w]
            a = [value(x) for x in ws]
            if op.startswith('sh') and r.random() < .7:
                a[1] = r.randint(0, w + 2) & (1 << w) - 1
            cases.append((f'{op} {to} {number} ' + ' '.join(f'{x} {v:x}' for x, v in zip(ws, a)), f(to, ws, a, [number])))
            count[op] += 1
    got = subprocess.run([exe], input='\n'.join(c for c, _v in cases) + '\n', capture_output=True, text=True)
    lines = got.stdout.split()
    bad = [(c, f'{v:x}', x) for (c, v), x in zip(cases, lines) if int(x, 16) != v]
    for x in bad[:5]:
        print('WRONG:', *x)
    print(f'{len(count)} operations, {len(cases)} cases, {len(bad)} different; exit {got.returncode} {got.stderr[-300:]}')
    sys.exit(bool(bad or got.returncode or len(lines) != len(cases)))


if __name__ == '__main__':
    main()
