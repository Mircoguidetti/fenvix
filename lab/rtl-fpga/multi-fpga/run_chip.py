"""Proof M5 of docs/rtl-fpga/multi-fpga/PIANO.md: a program of `compile_multi.py` against the chip it comes from, from random states, for chips as big as lr10.

    python run_chip.py CHIP.fnx NAME [--cycles 100] [--seed 1] [--every 10] [--held held.json]

Every output, register and memory of every cycle. Inputs are random at every cycle, registers every `--every` cycles (0: only at the start); a value depends
only on seed, cycle and name. CHIP.fnx is the chip given to the compiler. The registers of the chip that are not in the program have to be in
NAME.removed.txt. A program with early reads (`early_reads` in its report), or a chip with first contents in its memories, is refused:
`tests.py random` runs those. `--held`: {name: value} of inputs and registers that keep that value (lr10: a reset that stays low, `lr10-all-cores/random_states.py`).
The two runs go one after the other, each in a process of its own; the comparison is `compilatore-v4/esegui_grande.py`, which fails also when nothing changes.
"""
import argparse
import json
import multiprocessing
import os
import sys
import tempfile
import time

import lane  # noqa: F401  (it puts every other folder in the path)
import anticipa
import esegui
import esegui_grande as big
import fast_multi
import fnx


def hold(held):
    if held:
        random_value = big.a_caso
        big.a_caso = lambda seed, cycle, name, w: held[name] if name in held else random_value(seed, cycle, name, w)


def program(name, out, cycles, seed, every, held):
    hold(held)
    m = fast_multi.Machine.from_files(name)
    if m.doc['isa'] > 100:
        sys.exit('memories with a first content in the program: this comparison cannot be made')
    early = [n for n in m.doc['registri'] if n.startswith(anticipa.PREFISSO)]
    if early:                                               # random registers would not agree with them
        sys.exit(f'{len(early)} early reads of memories are registers that the chip does not have: this comparison cannot be made')

    def step(inputs):
        outputs = m.vcycle(inputs)
        return outputs, {**m.registers(), **m.memories()}
    big._corri({n: x['w'] for n, x in m.doc['ingressi'].items()}, {n: x['w'] for n, x in m.doc['registri'].items()}, m.set_register, step, cycles, seed, every, out)
    print(f'program: {m.doc["vcpl"]} cycles, {m.doc["F"]} FPGAs, {sum(map(len, m.programs))} instructions, isa {m.doc["isa"]}', flush=True)


def chip(name, out, cycles, seed, every, held):
    hold(held)
    print('chip: ' + big.verita((name, out, cycles, seed, every)), flush=True)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('chip')
    a.add_argument('name')
    a.add_argument('--cycles', type=int, default=100)
    a.add_argument('--seed', type=int, default=1)
    a.add_argument('--every', type=int, default=10)
    a.add_argument('--held')
    x = a.parse_args()
    with open(x.chip, encoding='utf-8') as f:
        if fnx.leggi_testo(f.read(), images=True).images:
            sys.exit('memories with a first content: this comparison cannot be made')
    held = json.load(open(x.held, encoding='utf-8')) if x.held else {}
    with open(x.name + '.removed.txt', encoding='utf-8') as f:
        removed = set(f.read().split('\n')) - {''}
    with tempfile.TemporaryDirectory(dir=os.path.dirname(os.path.abspath(x.name))) as d:
        files = [os.path.join(d, n) for n in ('program', 'chip')]
        for f, name, out in zip((program, chip), (x.name, x.chip), files):
            t = time.time()
            run = multiprocessing.get_context('spawn').Process(target=f, args=(name, out, x.cycles, x.seed, x.every, held))
            run.start()
            run.join()
            if run.exitcode:
                sys.exit(f'{f.__name__}: exit code {run.exitcode}')
            print(f'  {time.time() - t:.0f} s', flush=True)
        try:
            print('EQUAL to the interpreter at every cycle:', big.confronta(*files, x.cycles, removed))
        except esegui.Diverso as e:
            sys.exit(f'DIFFERENT: {e}')


if __name__ == '__main__':
    main()
