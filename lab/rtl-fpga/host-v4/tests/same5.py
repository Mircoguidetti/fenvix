"""The programs with the lane (isa 5) and their neighbours of isa 4: the same words, in the same order for each FPGA, as the library of another tree. `host-lane/same.py` does it for the
programs without the lane; here too the programs are good, or with one thing of the document changed at random, and only the text that refuses an `isa` may be another.

Usage: python3 same5.py OLD_TREE [--programs 400] [--changes 7] [--first 0] [--processes 4]        OLD_TREE: a checkout of the starting commit, with its libraries built"""
import argparse
import collections
import concurrent.futures
import hashlib
import json
import os
import random
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LIBRARY = os.path.join('lab', 'rtl-fpga', 'host-v4', 'build', 'tests.so')


def outcomes(first, many, changes):
    """with the library that FNXRT_LIB says: a line for each program"""
    sys.path[:0] = [HERE, os.path.join(HERE, '..', '..', 'host-lane')]
    import loader
    import programs5
    for name, doc, words, data, lim in programs5.sources(many, first):
        for k in range(changes + 1):
            x, r, order = json.loads(json.dumps(doc)), random.Random(f'same5 {name} {k}'), []
            if k:
                loader.change(x, r)
            with tempfile.TemporaryDirectory() as d:
                path = os.path.join(d, 'p')
                try:
                    programs5.write(path, x, words, data)
                except Exception as e:                              # a change that cannot even be written: the same with both
                    print(json.dumps([name, k, doc['isa'], 'not written', type(e).__name__, '', 0]))
                    continue
                try:
                    kind, *rest = loader.ours(path, programs5.sizes(doc, lim), order=order)
                    text = repr(rest[1:] if kind == 'good' else rest)
                except loader.lib.LibError as e:
                    kind, text = 'error', repr([e.code, e.text])
                except Exception as e:
                    kind, text = 'error', repr([type(e).__name__, str(e)])
            print(json.dumps([name, k, doc['isa'], kind, text.replace(d, ''), hashlib.sha256(repr(order).encode()).hexdigest(), sum(map(len, order))]))


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('old')
    p.add_argument('--programs', type=int, default=400)
    p.add_argument('--changes', type=int, default=7)
    p.add_argument('--first', type=int, default=0)
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('--one', action='store_true', help=argparse.SUPPRESS)
    a = p.parse_args()
    if a.one:
        return outcomes(a.first, a.programs, a.changes)
    n = max(1, a.processes // 2)
    each = (a.programs + n - 1) // n
    libraries = [os.path.join(os.path.abspath(a.old), LIBRARY), os.path.abspath(os.path.join(HERE, '..', 'build', 'tests.so'))]
    assert all(map(os.path.exists, libraries)) and not os.path.samefile(*libraries), libraries
    with concurrent.futures.ThreadPoolExecutor(2 * n) as pool:
        run = [[pool.submit(subprocess.run, [sys.executable, __file__, a.old, '--one', '--first', str(a.first + i * each), '--programs', str(each), '--changes', str(a.changes)],
                            stdout=subprocess.PIPE, text=True, env=dict(os.environ, FNXRT_LIB=x)) for i in range(n)] for x in libraries]
    old, new = [[json.loads(x) for q in side for x in q.result().stdout.splitlines()] for side in run]
    failed = any(q.result().returncode for side in run for q in side)
    count, words, texts, wrong = collections.Counter(), collections.Counter(), 0, []
    for x, y in zip(old, new):
        count[f'isa {x[2]}, {x[3]}'] += 1
        words[x[2]] += x[6] if x == y else 0
        if x != y:
            if x[:4] == y[:4] and x[3] != 'good' and 'isa ' in x[4] and 'isa ' in y[4] and x[6] == y[6] == 0:
                texts += 1
            else:
                wrong.append((x, y))
    print(f'{len(old)} programs: {dict(sorted(count.items()))}; words equal and in the same order: {dict(sorted(words.items()))}; {texts} refusals with another text on `isa`')
    for x, y in wrong[:10]:
        print('DIFFERENT', x, y)
    bad = failed or wrong or len(old) != len(new) or not count['isa 5, good']
    print('WRONG' if bad else 'RIGHT')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
