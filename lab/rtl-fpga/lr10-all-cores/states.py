"""Random states and the right answers for run_states: K-cycle bursts from random registers, worked out by the FNX-IR interpreter.

Usage: python states.py V4 CHIP.fnx PROGRAM OUT --cycles N --seed S [--every K] [--reset-low]
V4: lab/rtl-fpga of the commit of the compiler. CHIP.fnx: the chip as rewritten by the compiler (PROGRAM.lavoro/chip.fnx), because the
program may read memories one cycle early and those registers must be set too. Values as in esegui_grande.py (a_caso: seed, cycle, name):
every input at every cycle, every register every K cycles. --reset-low: the input
`reset` stays 0 and the registers that hold the chip in reset for three cycles (names with _catcher/) are set to 1, out of reset.
OUT: header; per cycle: registers set before it (or none), the four inputs, then registers, outputs and memories after it, 16-bit words
in the order of the program document, the same as Macchina::stato().
"""
import argparse
import json
import os
import struct
import sys
import time

p = argparse.ArgumentParser()
for n in ('v4', 'chip', 'program', 'out'):
    p.add_argument(n)
p.add_argument('--cycles', type=int, default=60)
p.add_argument('--seed', type=int, required=True)
p.add_argument('--every', type=int, default=10)
p.add_argument('--reset-low', action='store_true')
a = p.parse_args()
sys.path.insert(0, os.path.join(a.v4, 'compilatore-v4'))
import percorsi  # noqa: E402, F401
import fnx  # noqa: E402
import interprete  # noqa: E402
from esegui_grande import a_caso  # noqa: E402

INPUTS = ('reset', 'load_en', 'load_addr', 'load_data')
start = time.time()
with open(a.chip, encoding='utf-8') as h:
    f = fnx.leggi_testo(h.read())
with open(a.program + '.fnxp.json', encoding='utf-8') as h:
    doc = json.load(h)
truth = interprete.Interprete(f, 'tabella')
place = {d['nome']: i for i, d in f.regs.items()}
if set(place) != set(doc['registri']) or {d['nome'] for d in f.mems.values()} != set(doc['memorie']) or {n for _i, n, _w in f.ingressi} != set(INPUTS):
    sys.exit('chip and program do not have the same registers, memories and inputs')
if a.reset_low and not any('_catcher/' in n for n in place):
    sys.exit('the registers of the reset are not there under the expected name')
width = {n: w for _i, n, w in f.ingressi}


def words(v, w):
    return v.to_bytes(2 * ((w + 15) // 16), 'little')


changed, before = set(), {}
with open(a.out, 'wb') as h:
    size = [sum((d['w'] + 15) // 16 * d.get('profondita', 1) for d in doc[k].values()) for k in ('registri', 'uscite', 'memorie')]
    h.write(struct.pack('<4q', 0x53455441545358, a.cycles, size[0], sum(size)))
    for c in range(a.cycles):
        given = {n: 1 if a.reset_low and '_catcher/' in n else a_caso(a.seed, c, n, d['w']) for n, d in doc['registri'].items()} if c == 0 or a.every and c % a.every == 0 else {}
        for n, v in given.items():
            truth.R[place[n]] = v
        h.write(bytes([bool(given)]) + b''.join(words(v, doc['registri'][n]['w']) for n, v in given.items()))
        inputs = {n: 0 if n == 'reset' and a.reset_low else a_caso(a.seed, c, n, width[n]) for n in INPUTS}
        h.write(struct.pack('<4Q', *inputs.values()))
        truth.imposta(inputs)
        outputs = truth.valuta()
        truth.fronte()
        state = {**truth.stato(), **{n: truth.R[i] for n, i in place.items()}}
        h.write(b''.join(words(state[n], d['w']) for n, d in doc['registri'].items()) + b''.join(words(outputs[n], d['w']) for n, d in doc['uscite'].items())
                + b''.join(b''.join(words(x, d['w']) for x in state[n]) for n, d in doc['memorie'].items()))
        before.update(given)
        changed |= {n for n, v in state.items() if n in before and before[n] != v}
        before = state
print(f'{a.cycles} cycles, seed {a.seed}, random registers every {a.every}, reset {"low" if a.reset_low else "random"}: change '
      f'{len(changed & set(place))} of {len(place)} registers, {len(changed - set(place))} of {len(doc["memorie"])} memories; {time.time() - start:.0f} s')
