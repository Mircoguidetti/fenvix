"""Proof 8, second part: the faults that the project already puts in its own files still find the line they break.

    python3 -I owners_faults.py TREE                       every text that a program of the project looks for in a file changed here: it must still be there
    python3 -I owners_faults.py TREE --host K/N [--jobs J]   runtime-host/tests/faults.py on the lines of the library that are new or changed, a part out of N: all caught, or known

The first part looks at every string of the programs that break files on purpose and at every field of their lists (PROGRAMS), except those of the translator, which does not
read these files. Wrong: a string that is gone from the new file, or that was there once and now is there more times."""
import argparse
import ast
import concurrent.futures
import os
import re
import subprocess
import sys

FINE = {('isa-v4/guasti_v4.py', 'prima + q'),                                  # what it puts, not what it looks for
        ('runtime-host/tests/known-faults.txt', 'for (uint32_t i = 0; i < rt->nmem; i++)')}      # the line of state.c, and not the ones of program.c
HERE = os.path.dirname(os.path.abspath(__file__))
PROGRAMS = (r'guasti|faults|mutants|prove|coverage_check|known|choices', r'unfinished/|memory-images/')       # who breaks files, and who does it on copies or trees of its own


def git(tree, *a):
    return subprocess.run(['git', '-C', tree, *a], capture_output=True, check=True).stdout.decode()


def strings(path):
    with open(path, encoding='utf-8', errors='replace') as h:
        text = h.read()
    if path.endswith('.py'):
        try:
            return {x.value for x in ast.walk(ast.parse(text)) if isinstance(x, ast.Constant) and isinstance(x.value, str)}
        except SyntaxError:
            return set()
    return {y for x in text.split('\n') for y in x.split('\t')}


def texts(tree):
    changed = [x for x in git(tree, 'diff', '--name-only', '--diff-filter=M', 'HEAD', '--', 'lab').split() if not x.endswith('.md')]
    pairs = {}
    for x in changed:
        with open(os.path.join(tree, x), encoding='utf-8') as h:
            pairs[x] = git(tree, 'show', 'HEAD:' + x), h.read()
    looked, bad = 0, 0
    for f in git(tree, 'ls-files', '--', 'lab/rtl-fpga', ':!lab/rtl-fpga/traduttore-radice').split('\n'):
        if not re.search(PROGRAMS[0], f) or re.search(PROGRAMS[1], f) or not f.endswith(('.py', '.txt')) or not os.path.isfile(os.path.join(tree, f)):
            continue
        for s in strings(os.path.join(tree, f)):
            if len(s) < 8 or not re.search(r'\W', s.strip()):                # a word alone is a name, not a line to break
                continue
            looked += 1
            for x, (old, new) in pairs.items():
                if f != x and s in old and (s not in new or old.count(s) == 1 < new.count(s)) and (f[13:], s) not in FINE:
                    bad += 1
                    print(f'{f}: {s[:150]!r} was {old.count(s)} times in {x}, now {new.count(s)}')
    print(f'{len(pairs)} changed files, {looked} texts looked for, {bad} gone or not alone any more')
    return bad


def host(tree, part, jobs):
    root = os.path.join(tree, 'lab', 'rtl-fpga', 'runtime-host')
    sys.path.insert(0, os.path.join(root, 'tests'))
    import faults
    new = {}
    for f in ('program.c', 'state.c', 'derived.c'):
        diff = git(tree, 'diff', '-U0', 'HEAD', '--', f'lab/rtl-fpga/runtime-host/src/{f}')
        new[f] = {i for a, n in re.findall(r'^@@ -\S+ \+(\d+)(?:,(\d+))? @@', diff, re.M) for i in range(int(a) - 1, int(a) - 1 + int(n or 1))}
    k, n = map(int, part.split('/'))
    # every change that can be made to a new line, not only the one of round 0
    todo = [(f, i, line, [c], lines) for f in new for f, i, line, all_, lines in faults.choose(f, 0) if i in new[f] for c in all_]
    todo = ([x for x in faults.targeted() if x[0] in new] + todo)[k - 1::n]
    import tempfile
    tally, bad = {}, 0
    with open(faults.KNOWN, encoding='utf-8') as h:
        known = {tuple(r.rstrip('\n').split('\t')[:4]) for r in h if '\t' in r}
    with tempfile.TemporaryDirectory() as t:
        objects = {}
        for kind, options in ('normal', []), ('asan', faults.ASAN):
            os.mkdir(os.path.join(t, kind))
            objects[kind] = [os.path.join(t, kind, x + '.o') for x in sorted(os.listdir(os.path.join(root, 'src'))) + ['memory.c'] if x.endswith('.c')]
            for o in objects[kind]:
                x = os.path.basename(o)[:-2]
                subprocess.run(faults.CC + options + ['-c', '-o', o, os.path.join(faults.HERE if x == 'memory.c' else os.path.join(root, 'src'), x)], check=True)
        asan = subprocess.run(['gcc', '-print-file-name=libasan.so'], capture_output=True, text=True, check=True).stdout.strip()
        go = lambda x: faults.try_fault(*x, objects['normal'], objects['asan'], asan)
        with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
            for f, (said, _b) in zip(new, pool.map(go, [(f, 0, '', [None], None) for f in new])):
                if said != 'NOT CAUGHT':
                    sys.exit(f'{f}: the tests on the library without faults: {said}')
            for (f, i, line, _c, lines), (outcome, broken) in zip(todo, pool.map(go, todo)):
                if outcome == 'NOT CAUGHT' and (f, faults.which(lines, i), line.strip(), broken.strip()) in known:
                    outcome = 'known'
                tally[outcome] = tally.get(outcome, 0) + 1
                if outcome[:3] in ('NOT', 'KIL', 'doe'):
                    bad += outcome[:3] != 'doe'
                    print(f'{outcome} {f}:{i + 1}\n    was  {line.strip()}\n    now  {broken.strip()}', flush=True)
    print(f'part {part}: {len(todo)} faults, {tally}, {bad} wrong')
    return bad


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('tree', type=os.path.abspath)
    p.add_argument('--host')
    p.add_argument('--jobs', type=int, default=2)
    a = p.parse_args()
    return bool(host(a.tree, a.host, a.jobs) if a.host else texts(a.tree))


if __name__ == '__main__':
    sys.exit(main())
