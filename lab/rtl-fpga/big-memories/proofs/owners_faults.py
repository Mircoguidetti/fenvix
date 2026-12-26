"""Proof 8, second part: the faults that the project already puts in its own files still find the line they break.

    python3 -I owners_faults.py TREE                       every text that a program of the project looks for in a file changed here: it must still be there
    python3 -I owners_faults.py TREE --compiler K/N [--jobs J]    `coverage_check.py mutants` of compilatore-v4 on the lines that are new or changed: all seen, or in its list
    python3 -I owners_faults.py TREE --lane K/N [--jobs J]   `mutations.py` of lane-compiler on the same lines
    python3 -I owners_faults.py TREE --host K/N [--jobs J]   runtime-host/tests/faults.py on the lines of the library that are new or changed, a part out of N: all caught, or known

The first part looks at every string of the programs that break files on purpose and at every field of their lists (PROGRAMS), except those of the translator, which does not
read these files, and at the lists of the compiler with batches, of the lane and of memory-images (after ported/memory-images-faults.patch) and of faults.py here with their own programs. Wrong: a string that is gone from the new file, or that was there once and now is there more times."""
import argparse
import ast
import concurrent.futures
import os
import re
import runpy
import shutil
import subprocess
import sys
import tempfile

FINE = {('isa-v4/guasti_v4.py', 'prima + q'),                                  # what it puts, not what it looks for
        ('runtime-host/tests/known-faults.txt', 'for (uint32_t i = 0; i < rt->nmem; i++)'),      # the line of state.c, and not the ones of program.c
        ('compilatore-v4/coverage_check.py', 'the same'), ('f2-exchange-prep/tests/circuit_faults.py', 'the same')}      # words of a sentence
HERE = os.path.dirname(os.path.abspath(__file__))
PROGRAMS = (r'guasti|faults|mutants|prove|coverage_check|known|choices', r'unfinished/|memory-images/|big-memories/')       # who breaks files, and who does it on copies or trees of its own (fault_lists)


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
    changed = [x for x in git(tree, 'diff', '--name-only', '--diff-filter=M', 'HEAD', '--', 'lab').split() if not x.endswith(('.md', '.txt')) and '/big-memories/' not in x]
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
    listed, every, _new = compiler_changes(tree)
    lost = [x for x in listed if x.split(' | ')[0] in every and x not in every[x.split(' | ')[0]]]
    print(*(f'compilatore-v4/mutants.txt: not in the code: {x}' for x in lost), sep='\n' if lost else '')
    bad, looked = bad + len(lost), looked + len(listed)
    sys.path.insert(0, os.path.join(tree, 'lab', 'rtl-fpga', 'lane-compiler'))
    import mutations
    lines = {(c['file'], c['changed']) for c in mutations.changes(mutations.FILES)}                 # it stops by itself on a rule that has lost its text
    lost = [x for x in mutations.equal_changes() if x not in lines]
    print(*(f'lane-compiler/equal_changes.txt: not in the code: {x}' for x in lost), sep='\n' if lost else '')
    bad, looked = bad + len(lost), looked + len(mutations.equal_changes())
    found, lost = fault_lists(tree)
    bad, looked = bad + lost, looked + found
    print(f'{len(pairs)} changed files, {looked} texts looked for, {bad} gone or not alone any more')
    return bad


def fault_lists(tree):
    """the texts of faults.py here and of memory-images/proofs/faults.py, with the ones of ported/memory-images-faults.patch: each one must be in its file the number of times that it says"""
    with tempfile.TemporaryDirectory() as folder:
        of_images, name = 'lab/rtl-fpga/memory-images', 'lab/rtl-fpga/memory-images/proofs/faults.py'
        root = tree if os.path.isfile(os.path.join(tree, name)) else os.path.join(HERE, '..', '..', '..', '..')      # build_tree.py leaves it out
        shutil.copytree(os.path.join(root, of_images), os.path.join(folder, of_images), ignore=shutil.ignore_patterns('__pycache__'))
        patch = os.path.join(HERE, '..', 'ported', 'memory-images-faults.patch')
        if subprocess.run(['git', 'apply', '-R', '--check', patch], cwd=folder, capture_output=True).returncode:       # not there yet: before the graft
            subprocess.run(['git', 'apply', patch], cwd=folder, check=True)
        faults = runpy.run_path(os.path.join(folder, name))['FAULTS']
    looked, bad = 0, 0
    mine = runpy.run_path(os.path.join(HERE, 'faults.py'))['FAULTS']
    for name, (changes, _wanted) in [*faults.items(), *mine.items()]:
        for path, old, _new, *times in changes:
            if path.startswith('traduttore-radice/'):
                continue
            with open(os.path.join(tree, 'lab', 'rtl-fpga', path), encoding='utf-8') as h:
                found = h.read().count(old)
            looked, wrong = looked + 1, found != (times or [1])[0]
            bad += wrong
            if wrong:
                print(f'faults.py, {name}: {old[:150]!r} is {found} times in {path}')
    return looked, bad


