#!/usr/bin/env python3
"""What the crossing costs on the whole CL (docs/rtl-fpga/cl-v4-clock/PIANO.md §5, test 7).   measure_crossing.py [--save] [--processes 4]
For the compiler: how long a row of a lot takes to go from the machine to the exchange and from the exchange to the machine, in ns and in cycles of
the cores, and the same for the credits. In cl-v4-exchange it is 0. For the host: a DMA of 4 and 8 KB, with the CL of cl-v4-exchange and with ours,
and the longest request on the PCIS port. MEASURED in Verilator, with the real programs, random phases and every crossing signal at times one cycle late."""
import argparse
import concurrent.futures
import ctypes
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
MHZ = ('250', '225', '200', '187.5')
WAYS = ('row, machine to exchange', 'credit, machine to exchange', 'row, exchange to machine', 'credit, exchange to machine')
JOBS = [('mirror', s) for s in range(12)] + [('dense', s) for s in range(0, 40, 4)]


def one(arg):
    """in a process of its own, because the environment decides mode and frequency"""
    mode, mhz, group, seed = arg
    code = f'import sys; sys.path.insert(0, {os.path.join(HERE, "bench")!r}); sys.path.insert(0, {HERE!r}); import measure_crossing as m; m.child({group!r}, {seed})'
    r = subprocess.run([sys.executable, '-c', code], capture_output=True, text=True, env=dict(os.environ, FNXK_MODE=mode, FNXK_MHZ=mhz, PYTHONDONTWRITEBYTECODE='1'))
    if r.returncode or 'RESULT' not in r.stdout:
        raise RuntimeError(f'{arg}: {(r.stdout + r.stderr)[-800:]}')
    return arg, [float(x) for x in r.stdout.split('RESULT')[1].split()]


def child(group, seed):
    import clock_cores as c
    machine, out = c.cl_cores.real_cores.Machine, []
    free = machine.__del__

    def note(m):
        if m.b and not out:
            w = (ctypes.c_double * 12)()
            if c.MODE == 'clocks':
                m.v.v_ways(m.b, w)
            longest = m.v.v_longest()
            out.extend([*w, longest, *(m.v.v_dma(m.b, n, k) for n in (4096, 8192) for k in (1, 0)), m.v.v_longest()])
        free(m)
    machine.__del__ = note
    r = c.one((group, seed))
    import gc
    gc.collect()
    assert not r[3] and out and min(out[13:17]) > 0, (r, out)
    print('RESULT', *out)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--save', action='store_true')
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    todo = [('clocks', f, g, s) for f in MHZ for g, s in JOBS] + [('base', '250', g, s) for g, s in JOBS]
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        list(pool.map(one, [('clocks', '200', *JOBS[0]), ('clocks', '200', *JOBS[1]), ('base', '250', *JOBS[0]), ('base', '250', *JOBS[1])]))     # these build
        res = list(pool.map(one, todo))
    lines = [f'# MEASURED in Verilator on {len(JOBS)} programs, the same for each frequency']
    of = lambda mode, mhz: [v for (m, f, _g, _s), v in res if (m, f) == (mode, mhz)]
    for i, name in enumerate(WAYS):
        lines.append(f'{name}:')
        for f in MHZ:
            v = of('clocks', f)
            n, total, worst = sum(x[3 * i] for x in v), sum(x[3 * i + 1] for x in v), max(x[3 * i + 2] for x in v)
            assert n > 500, (name, f, n)
            lines.append(f'  cores at {f:>5s} MHz: mean {total / n / 1000:5.1f} ns, worst {worst / 1000:5.1f} ns = {worst / 1e6 * float(f):4.1f} cycles of the cores ({int(n)} rows that found the queue empty)')
    lines.append('DMA on the PCIS port, cycles of 4 ns: write 4 KB, read 4 KB, write 8 KB, read 8 KB (mean); longest request in all the programs')
    for mode, f in [('base', '250'), *(('clocks', f) for f in MHZ)]:
        v = of(mode, f)
        lines.append(f'  {"cl-v4-exchange" if mode == "base" else f"cores at {f} MHz":20s} ' + ' '.join(f'{sum(x[k] for x in v) / len(v):6.0f}' for k in range(13, 17))
                     + f'; {max(x[17] for x in v):.0f} cycles = {max(x[17] for x in v) * 4 / 1000:.1f} us (the shell gives up at 8)')
    print('\n'.join(lines))
    if a.save:
        with open(os.path.join(HERE, 'results', 'crossing_cost.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(lines) + '\n')


if __name__ == '__main__':
    main()
