"""Proof 2: a program without the lane, on a machine without the lane, writes the same words in the same order as before this work.

The same programs (good, and with one thing changed at random) go through the C library of this tree and through the one of another tree, each with its own `loader.py`;
the outcome, the text of the refusal and every address and word in order must be equal. Only a program refused before for its
`isa` may be refused now with other words (a program changed into one of `isa` 5 is now read further).

Usage: python3 same.py OLD_TREE [--programs 160] [--changes 12] [--first 0] [--processes 4]        OLD_TREE: a checkout of the starting commit, with both libraries built"""
import argparse
import collections
import concurrent.futures
import hashlib
import json
import os
import random
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))


def outcomes(tree, first, many, step, changes):
    sys.path.insert(0, os.path.join(tree, 'lab', 'rtl-fpga', 'host-v4', 'tests'))
    import loader
    import programs
    assert os.path.realpath(loader.__file__).startswith(os.path.realpath(tree) + os.sep)
    with tempfile.TemporaryDirectory() as d:
        path = os.path.join(d, 'p')
        for seed in range(first, first + many, step):
            conf = programs.CONF[seed % len(programs.CONF)]
            doc, words = programs.dense(seed, conf, F=1 + seed // len(programs.CONF) % 3)
            lim = programs.prove4.limiti(conf)
            for k in range(changes + 1):
                x, w, r = json.loads(json.dumps(doc)), {k: list(v) for k, v in words.items()}, random.Random(f'same {seed} {k}')
                if k % 2:
                    loader.change(x, r)
                elif k:
                    w = loader.change_code(w, r)
                try:
                    programs.write(path, x, w)
                except Exception as e:                                          # a change that cannot even be written: the same in both
                    print(json.dumps([seed, k, 'not written', type(e).__name__, '']))
                    continue
                try:
                    kind, *rest = loader.ours(path, loader.sizes_of(doc, lim))
                except Exception as e:
                    kind, rest = 'error', [type(e).__name__, re.sub(r'/\S+', '', str(e))]
                words_in_order = [list(f.items()) for f in rest[0]] if kind == 'good' else []
                text = rest[1:] if kind == 'good' else rest
                print(json.dumps([seed, k, kind, repr(text), hashlib.sha256(repr(words_in_order).encode()).hexdigest(), sum(map(len, words_in_order))]))


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('old')
    p.add_argument('--programs', type=int, default=160)
    p.add_argument('--changes', type=int, default=12)
    p.add_argument('--first', type=int, default=0)
    p.add_argument('--processes', type=int, default=4)
    p.add_argument('--one', nargs=4, type=int, help=argparse.SUPPRESS)
    a = p.parse_args()
    if a.one:
        return outcomes(a.old, *a.one)
    env = {k: v for k, v in os.environ.items() if k != 'FNXRT_LIB'}
    n = max(1, a.processes // 2)
    trees = [os.path.abspath(a.old), os.path.abspath(os.path.join(HERE, '..', '..', '..'))]
    with concurrent.futures.ThreadPoolExecutor(2 * n) as pool:
        run = [[pool.submit(subprocess.run, [sys.executable, __file__, t, '--one', str(a.first + i), str(a.programs - i), str(n), str(a.changes)],
                            stdout=subprocess.PIPE, text=True, env=env) for i in range(n)] for t in trees]
    old, new = [[json.loads(x) for q in side for x in q.result().stdout.splitlines()] for side in run]
    failed = any(q.result().returncode for side in run for q in side)
    count, texts, wrong = collections.Counter(), 0, []
    for x, y in zip(old, new):
        count[x[2]] += 1
        if x == y:
            continue
        if x[2] != 'good' != y[2] and x[3].startswith("['isa "):
            texts += 1
        else:
            wrong.append((x, y))
    print(f'{len(old)} programs: {dict(count)}; {sum(x[5] for x in old if len(x) > 5)} words compared; {texts} refusals with another text on `isa`')
    for x, y in wrong[:10]:
        print('DIFFERENT', x, y)
    bad = failed or wrong or len(old) != len(new) or len(old) != a.programs * (a.changes + 1) or not count['good']
    print('WRONG' if bad else 'RIGHT')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
