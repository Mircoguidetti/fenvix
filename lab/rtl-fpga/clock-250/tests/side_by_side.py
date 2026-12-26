#!/usr/bin/env python3
"""The new collection, delivery and bridge beside those of today, cycle by cycle, with the same random inputs (collection.sv, delivery.sv, bridge.sv).
   side_by_side.py [collection|delivery|bridge] [--faults] [--sizes 4:1,20:2] [--seeds 4] [--processes 4]
Without a name, all. --faults: a wrong line at a time in the new file, each must be seen by at least one size and seed."""
import argparse
import concurrent.futures
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
import faults  # noqa: E402

FILES = {'collection': ('core-v4/rtl', 'fnx4_raccolta', 'module fnx4_raccolta '), 'delivery': ('core-v4/rtl', 'fnx4_consegna', 'module fnx4_consegna '),
         'bridge': ('core-v4-shell/rtl', 'fnx4_cl', 'module fnx_cl ')}
SIZES = ((4, 1), (20, 2), (64, 2), (324, 2), (6, 3), (1, 2), (33, 3), (13, 2), (325, 2))      # cores, DT. The last two: the queues of a machine with the lane, 4 x 3 + 1 and 18 x 18 + 1


def build(what, size, folder, fault=None):
    where, module, name = FILES[what]
    with open(os.path.join(LAB, where, module + '.sv'), encoding='utf-8') as f, open(os.path.join(HERE, '..', 'rtl', module + '.sv'), encoding='utf-8') as g:
        old, new = f.read(), g.read()
    assert old.count(name) == 1, name
    if fault:
        a, b = faults.FAULTS[what][fault]
        assert new.count(a) == 1, f'{fault}: this text is there {new.count(a)} times: {a}'
        new = new.replace(a, b)
    for n, t in (('old.sv', old.replace(name, 'module old_' + name.split('_')[1])), ('new.sv', new)):
        with open(os.path.join(folder, n), 'w', encoding='utf-8') as f:
            f.write(t)
    bridge = what == 'bridge'                                        # no sizes there, and a fake machine
    size = [] if bridge else [f'-GN={size[0]}', f'-GDT={size[1]}']
    r = subprocess.run(['verilator', '--binary', '--timing', '-j', '1', '-O3', '-CFLAGS', '-O1', '--top-module', 'bench', '-Wno-fatal', '-Wno-lint', '--x-assign', 'unique', '--x-initial', 'unique', *size,
                        '-Mdir', os.path.join(folder, 'o'), os.path.join(folder, 'old.sv'), os.path.join(folder, 'new.sv'), os.path.join(HERE, what + '.sv'),
                        *[os.path.join(LAB, 'core-v4-shell', 'banco', 'macchina_finta.sv')] * bridge], capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(f'{what} {size} {fault}: ' + r.stderr[-1500:])
    return os.path.join(folder, 'o', 'Vbench')


def play(exe, seed, turns):
    r = subprocess.run([exe, f'+seed={seed}', f'+turns={turns}', '+verilator+rand+reset+2', f'+verilator+seed+{seed}'], capture_output=True, text=True, timeout=1800)
    lines = [x.strip() for x in r.stdout.splitlines() if 'SAME' in x or 'WRONG' in x]
    return r.returncode == 0 and bool(lines) and lines[-1].startswith('SAME'), '\n      '.join(lines) or r.stdout[-300:] + r.stderr[-300:]


def job(j):
    what, size, seeds, turns, fault = j
    with tempfile.TemporaryDirectory() as d:
        exe = build(what, size, d, fault)
        out = []
        for s in seeds:
            out.append(play(exe, s, turns))
            if fault and not out[-1][0]:
                break
        return out


def main():
    a = argparse.ArgumentParser()
    a.add_argument('what', nargs='?', choices=FILES)
    a.add_argument('--faults', action='store_true')
    a.add_argument('--fault', help='only the faults with this text in the name')
    a.add_argument('--sizes')
    a.add_argument('--seeds', type=int, default=3)
    a.add_argument('--turns', type=int, default=40)
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    good = True
    seeds = range(1, a.seeds + 1)
    with concurrent.futures.ThreadPoolExecutor(a.processes) as ex:
        for what in [a.what] if a.what else FILES:
            sizes = [(0, 0)] if what == 'bridge' else [tuple(map(int, x.split(':'))) for x in a.sizes.split(',')] if a.sizes else SIZES
            if not (a.faults or a.fault):
                for size, out in zip(sizes, ex.map(job, [(what, s, seeds, a.turns, None) for s in sizes])):
                    for ok, said in out:
                        good &= ok
                        print('ok   ' if ok else 'WRONG', what, said, flush=True)
                continue
            few = sizes if a.sizes or what == 'bridge' else ((20, 2), (6, 3))
            seen = {}
            names = [f for f in faults.FAULTS[what] if (a.fault or '') in f]
            for size in few:                                         # the second size only for what the first does not see
                left = [f for f in names if f not in seen]
                for f, out in zip(left, ex.map(job, [(what, size, seeds, a.turns, f) for f in left])):
                    if not out[-1][0]:
                        seen[f] = (f'{size[0]} cores, DT {size[1]}: ' if size[0] else '') + out[-1][1].splitlines()[0][:140]
            for f in names:
                good &= f in seen
                print('ok   ' if f in seen else 'WRONG', f'{what}, fault, {f}: {seen.get(f, "not seen")}', flush=True)
    print('ALL AS IT SHOULD BE' if good else 'NOT PASSED')
    return not good


if __name__ == '__main__':
    sys.exit(main())
