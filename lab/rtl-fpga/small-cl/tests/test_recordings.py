#!/usr/bin/env python3
"""Proof 1 of the assignment: every program, recorded for the one shape, replayed with the real FPGA at every number, 24 rounds from run 65527 (the 16 bits wrap) and 24 from
32759 (the top bit changes). The circuit is the v4 machine with its exchange (f2-exchange-prep/tests/record_replay.py), one clock; the whole top is in on_the_circuit.py.
Usage: test_recordings.py [--processes 4] [--only TEXT]                about 20 minutes with 4 processes"""
import argparse
import concurrent.futures
import os
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import record  # noqa: E402
import shaped  # noqa: E402

ROUNDS, STARTS = 24, (65527, 32759)


def one(kind, seed, n, first):
    rr = shaped.load()
    with tempfile.TemporaryDirectory() as folder:
        rec = rr.Recorded(folder, kind, seed, n, record.VCYCLES)
        for real in rec.busy:
            rounds, error = rr.Replay(rec, real, seed * 10 + real).many(ROUNDS, first)
            print(f'REPLAY|{kind} {seed}|{rec.n} FPGAs|real {real}|from {first}|{rounds} of {ROUNDS}|{error}', flush=True)


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--one', nargs=4)
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('--only', default='')
    a = p.parse_args()
    if a.one:
        return one(a.one[0], *map(int, a.one[1:]))

    def child(job):
        t = time.time()
        r = subprocess.run([sys.executable, os.path.abspath(__file__), '--one', *map(str, job)], capture_output=True, text=True)
        return job, r, time.time() - t
    jobs = [(*x, first) for x in record.programs() if a.only in f'{x[0]} {x[1]}' for first in STARTS]
    good = bad = 0
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        for job, r, t in pool.map(child, jobs):
            said = [x.split('|') for x in r.stdout.splitlines() if x.startswith('REPLAY|')]
            right = [x for x in said if x[5] == f'{ROUNDS} of {ROUNDS}' and not x[6]]
            why = shaped.wrong_shape(r.stdout) if r.returncode == 0 else r.stderr[-1500:]
            if not said and not why:
                why = 'nothing has been replayed'
            good, bad = good + len(right), bad + len(said) - len(right) + bool(why)
            print(f"{'NO' if why or len(right) != len(said) else 'ok'} {' '.join(map(str, job[:3]))} from {job[3]} ({t:.0f} s): real one {' '.join(x[3][5:] for x in right)} {why}"
                  + ''.join('\n   ' + ' '.join(x) for x in said if x not in right), flush=True)
    print(f'{good} replays right, {bad} wrong')
    return bool(bad) or not good


if __name__ == '__main__':
    raise SystemExit(main())
