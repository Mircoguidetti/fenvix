#!/usr/bin/env python3
"""Do the lane and its crossings slow the core down, and how much room do they take? Yosys, not Vivado: ESTIMATED (PIANO.md §4, rules written before).
   clock_yosys.py [--save] [--only 'NAME;...'] [--processes 4]           rc 1 if a new piece is slower than the yardstick
The yardstick of the plan is the core v4 with 5 stages as it was then, before its calculation went into a cycle of its own (26/12, docs/rtl-fpga/clock-250/PIANO-2.md): YARDSTICK. corsia.v is the data path that Vivado measured alone (margin 0.399 ns on 4)."""
import argparse
import multiprocessing
import os
import shutil
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(HERE, '..', 'core-v4-shell'), os.path.join(HERE, '..', 'core-v4-shell', 'aws')]
import stima_yosys as S  # noqa: E402
import tempi_yosys as T  # noqa: E402

LANE = ['lab/rtl-fpga/lane-circuit/rtl/fnx5_lane.sv', 'lab/rtl-fpga/lane-circuit/rtl/fnx5_crossing.sv']
CORE = [f for f in S.V4 if '/core-v4/rtl/' in f or 'rf_diviso' in f or 'fnx_nodo' in f]
SMALL = '-GL=5 -GNX=3 -GNY=2 -GHR=1 -GDP=3 -GDT=2 -GXF=256'
NEW = ('g_lane.', 'u_lane.', 'u_to_lane.', 'u_from_lane.', 'lane_v', 'lane_rd', 'lane_val', 'lane_two', 'lane_port', 'tol_v', 'tol_port', 'e_lane')
# name: (files, module, parameters, is it a new piece)
P = {
    'core, 5 stages': (CORE, 'fnx4_core', '-GL=5 -GXF=256', False),
    'corsia.v': (['lab/rtl-fpga/corsia-calendario/registri/corsia.v'], 'corsia', '-GLF=4', False),
    'core, 5 stages, sends to the lane': (CORE, 'fnx4_core', '-GL=5 -GXF=256 -GLANE=306', True),
    'lane': (LANE, 'fnx5_lane', '-GNX=18', True),
    'cores to lane, 306': (LANE, 'fnx5_to_lane', '-GN=306', True),
    'lane to cores, 18 x 17': (LANE, 'fnx5_from_lane', '-GNX=18 -GNY=17', True),
    'machine 3 x 2': (CORE, 'fnx4_macchina', SMALL, False),
    'machine 3 x 2 with lane': (CORE + LANE, 'fnx4_macchina', SMALL + ' -GLANE=1', True),
}


YARDSTICK = (4.72, 5.42, 6.12)                                      # ns with 0.2, 0.3, 0.4 ns of wire: results/clock-yosys.txt of commit 55562f7e2


def said(x):
    return T.detto(x) if isinstance(x, tuple) else str(x)


def one(name):
    files, module, par, _new = P[name]
    t0, d = time.time(), tempfile.mkdtemp(prefix='lane-yosys-')
    try:
        S.sintetizza(d, files, module, par)
        r = T.rete(os.path.join(d, 'b.json'), module)
        whole = module == 'fnx4_macchina'
        group = (lambda chi: 'new' if any(x in n for n in chi[1] for x in NEW) else 'old') if whole else (lambda chi: '')
        kind = (lambda a, b: 'new' if 'new' in (a, b) else 'old') if whole else (lambda a, b: '')
        paths = [T.peggiori(r, wire, group, kind) for wire in T.FILI]
        size = S.conta(open(os.path.join(d, 'b.stat'), encoding='utf-8').read())
    finally:
        shutil.rmtree(d, ignore_errors=True)
    return name, size, paths, time.time() - t0


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--save', action='store_true')
    a.add_argument('--only')
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    names = [n for n in P if not a.only or n in a.only.split(';')]
    out, got = [], {}
    with multiprocessing.get_context('fork').Pool(a.processes) as pool:
        for name, size, paths, secs in pool.imap_unordered(one, sorted(names, key=lambda n: 'machine' not in n), chunksize=1):
            got[name] = size, paths
            print(f'{name}: {secs:.0f} s', flush=True)
    out.append('piece'.ljust(36) + ''.join(f'{v:>8s}' for v in S.VOCI))
    out += [n.ljust(36) + ''.join(f'{got[n][0][v]:8g}' for v in S.VOCI) for n in names]
    out += ['', 'longest path, ns, with 0.2 / 0.3 / 0.4 ns of wire at every step; in brackets, times the core with 5 stages of today']
    base = [p[''][0] for p in got['core, 5 stages'][1]] if 'core, 5 stages' in got else None
    slow = []
    for n in names:
        paths = got[n][1]
        for kind in sorted(paths[0]):
            t = [p[kind] for p in paths]
            ratio = max(x[0] / b for x, b in zip(t, base)) if base else 0
            over = max(x[0] / y for x, y in zip(t, YARDSTICK))
            if P[n][3] and kind != 'old' and over > 1 + 1e-3:
                slow.append(f'{n} {kind} {over:.3f}')
            out.append(f'{(n + " " + kind).ljust(36)}' + ' / '.join(f'{x[0]:.2f}' for x in t) + f'  ({ratio:.3f})  ' +
                       '; '.join(dict.fromkeys(f'{x[1]} levels, {said(x[2])} -> {said(x[3])}' for x in t)))
    out.append(f'yardstick, the core with 5 stages before the split: {" / ".join(f"{x:.2f}" for x in YARDSTICK)}')
    out.append('SLOWER THAN THE YARDSTICK: ' + ', '.join(slow) if slow else 'no new piece is slower than the yardstick')
    print('\n'.join(out))
    if a.save:
        os.makedirs(os.path.join(HERE, 'results'), exist_ok=True)
        with open(os.path.join(HERE, 'results', 'clock-yosys.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(out) + '\n')
    sys.exit(bool(slow))


if __name__ == '__main__':
    main()
