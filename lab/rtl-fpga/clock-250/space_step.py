#!/usr/bin/env python3
"""Do the cores fit in the FPGA with the step on a source and the new node together? 306 with the lane, 324 without. Yosys, not Vivado: ESTIMATED.
   space_step.py [--processes 3] [--save]          both tables of rich-instructions/space.py, on the circuit as it is here: rc 1 if the two ways do not agree or no form fits
   space_step.py --pieces REGEX                    only those pieces, to have their numbers sooner or on another machine
   space_step.py --take LOG...                     keeps what --pieces printed elsewhere: a piece counts only for the same sources
The pieces, the two ways of counting and the rule (90 % of what the shell leaves free) are those of rich-instructions/space.py.
A piece already measured with the same sources is not measured again (FNX_SPACE_CACHE, a folder)."""
import argparse
import hashlib
import json
import multiprocessing
import os
import re
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
ROOT = os.path.normpath(os.path.join(LAB, '..', '..'))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(LAB, x) for x in ('rich-instructions', 'cl-v4-merge', 'core-v4-shell', os.path.join('core-v4-shell', 'aws'))]
import space  # noqa: E402
import space_large as S  # noqa: E402

CACHE = os.environ.get('FNX_SPACE_CACHE', '/tmp/fnx-space-cache')
measure = S.one


def key(name, form=''):
    files, module, par = S.P[name]
    h = hashlib.sha256(f'{module} {par} {form}'.encode())
    for f in files:
        with open(os.path.join(ROOT, f), 'rb') as src:           # an absolute path stays as it is
            h.update(hashlib.sha256(src.read()).digest())
    return os.path.join(CACHE, h.hexdigest() + '.json')


def keep(kept, v):
    os.makedirs(CACHE, exist_ok=True)
    with open(f'{kept}.{os.getpid()}', 'w', encoding='utf-8') as f:
        json.dump(v, f)
    os.replace(f'{kept}.{os.getpid()}', kept)


def one(name, form=''):
    kept = key(name, form)
    if not os.path.exists(kept):
        keep(kept, measure(name, form)[1])
    with open(kept, encoding='utf-8') as f:
        return name, json.load(f)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--processes', type=int, default=3)
    a.add_argument('--save', action='store_true')
    a.add_argument('--pieces')
    a.add_argument('--take', nargs='+')
    a = a.parse_args()
    S.one = one
    if a.take:
        for log in a.take:
            with open(log, encoding='utf-8') as f:
                for sha, v in re.findall(r'PIECE (\w{64}) (\{.*?\})', f.read()):
                    keep(os.path.join(CACHE, sha + '.json'), json.loads(v))
        return 0
    results = os.path.join(HERE, 'results') if a.save else tempfile.mkdtemp(prefix='space-step-')
    if a.pieces:
        S.P = space.pieces_of(S.V4)
        S.P.update({f'core, lane {lane}, {form}, {m}': (S.V4, 'fnx4_core', f'-GL=5 -GLANE={lane * space.SHAPES[lane][0] * space.SHAPES[lane][1]} {given} {more}')
                    for lane in space.SHAPES for form, given in space.FORMS.items() for m, more in space.MEMORIES.items()})
        with multiprocessing.get_context('fork').Pool(a.processes) as pool:
            for n, v in pool.imap_unordered(one, [n for n in S.P if re.search(a.pieces, n)], chunksize=1):
                print('PIECE', os.path.basename(key(n))[:64], json.dumps(v), n, flush=True)
        return 0
    first = os.path.join(results, 'space_step.txt')
    bad = False
    for more in (['--save', first], ['--lr10', first, '--save', os.path.join(results, 'space_step_lr10.txt')]):
        sys.argv = ['space.py', ROOT, '--processes', str(a.processes), *more]
        bad |= bool(space.main())
        print()
    return bad


if __name__ == '__main__':
    sys.exit(main())
