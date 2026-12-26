"""Builds the circuit with each of the 106 faults (and the right one), so that the drills only run. Usage: build_all.py [--processes 2]"""
import argparse
import concurrent.futures

import board
import shape

if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('--processes', type=int, default=2)
    a = p.parse_args()
    with concurrent.futures.ProcessPoolExecutor(a.processes) as e:
        jobs = {e.submit(shape.build, x): x for x in (None, *board.HIDDEN)}
        for j in concurrent.futures.as_completed(jobs):
            print(jobs[j], 'built' if not j.exception() else f'NOT BUILT: {j.exception()}', flush=True)
