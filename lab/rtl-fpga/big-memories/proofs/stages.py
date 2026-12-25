"""Proofs 6b and 8: the owners put in patches/ one after the other, and at every stage the project works.

    python3 -I stages.py WORK SCRATCH [--jobs 4] [--stages 0,1,2,3,4,5,6] [--at COMMIT]        after `verilog.py TREE WORK all`; SCRATCH must not exist

Stage N: a tree with the changes from 1 to N; stage 0 is the project without them. In each one
- the tests that the changed folders already have, and those of who uses them: all pass, or at least fail as in stage 0 (a test that fails there is said);
- not after change 2 alone: WITH_3, which compile a big memory and run it on the models of change 3. So 2 and 3 go in the same commit;
- big memories, in every route: either the values are those of Verilator, or it stops with a message. Values that are different are an error at any stage, and in the
  last one everything has to work. Exits with 1 if anything is wrong."""
import argparse
import concurrent.futures
import json
import os
import re
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
OWNERS = [('fase1/test', 'test_lettore.py'), ('fase2/compilatore/test', 'test_anticipa.py'), ('fase2/compilatore/test', 'test_compila.py'), ('fase2/compilatore/test', 'test_compila_fpga.py'),
          ('fase2/compilatore/test', 'test_guasti_fpga.py'),
          ('fase2/motore/test', 'test_modello.py'), ('fase2/modello/test', 'test_doppio.py'), ('fase2/modello/test', 'test_guasti_cpp.py'),
          ('fase3/modello/test', 'test_modello.py'), ('fase3/modello/test', 'test_doppio.py'), ('fase3/modello/test', 'test_v2.py'), ('fase3/modello/test', 'test_guasti_cpp.py'),
          ('compilatore-v4', 'prove.py mano'), ('compilatore-v4', 'prove.py morti'), ('compilatore-v4', 'prove.py comando'), ('compilatore-v4', 'prove.py disco'), ('compilatore-v4', 'prove.py golden'),
          ('isa-v4', 'prove_v4.py --programmi 8'), ('isa-v4', 'guasti_v4.py'), ('corsia-v4', 'prove_v5.py --veloce --processi 1 P6 P7'), ('lane-compiler', 'tests.py'),
          ('g1-g2', 'prova_nomi.py NEW'), ('core-v4', 'prove_modello.py'), ('runtime-host', 'tests/run_tests.py')]
# these break one line at a time and take twenty minutes each: before, and after the last change that touches the files they read (fase1, fase2, fase3: 3; isa-v4: 5)
# (fase2/compilatore: 2)
LONG = {'fase2/compilatore/test/test_guasti_fpga.py': (0, 2), 'fase2/modello/test/test_guasti_cpp.py': (0, 3), 'fase3/modello/test/test_guasti_cpp.py': (0, 3), 'isa-v4/guasti_v4.py': (0, 5)}
WITH_3 = 'compilatore-v4/prove.py mano', 'compilatore-v4/prove.py golden'
BIG = [f'verilog {r} {F} {c}' for c in ('shell', 'no_image') for r, F in (('v4', 1), ('v4', 2), ('p2', 1), ('p2', 2), ('lane', 1))] + ['outside uvm 1 shell', 'outside uvm 2 shell_plain', 'outside host 2 shell', 'outside v4 shell']


def run(command, folder, out):
    with open(out, 'w', encoding='utf-8') as h:
        code = subprocess.run([sys.executable, *command], cwd=folder, stdout=h, stderr=subprocess.STDOUT).returncode
    with open(out, encoding='utf-8', errors='replace') as h:
        return code, h.read().strip()


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('work', type=os.path.abspath)
    p.add_argument('scratch', type=os.path.abspath)
    p.add_argument('--jobs', type=int, default=4)
    p.add_argument('--stages', default='0,1,2,3,4,5,6')
    p.add_argument('--at')
    p.add_argument('--no-owners', action='store_true', help='only the big memories')
    p.add_argument('--only-owners', action='store_true', help='only the tests of the owners')
    p.add_argument('--tests', default='', help='of the tests of the owners only those with this regular expression in the name')
    a = p.parse_args()
    os.makedirs(a.scratch)
    stages, trees, todo = [int(x) for x in a.stages.split(',')], {}, []
    for n in stages:
        trees[n] = tree = os.path.join(a.scratch, f'stage{n}')
        only = ['--only', ','.join(map(str, range(1, n + 1)))] if n else ['--base']
        subprocess.run([sys.executable, '-I', os.path.join(HERE, '..', 'build_tree.py'), tree, *only, *(['--at', a.at] if a.at else [])], check=True, stdout=subprocess.DEVNULL)
        subprocess.run(['make', '-s', '-C', os.path.join(tree, 'lab', 'rtl-fpga', 'runtime-host')], check=True)
        if not a.no_owners:
            todo += [(n, f'{d}/{t}', t.replace('NEW', os.path.join(a.scratch, f'new{n}')).split(), os.path.join(tree, 'lab', 'rtl-fpga', d)) for d, t in OWNERS if n in LONG.get(f'{d}/{t}', stages) and not (n == 2 and f'{d}/{t}' in WITH_3) and re.search(a.tests, f'{d}/{t}')]
        for k, x in enumerate(BIG if n and not a.only_owners else ()):
            kind, *more = x.split()
            work = os.path.join(a.scratch, f'big{n}', str(k))
            keep = lambda d, ns: [m for m in ns if m == 'model' or m.startswith(('uvm', 'host'))]
            shutil.copytree(os.path.join(a.work, more[-1]), os.path.join(work, more[-1]), ignore=keep)
            todo.append((n, x, ['-I', os.path.join(HERE, kind + '.py'), tree, work, *more], HERE))
    began = {}

    def one(k):
        _n, _name, command, folder = todo[k]
        began[k] = time.time()
        r = run(command, folder, os.path.join(a.scratch, f'{k}.log'))
        return *r, time.time() - began[k]
    bad, failed, table = 0, set(), {}
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as pool:
        for k, (code, said, seconds) in enumerate(pool.map(one, range(len(todo)))):
            n, name = todo[k][:2]
            last = (said.split('\n') or [''])[-1]
            if name in BIG:
                try:
                    errors = json.loads(last)['errors']
                except ValueError:
                    errors = ['died: ' + last]
                values = [x for x in errors if re.search('Verilator|expected|not in its place|is not cut|did not stop|first different', x)]
                verdict = 'works' if not errors else 'WRONG VALUES' if values else 'stops'
                wrong = verdict == 'WRONG VALUES' or n == 6 and verdict != 'works'
                table.setdefault(name, {})[n] = verdict
                last = ' '.join(errors)[:260].replace('\n', ' ')
            else:
                if n == 0 and code:
                    failed.add(name)
                verdict = 'passes' if not code else 'fails as in stage 0' if name in failed else 'FAILS'
                wrong = verdict == 'FAILS'
            bad += wrong
            print('BAD' if wrong else 'OK ', f'stage {n}: {name}: {verdict}: {last[:260]} ({seconds:.0f} s, {k}.log)', flush=True)
    print('\nbig memories, stage by stage')
    for name, x in table.items():
        print(f'  {name}: ' + ', '.join(f'{n} {v}' for n, v in x.items()))
    print(f'{len(trees)} stages, {len(todo)} proofs, {bad} wrong; failing already in stage 0: {sorted(failed)}')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
