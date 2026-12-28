"""Fixed fingerprints of what this compiler makes today, on hundreds of small chips: a program that comes out must come out the same, byte for byte.

    python fingerprints.py [--write] [--processes 4] [--only SEED ...]           five minutes with 4 processes; exit code 1 when anything differs

Every line of fingerprints.txt is a case: its number, `program` or `refused`, the fingerprint of the program (document, instruction words, lane file, state
removed), the one of the report (without the seconds), and whether it goes down in levels because of the registers. Who is right is said by `tests.py`; this says that
nothing has changed. lr10 is too big for here: `github/golden_lr10.txt` holds the fingerprints of its files, `github/lr10.sh` prints them.
After a change made on purpose: `--write`, and say in the commit which lines changed and why. A line that goes from `refused` to `program` is a chip that is
accepted now; the first fingerprint of a `program` must not change.

The options are written here, not taken from `tests.py`, so a new proof does not move them.
"""
import argparse
import concurrent.futures as cf
import hashlib
import json
import multiprocessing
import os
import random
import re
import sys
import types

import lane
import circuits
import compile_multi as C
import images
import lane_choice

FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fingerprints.txt')
CASES = 2000
SEARCHES = (types.SimpleNamespace(rounds=3, step_rounds=1, steps=6, patience=3, native=None),
            types.SimpleNamespace(rounds=3, step_rounds=1, steps=2, patience=2, native=lane_choice.Options(5, 20, 2, 5, 2)))


def case(seed):
    """-> (chip, FPGAs, options, keep the dead state?)"""
    r, with_lane = random.Random(f'golden {seed}'), seed % 2 == 1
    f = circuits.circuit(5000 + seed)
    NX, NY = r.choice([(1, 1), (2, 1), (2, 2), (3, 2), (4, 3)])
    if seed % 5 == 0 and f.mems:
        f = f.with_images({d['nome']: images.Image({i: r.getrandbits(d['larghezza']) for i in range(d['profondita'])}, r.random() < .5) for d in f.mems.values() if r.random() < .8})
    L = r.choice([5, 5, 9, 14])
    o = C.Options(NX, NY, r.choice([n for n in (1, 2, 4) if n <= NX * NY]), r.sample(range(1, 6), r.choice([1, 2, 3])), r.choice([1, 20, 60, 150, 400]), L, r.choice([2, 4]), r.choice([1, 4]),
                  with_lane, r.choice([0, 3]), r.choice([1, 3, 7]), transport=5, network=r.choice([256, 256, 24, 12, 8, 6, 5, 4, 3]), search=r.choice(SEARCHES))
    return f, r.choice([1, 2, 2, 3, 4, 8]), o, seed % 3 > 0


def fingerprint(seed):
    """-> the line of fingerprints.txt"""
    f, F, o, keep = case(seed)
    said, h = [], hashlib.sha256()
    short = lambda text: hashlib.sha256(text.encode()).hexdigest()[:16]
    try:
        p = C.compile_chip(f, F, o, keep_dead_state=keep, tell=said.append)
    except C.CompileError as e:
        return f'{seed} refused {short(str(e))} {" ".join(str(e).split())[:90]}'
    report = {k: x for k, x in p.report.items() if k != 'seconds'}
    for x in (json.dumps(p.doc), json.dumps([[*k, *w] for k, w in sorted(p.words.items())]), p.data, json.dumps(p.removed)):
        h.update(x if isinstance(x, bytes) else x.encode())
        h.update(b'|')
    down = any(re.match(r'\d+ levels: .*registers: core', x) for x in said)
    return f'{seed} program {h.hexdigest()[:16]} report {short(json.dumps(report))} {p.report["cycles"]} cycles' + ', other seeds' * bool(p.report['refused']) + ', fewer levels for the registers' * down


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--write', action='store_true')
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--only', type=int, nargs='+')
    x = a.parse_args()
    if x.write and x.only:
        a.error('--write makes all the lines')
    lane.library()                                          # built once, not by every process
    with cf.ProcessPoolExecutor(x.processes, mp_context=multiprocessing.get_context('spawn')) as pool:
        lines = list(pool.map(fingerprint, x.only or range(CASES), chunksize=4))
    for what in ('program', 'refused', 'other seeds', 'fewer levels for the registers'):
        print(f'{sum(what in s for s in lines)} {what}')
    if x.write:
        with open(FILE, 'w', encoding='utf-8') as h:
            h.write('\n'.join(lines) + '\n')
        return 0
    with open(FILE, encoding='utf-8') as h:
        known = {s.split(' ', 1)[0]: s for s in h.read().splitlines()}
    changed = [(known.get(s.split(' ', 1)[0]), s) for s in lines if known.get(s.split(' ', 1)[0]) != s]
    for old, new in changed:
        print(f'CHANGED\n  {old}\n  {new}')
    if not x.only and len(known) != len(lines):
        print(f'{len(known)} cases in {FILE}, {len(lines)} here')
        return 1
    print(f'{len(lines)} cases, {len(changed)} changed')
    return int(bool(changed))


if __name__ == '__main__':
    sys.exit(main())
