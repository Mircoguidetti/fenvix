"""Runs drills. Usage: run_drills.py [names] [--right] [--faults] [--cut] [--seeds 1] [--processes 3]
--right: on the right circuit, with every FPGA in the place of the real one and from both starts; --faults: each drill on the circuits it must see broken; --cut: the same without the ingredient"""
import argparse
import concurrent.futures
import time

import drills

STARTS = (65527, 32759)


def one(job):
    kind, name, fault, real, seed, run = job
    begin = time.time()
    seen, t = drills.run(name, fault=fault, real=real, seed=seed, run=run, cut=kind == 'cut')
    referee = t.b.referee() if t.b else (0, '')
    return job, seen and (seen.kind, seen.text), referee, t.b.cycle if t.b else 0, time.time() - begin


def jobs(names, a):
    for n in names:
        d = drills.DRILLS[n]
        for s in range(1, a.seeds + 1):
            for real in range(d.F) if a.places else (s % d.F,):
                for run in STARTS if a.places else (STARTS[s % 2],):
                    if a.right:
                        yield 'right', n, None, real, s, run
                    if a.right and a.cut:
                        yield 'cut', n, None, real, s, run
                    for f in d.sees if not a.right and real not in d.blind else ():
                        if a.faults:
                            yield 'faults', n, f, real, s, run
                        if a.cut:
                            yield 'cut', n, f, real, s, run


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('names', nargs='*')
    for x in ('right', 'faults', 'cut', 'places'):
        p.add_argument('--' + x, action='store_true')
    p.add_argument('--seeds', type=int, default=1)
    p.add_argument('--processes', type=int, default=3)
    a = p.parse_args()
    names = [n for n in drills.DRILLS if not a.names or any(x in n for x in a.names)]
    with concurrent.futures.ProcessPoolExecutor(a.processes) as e:
        for (kind, name, fault, real, seed, run), seen, referee, cycles, seconds in e.map(one, jobs(names, a)):
            good = (seen is not None) if kind == 'faults' else seen is None and bool(fault or not referee[0] or drills.DRILLS[name].nowhere)
            print('ok ' if good else 'BAD', kind, name, f'[{fault}]' if fault else '', f'real {real} seed {seed} run {run}:', f'{seen[0]}: {seen[1][:170]}' if seen else 'nothing seen',
                  f'| referee: {referee[1][:100]}' if referee[0] else '', f'({cycles} cycles, {seconds:.1f} s)', flush=True)
