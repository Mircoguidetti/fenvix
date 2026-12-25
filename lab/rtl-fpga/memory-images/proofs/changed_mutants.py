"""`coverage_check.py mutants` of compilatore-v4, only for the lines that a graft adds or changes: minutes, not three hours.

    python3 -I changed_mutants.py TREE BASE [--processes 4]

TREE: a copy of the graft (the tests write there). BASE: the common branch just before it. A mutant that BASE has too, with the same text, is not tried: its
owner has. Exits with 1 if nobody sees one of the new ones and mutants.txt does not say why, or if a line of mutants.txt is not in the code any more."""
import argparse
import json
import os
import subprocess
import sys

MODULES = ['compila4', 'documento', 'fronte']


def folder(tree):
    return os.path.join(tree, 'lab', 'rtl-fpga', 'compilatore-v4')


def names(tree):
    """{module: its mutants}, from the code of that tree, in a process of its own"""
    code = f'import sys; sys.path.insert(0, sys.argv[1]); import json, coverage_check as K; print(json.dumps({{m: list(K.mutations(m)) for m in {MODULES}}}))'
    return json.loads(subprocess.run([sys.executable, '-I', '-c', code, folder(tree)], cwd=folder(tree), capture_output=True, text=True, check=True).stdout.strip().split('\n')[-1])


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('tree', type=os.path.abspath)
    p.add_argument('base', type=os.path.abspath)
    p.add_argument('--processes', type=int, default=4)
    a = p.parse_args()
    old = {f'{m} | {n}' for m, ns in names(a.base).items() for n in ns}
    os.chdir(folder(a.tree))
    sys.path.insert(0, folder(a.tree))
    import coverage_check as K
    now = {f'{m} | {n}' for m in MODULES for n in K.mutations(m)}
    print(f'{len(now - old)} new mutants out of {len(now)}', flush=True)
    if not now - old:
        raise SystemExit('no new mutant: TREE and BASE have the same compiler')
    listed = K.read_mutants()
    K.read_mutants = lambda: {**{n: 'of its owner' for n in now & old}, **listed}
    wrong = K.mutants(a.processes, MODULES)
    print(*wrong, f'{len(wrong)} wrong', sep='\n')
    return bool(wrong)


if __name__ == '__main__':
    sys.exit(main())
