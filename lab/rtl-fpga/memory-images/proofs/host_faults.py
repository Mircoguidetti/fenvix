"""The faults of runtime-host/tests/faults.py, only on the lines that the change has touched: one for each line, and those written by hand.

    python3 -I host_faults.py TREE BASE [--processes 4]        after `make` in TREE/lab/rtl-fpga/runtime-host

A fault that no test of the library notices must be in known-faults.txt of that folder, with the reason. Exits with 1 if there is one that is not."""
import argparse
import difflib
import os
import sys

FOLDER = 'lab/rtl-fpga/runtime-host'
FILES = 'program.c', 'run.c', 'state.c'


def changed(tree, base, file):
    """numbers, from 0, of the lines of TREE that are not in BASE"""
    texts = []
    for root in base, tree:
        with open(os.path.join(root, FOLDER, 'src', file), encoding='utf-8') as h:
            texts.append(h.read().split('\n'))
    return {i for tag, _a, _b, low, high in difflib.SequenceMatcher(None, *texts, autojunk=False).get_opcodes() if tag != 'equal' for i in range(low, high)}


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('tree', type=os.path.abspath)
    p.add_argument('base', type=os.path.abspath)
    p.add_argument('--processes', default='4')
    a = p.parse_args()
    sys.path.insert(0, os.path.join(a.tree, FOLDER, 'tests'))
    import faults
    lines = {f: changed(a.tree, a.base, f) for f in FILES}
    every = faults.choose
    faults.choose = lambda file, round_no: (x for x in every(file, round_no) if x[1] in lines[file])
    sys.argv = ['faults.py', '--processes', a.processes, *FILES]
    faults.main()


if __name__ == '__main__':
    main()
