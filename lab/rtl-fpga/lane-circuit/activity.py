#!/usr/bin/env python3
"""What does lr10 do in the 12 Vcycles of lr10_chip.py --runs 1 --steady 10? How many registers and memories change, from the interpreter of the chip alone.
   activity.py CHIP.fnx NAME HELD.json [--seed 1]       NAME: what compile_multi.py wrote; the registers and the memories that it removed are not counted"""
import argparse
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, '..', 'multi-fpga')]
import tests as T  # noqa: E402,F401   (the paths of the others)
import esegui_grande as big  # noqa: E402
import fnx  # noqa: E402
import interprete  # noqa: E402

VCYCLES = 12

if __name__ == '__main__':
    a = argparse.ArgumentParser()
    a.add_argument('chip')
    a.add_argument('name')
    a.add_argument('held')
    a.add_argument('--seed', type=int, default=1)
    a = a.parse_args()
    with open(a.chip, encoding='utf-8') as f:
        chip = fnx.leggi_testo(f.read())
    with open(a.name + '.removed.txt', encoding='utf-8') as f:
        removed = set(f.read().split('\n')) - {''}
    with open(a.held, encoding='utf-8') as f:
        held = json.load(f)
    value = lambda k, n, w: held.get(n, big.a_caso(a.seed, k, n, w))
    ref = interprete.Interprete(chip, 'tabella')
    for i, d in chip.regs.items():
        ref.R[i] = value(0, d['nome'], d['larghezza'])
    regs = [i for i, d in chip.regs.items() if d['nome'] not in removed]
    mems = [d['nome'] for d in chip.mems.values() if d['nome'] not in removed]
    first = {i: ref.R[i] for i in regs}
    print(f'{len(chip.regs)} registers and {len(chip.mems)} memories in the chip, {len(regs)} and {len(mems)} compared')
    for k in range(VCYCLES):
        before = {i: ref.R[i] for i in regs}
        ref.imposta({x: value(min(k, 1), x, w) for _i, x, w in chip.ingressi})
        ref.valuta()
        ref.fronte()
        line = f'after Vcycle {k}: {sum(ref.R[i] != before[i] for i in regs)} registers changed in it, {sum(ref.R[i] != first[i] for i in regs)} different from the start'
        if k in (0, VCYCLES - 1):
            state = ref.stato()
            line += f', {sum(any(state[n]) for n in mems)} memories not all zero'
        print(line, flush=True)
