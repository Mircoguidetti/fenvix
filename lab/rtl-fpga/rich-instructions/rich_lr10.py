#!/usr/bin/env python3
"""A whole program of `rich_compile.py`, as big as lr10 on 8 FPGAs, on the real circuit: ../lane-circuit/lr10_chip.py with the words of the step.

    rich_lr10.py REPO CHIP.fnx NAME [the options of lr10_chip.py]          rc 1 if anything is different
    rich_lr10.py --write-held NAME HELD.json          what stays still in lr10 out of reset, from the names of its registers

REPO is only read: like `rich_circuits.py`, the circuit is compared at every cycle with the model that knows the step, in a copy made of links. The program is read
here by `rich_model.py`, with all the checks of the contract."""
import json
import os
import pickle
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))           # inside the copy of the repository that `overlay` makes, the second time
sys.dont_write_bytecode = True
sys.path.insert(0, HERE)


def inside(kept, args):
    sys.path.insert(0, os.path.join(os.path.dirname(HERE), 'lane-circuit'))
    import lr10_chip                                        # first: it wants its folders in its order
    import rich_circuits
    P, _I = rich_circuits.modules()
    with open(kept, 'rb') as f:
        doc, words, data = pickle.load(f)
    if lr10_chip.V5 is not P.V5:
        raise SystemExit('the program and the circuit do not read the same words')
    lr10_chip.V5.Programma.da_file = classmethod(lambda cls, _name: cls(doc, words, data))
    sys.argv = ['lr10_chip.py', *args]
    lr10_chip.main()


def main():
    args = sys.argv[1:]
    if args[:1] == ['--inside']:
        return inside(args[1], args[2:])
    if args[:1] == ['--write-held'] and len(args) == 3:
        with open(args[1] + '.fnxp.json', encoding='utf-8') as f:
            held = {n: 1 for n in json.load(f)['registri'] if '_catcher/' in n}
        if not held:
            raise SystemExit('the registers of the reset are not there under the expected name')
        with open(args[2], 'w', encoding='utf-8') as f:
            json.dump(dict(held, reset=0), f)
        print(f'{len(held)} registers of the reset at 1, the input reset at 0')
        return 0
    if len(args) < 3 or args[0].startswith('-'):
        raise SystemExit(__doc__)
    import rich_circuits
    import rich_model
    repo, chip, name = map(os.path.abspath, args[:3])
    doc, words, data = rich_model.read_files(name)
    rich_model.load(doc, words, data)
    with tempfile.TemporaryDirectory() as d:
        rich_circuits.overlay(repo, os.path.join(d, 'repo'))
        kept = os.path.join(d, 'program.pkl')
        with open(kept, 'wb') as f:
            pickle.dump((doc, words, data), f)
        env = dict(os.environ, FNX4_CARTELLA=os.path.join(d, 'built'))
        env.pop('FNX4_RTL', None)
        return subprocess.run([sys.executable, '-B', os.path.join(d, 'repo', 'lab', 'rtl-fpga', 'rich-instructions', os.path.basename(__file__)), '--inside', kept, chip, name, *args[3:]], env=env).returncode


if __name__ == '__main__':
    sys.exit(main())