def compiler_changes(tree):
    """-> the list of the owner, {module: all the changes}, {module: those that were not there before}"""
    sys.path.insert(0, os.path.join(tree, 'lab', 'rtl-fpga', 'compilatore-v4'))
    import coverage_check as cc

    def names(text):
        m = cc.Mutant()
        m.visit(ast.parse(text))
        return m.names
    every, new = {}, {}
    for x in cc.MODULES:
        path = os.path.relpath(os.path.realpath(cc.MODULES[x].__file__), os.path.realpath(tree))
        every[x] = [f'{x} | {n}' for n in cc.mutations(x)]
        old = {f'{x} | {n}' for n in names(git(tree, 'show', 'HEAD:' + path))}
        new[x] = [(n, k) for k, n in enumerate(every[x]) if n not in old]
    return cc.read_mutants(), every, new


def compiler(tree, part, jobs):
    listed, _every, new = compiler_changes(tree)
    import coverage_check as cc
    import processi
    k, n = map(int, part.split('/'))
    for x, (seen, _s) in processi.in_processi(cc._alone, [(x, -1) for x in new if new[x]], jobs):
        if seen:
            sys.exit(f'{x}: a test fails without any change: {seen}')
    todo = {(x, i): name for x in new for name, i in new[x]}
    todo, bad = dict(list(todo.items())[k - 1::n]), 0
    for a, (seen, seconds) in processi.in_processi(cc._alone, list(todo), jobs, lambda a: todo[a]):
        verdict = 'seen' if seen else 'listed' if todo[a] in listed else 'NOT SEEN'
        bad += verdict == 'NOT SEEN'
        print(f'{verdict} {todo[a]} ({seen}, {seconds:.0f} s)', flush=True)
    print(f'part {part}: {len(todo)} changes in new lines of the compiler, {bad} wrong')
    return bad


def lane(tree, part, jobs):
    sys.path.insert(0, os.path.join(tree, 'lab', 'rtl-fpga', 'lane-compiler'))
    import mutations
    new = {}
    for f in mutations.FILES:
        path = f'lab/rtl-fpga/lane-compiler/{f}'
        new[f] = {i for a, n in re.findall(r'^@@ -\S+ \+(\d+)(?:,(\d+))? @@', git(tree, 'diff', '-U0', 'HEAD', '--', path), re.M) for i in range(int(a), int(a) + int(n or 1))}
    k, n = map(int, part.split('/'))
    todo, bad, same = [None] + [c for c in mutations.changes(mutations.FILES) if c['line'] in new[c['file']] and not c['text'].startswith('rule ')][k - 1::n], 0, mutations.equal_changes()
    with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
        for c, seen in pool.map(mutations.attempt, todo):
            if c is None:
                if seen:
                    sys.exit(f'the tests fail without any change: {seen}')
                continue
            listed = (c['file'], c['changed']) in same
            bad += not seen and not listed
            print('seen' if seen else 'listed' if listed else 'NOT SEEN', f"{c['file']}:{c['line']}: {c['changed'][:200]} ({seen})", flush=True)
    print(f'part {part}: {len(todo) - 1} changes in new lines of the lane compiler, {bad} wrong')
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
    p.add_argument('--compiler')
    p.add_argument('--lane')
    p.add_argument('--host')
    p.add_argument('--jobs', type=int, default=2)
    a = p.parse_args()
    f, part = (host, a.host) if a.host else (compiler, a.compiler) if a.compiler else (lane, a.lane) if a.lane else (None, None)
    return bool(f(a.tree, part, a.jobs) if f else texts(a.tree))


if __name__ == '__main__':
    sys.exit(main())
