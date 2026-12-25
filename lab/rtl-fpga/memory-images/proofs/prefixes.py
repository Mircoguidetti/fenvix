"""Proof I: the owners graft patches/ one after the other, and at every stage the project works.

    python3 -I prefixes.py BASE WORK SCRATCH [--jobs 3] [STAGE ...]      after stops.py on the whole tree and the same WORK; SCRATCH must not exist
    python3 -I prefixes.py BEFORE WORK SCRATCH --tree 3=AFTER            the same proofs on a tree that has been grafted, not on one made from patches/

The second form is the one for a graft: AFTER is the grafted commit and BEFORE the commit just before it, both with the front of the translator of
30076969 (`build_tree.py AFTER --at COMMIT --front --base`). The first one builds everything from c63cefc3, and says nothing about files grafted on today's.

The stages: 1, 3 (2 and 3 go together), 4, 5, 6 and 7: a tree with the changes from 1 to that one. In each of them
  - tests of the owners that open and run circuits and programs without images, among them the core v4 and its lane, which read files with the model of phase 3;
  - same.py: circuits and programs without images give the same bytes as BASE;
  - stops.py --graft: circuits and programs with images are stopped by whoever has not been opened yet, and by whoever has been, if nobody says that he knows them.
Exits with 1 if something fails."""
import argparse
import concurrent.futures
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
STAGES = 1, 3, 4, 5, 6, 7
# NEW: an empty folder of its own; WORK: the folder of the same name on the command line
OWNERS = [('fase1/test', 'test_lettore.py'), ('n5-clock/fnxir2', 'test_fnx2.py'), ('fase2/compilatore/test', 'test_anticipa.py'), ('fase2/compilatore/test', 'test_compila.py'),
          ('compilatore-v4', 'prove.py mano'), ('compilatore-v4', 'prove.py morti'),
          ('compilatore-v4', 'prove.py comando'), ('fase2/motore/test', 'test_modello.py'), ('fase2/modello/test', 'test_doppio.py'),
          ('fase3/modello/test', 'test_modello.py'), ('fase3/modello/test', 'test_doppio.py'), ('fase3/modello/test', 'test_v2.py'), ('isa-v4', 'prove_v4.py --programmi 8'),
          ('corsia-v4', 'prove_v5.py --veloce --processi 1 P6 P7'), ('lane-compiler', 'tests.py'), ('g1-g2', 'prova_nomi.py NEW'), ('core-v4', 'prove_modello.py'),
          ('compilatore-v4', 'test_batches.py disk --processes 1 --count 20'), ('compilatore-v4', 'test_batches.py programs --processes 1 --count 60'),
          ('compilatore-v4', 'test_batches.py command'), ('opentitan', 'survey.py ../traduttore-radice/front WORK/small_loop/model'), ('runtime-host', 'tests/run_tests.py')]


def run(command, folder, out):
    """(exit code, last line)"""
    if not os.path.isdir(folder):
        return 1, f'the tree has no folder {folder}'
    with open(out, 'w', encoding='utf-8') as h:
        code = subprocess.run([sys.executable, *command], cwd=folder, stdout=h, stderr=subprocess.STDOUT).returncode
    with open(out, encoding='utf-8', errors='replace') as h:
        return code, (h.read().strip().split('\n') or [''])[-1][:200]


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for x in 'base', 'work', 'scratch':
        p.add_argument(x, type=os.path.abspath)
    p.add_argument('stages', nargs='*', type=int, default=STAGES)
    p.add_argument('--jobs', type=int, default=3)
    p.add_argument('--tree', action='append', default=[], metavar='N=FOLDER')
    p.add_argument('--one-in', type=int, default=300, help='for same.py')
    a = p.parse_args()
    os.makedirs(a.scratch)
    given = {int(n): os.path.abspath(x) for n, x in (x.split('=', 1) for x in a.tree)}
    trees = given or {n: os.path.join(a.scratch, f'stage{n}') for n in a.stages}
    for n, tree in trees.items():
        if not given:
            subprocess.run([sys.executable, '-I', os.path.join(HERE, '..', 'build_tree.py'), tree, '--only', ','.join(map(str, range(1, n + 1)))], check=True, stdout=subprocess.DEVNULL)
        subprocess.run(['make', '-s', '-C', os.path.join(tree, 'lab', 'rtl-fpga', 'runtime-host')], check=True)
    todo = []
    for n, tree in trees.items():
        proofs = [('stops.py', [tree, a.base, a.work, '--graft', str(n)]), ('same.py', [tree, a.base, os.path.join(a.scratch, f'same{n}'), '--one-in', str(a.one_in), '--jobs', '1'])]
        todo += [(n, x, ['-I', os.path.join(HERE, x), *more], HERE) for x, more in proofs]
        todo += [(n, f'{d}/{t}', t.replace('NEW', os.path.join(a.scratch, f'new{n}')).replace('WORK', a.work).split(), os.path.join(tree, 'lab', 'rtl-fpga', d)) for d, t in OWNERS
                 if any(os.path.exists(os.path.join(x, 'lab', 'rtl-fpga', d, t.split()[0])) for x in (tree, a.base))]      # a test that only BASE has is lost: it fails
    bad = 0

    def one(k):
        n, name, command, folder = todo[k]
        began = time.time()
        return *run(command, folder, os.path.join(a.scratch, f'{k}.log')), time.time() - began
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as pool:
        for k, (code, last, seconds) in enumerate(pool.map(one, range(len(todo)))):
            bad += bool(code)
            print('OK ' if not code else 'BAD', f'stage {todo[k][0]}: {todo[k][1]}: {last} ({seconds:.0f} s, {k}.log)', flush=True)
    print(f'{len(trees)} stages, {len(todo)} proofs, {bad} wrong')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
