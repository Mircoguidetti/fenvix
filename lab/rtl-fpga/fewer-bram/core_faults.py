#!/usr/bin/env python3
"""The faults of core-v4/guasti4.py, each in a Python of its own.   core_faults.py ROOT [--part 0/4] [--processes 4]       ROOT: the copy, or the repository
guasti4.py forks from a process with threads: on 25/12 its four children stood still together for two hours, and the same four faults, alone, were caught in
3 minutes. Here every fault is a new process with a limit of time. rc 1 if a fault is not caught, or if the tests do not pass without faults (part 0)."""
import argparse
import json
import multiprocessing.pool
import os
import subprocess
import sys
import time

ONE = 'import json, sys; import guasti4; print("RESULT " + json.dumps(guasti4.uno(json.loads(sys.argv[1]))))'
LIMIT = 2400


def run(folder, name):
    """(name, the test that catches it or None, what it says, seconds)"""
    t0 = time.time()
    try:
        r = subprocess.run([sys.executable, '-c', ONE, json.dumps(name)], cwd=folder, capture_output=True, text=True, timeout=LIMIT)
    except subprocess.TimeoutExpired:
        return name, None, f'STOPPED after {LIMIT} s', time.time() - t0
    last = [x for x in r.stdout.splitlines() if x.startswith('RESULT ')]
    return json.loads(last[-1][7:]) if last else (name, None, f'NO RESULT, rc {r.returncode}: {r.stderr[-300:]}', time.time() - t0)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('root')
    a.add_argument('--part', default='0/1')
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    folder = os.path.join(os.path.abspath(a.root), 'lab', 'rtl-fpga', 'core-v4')
    code = 'import json, guasti4; [guasti4.sorgente(n) for n in guasti4.GUASTI]; print(json.dumps([*guasti4.GUASTI]))'
    every = json.loads(subprocess.run([sys.executable, '-c', code], cwd=folder, capture_output=True, text=True, check=True).stdout)
    part, parts = map(int, a.part.split('/'))
    names, t0, wrong = every[part::parts], time.time(), []
    with multiprocessing.pool.ThreadPool(a.processes) as pool:
        for name, by, said, s in pool.imap_unordered(lambda n: run(folder, n), ([None] if part == 0 else []) + names):
            good = bool(by) if name else not by and not said
            if not good:
                wrong.append(name or 'no fault')
            print(f'{"ok   " if good else "WRONG"} {name or "no fault, every test must pass"}: {by or ""} {said[:160]}  ({s:.0f} s)', flush=True)
    print(f'{len(names) - len([w for w in wrong if w != "no fault"])} faults caught of {len(names)}, part {a.part} of {len(every)}, {time.time() - t0:.0f} s; wrong: {wrong}')
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
