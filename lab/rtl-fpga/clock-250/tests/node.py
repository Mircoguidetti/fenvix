#!/usr/bin/env python3
"""The node of the network without the division is the one of today: every number of a core on every input, in every place of the grid. node.py [--faults] [--only 18x17 ...]        about 8 minutes, nearly all to build
A fault in the new file must be seen by at least one grid; what the grids of powers of 2 do not see says why the others are here."""
import concurrent.futures
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
OLD, NEW = (os.path.join(HERE, *p, 'fnx_nodo.sv') for p in (('..', '..', 'fase3', 'rtl'), ('..', 'rtl')))
GRIDS = ((8, 8), (12, 8), (16, 16), (18, 17), (17, 18), (18, 18), (19, 14), (1, 4), (4, 1))
FAULTS = {'the rest of the low bits': ('8\'(k % NX)', '8\'(k & (NX - 1))'), 'the high bits forgotten': ('(X + NX - (64 * k) % NX) % NX', 'X'), 'the last column of a row': ('int\'(d) >= (Y + 1) * NX', 'int\'(d) > (Y + 1) * NX'),
          'the first column of a row': ('int\'(d) < Y * NX', 'int\'(d) <= Y * NX'), 'the column looked at on the y input': ('ya = iy_v && !serve_y(iy_dst)', 'ya = iy_v && qui(iy_dst)'),
          'the core after this one': ('== Y * NX + X;', '== Y * NX + X + 1;'), 'from x to y without looking at the core': ('xy = ix_v && !serve_x(ix_dst) && !qui(ix_dst)', 'xy = ix_v && !serve_x(ix_dst)')}


def run(grid, fault=None):
    with open(OLD) as f, open(NEW) as g:
        old, new = f.read(), g.read()
    if fault:
        a, b = FAULTS[fault]
        assert new.count(a) == 1, fault
        new = new.replace(a, b)
    with tempfile.TemporaryDirectory() as d:
        for n, t in (('old.sv', old.replace('module fnx_nodo', 'module old_nodo')), ('new.sv', new)):
            with open(os.path.join(d, n), 'w') as f:
                f.write(t)
        r = subprocess.run(['verilator', '--cc', '--exe', '--build', '-j', '1', '-O3', '-CFLAGS', '-O1', '--top-module', 'node', '-Wno-fatal', f'-GNX={grid[0]}', f'-GNY={grid[1]}', '-Mdir', d + '/o', d + '/old.sv', d + '/new.sv',
                            os.path.join(HERE, 'node.sv'), os.path.join(HERE, 'node.cpp')], capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(r.stderr[-1500:])
        r = subprocess.run([d + '/o/Vnode', str(grid[0])], capture_output=True, text=True)
        return r.returncode == 0, r.stdout.strip()


def main():
    good, only = True, [x for x in sys.argv[1:] if 'x' in x]
    grids = [g for g in GRIDS if not only or f'{g[0]}x{g[1]}' in only]
    with concurrent.futures.ThreadPoolExecutor(4) as ex:
        for g, (ok, said) in zip(grids, ex.map(run, grids)):
            good &= ok
            print('ok   ' if ok else 'WRONG', f'{g[0]} x {g[1]}: {said}', flush=True)
        if '--faults' in sys.argv:
            few = ((8, 8), (18, 3))
            jobs = [(f, g) for f in FAULTS for g in few]
            seen = dict(zip(jobs, ex.map(lambda j: not run(j[1], j[0])[0], jobs)))
            for f in FAULTS:
                by = [f'{g[0]} x {g[1]}' for g in few if seen[f, g]]
                good &= bool(by)
                print('ok   ' if by else 'WRONG', f'fault, {f}: seen by {", ".join(by) or "none"}')
    print('THE SAME' if good else 'NOT PASSED')
    return not good


if __name__ == '__main__':
    sys.exit(main())
