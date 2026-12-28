#!/usr/bin/env python3
"""With 3 and 4 stages the core is the one of before the split (`SPLIT` = 0): the same network of cells, compared by lane-circuit/same_net.py.
   same_core.py            rc 1 if a network is another one. The last line is the check of the check: with 5 stages the two must be different"""
import multiprocessing
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(HERE, '..', '..', 'lane-circuit')]
import same_net  # noqa: E402

BEFORE = '1db53d2bc'
CORE = [f for f in same_net.CORE if os.path.basename(f) in ('fnx4_core.sv', 'fnx4_alu.sv') or 'rf_diviso' in f]
FORMS = [(n, m, k) for n in (3, 4) for m in (1, 0) for k in (0, 12)] + [(5, 1, 12)]


def one(a):
    (stages, memory, lane), commit = a
    return same_net.network(CORE, 'fnx4_core', f'-GL={stages} -GMEM={memory} -GLANE={lane} -GP=4096 -GCP=256 -GXF=512', commit)[0::2]


def main():
    jobs = [(f, c) for f in FORMS for c in (None, BEFORE)]
    with multiprocessing.get_context('fork').Pool(3) as pool:
        got = dict(zip(jobs, pool.map(one, jobs, chunksize=1)))
    bad = 0
    for f in FORMS:
        (now, n), (old, o) = got[f, None], got[f, BEFORE]
        wanted = (now == old) == (f[0] < 5)
        bad += not wanted
        print('ok   ' if wanted else 'WRONG', f'{f[0]} stages, memory {f[1]}, lane {f[2]}: {n} cells, before {o}: {"the same network" if now == old else "another network"}')
    return bad


if __name__ == '__main__':
    sys.exit(bool(main()))
