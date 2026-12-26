"""Builds the circuit with each of the 106 faults (and the right one), and the few for the drills with slower cores, so that the drills only run. Usage: build_all.py [--processes 2]"""
import argparse
import concurrent.futures

import board
import drills
import refute  # noqa: F401  it adds its own to drills.DRILLS
import shape

if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('--processes', type=int, default=2)
    a = p.parse_args()
    with concurrent.futures.ProcessPoolExecutor(a.processes) as e:
        slower = sorted({f for n, d in drills.DRILLS.items() if n.startswith('clocks_') for f in (*d.sees, *getattr(d, 'against', ()))})
        jobs = {e.submit(shape.build, x): x for x in (None, *board.HIDDEN)}
        jobs.update({e.submit(shape.build, x, True): f'{x}, slower cores' for x in (None, *slower)})
        for j in concurrent.futures.as_completed(jobs):
            print(jobs[j], 'built' if not j.exception() else f'NOT BUILT: {j.exception()}', flush=True)
