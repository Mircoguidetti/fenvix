"""The states found by fault_effect.py as files for run_states (lr10-all-cores), with the right answers of the interpreter of the project.

Usage: python witness_states.py V4 CHIP.fnx PROGRAM STATES DIR      V4, CHIP.fnx, PROGRAM: as in lr10-all-cores/states.py
Writes DIR/LABEL.bin for every "# LABEL zero" state: one cycle, in the format of states.py. The states with full memories are not for run_states,
which starts them at zero: hard_states --load reads them. Prints how many of each.
"""
import json
import os
import struct
import sys

v4, chip, program, states, out = sys.argv[1:6]
sys.path.insert(0, os.path.join(v4, 'compilatore-v4'))
import percorsi  # noqa: E402, F401
import fnx  # noqa: E402
import interprete  # noqa: E402

INPUTS = ('reset', 'load_en', 'load_addr', 'load_data')
with open(chip, encoding='utf-8') as h:
    f = fnx.leggi_testo(h.read())
with open(program + '.fnxp.json', encoding='utf-8') as h:
    doc = json.load(h)
truth = interprete.Interprete(f, 'tabella')
place = {d['nome']: i for i, d in f.regs.items()}
os.makedirs(out, exist_ok=True)


def words(v, w):
    return v.to_bytes(2 * ((w + 15) // 16), 'little')


found = []
with open(states, encoding='ascii') as h:
    for line in h:
        x = line.split()
        if x[0] == '#':
            found.append((x[1], x[2], {}, {}))
        elif x[0] in ('reg', 'in'):
            found[-1][2 if x[0] == 'reg' else 3][x[1]] = int(x[2], 16)
        elif x[0] == 'mem' and found[-1][1] == 'zero':
            sys.exit(f'{found[-1][0]}: a memory that is not zero')
size = [sum((d['w'] + 15) // 16 * d.get('profondita', 1) for d in doc[k].values()) for k in ('registri', 'uscite', 'memorie')]
full = 0
for label, kind, regs, inputs in found:
    if kind != 'zero':
        full += 1
        continue
    if not regs.keys() <= place.keys() or not inputs.keys() <= set(INPUTS):
        sys.exit(f'{label}: a name that is not in the chip')
    truth.R = {i: regs.get(n, 0) for n, i in place.items()}
    truth.M = {i: [0] * d['profondita'] for i, d in f.mems.items()}
    with open(f'{out}/{label}.bin', 'wb') as h:
        h.write(struct.pack('<4q', 0x53455441545358, 1, size[0], sum(size)))
        h.write(b'\1' + b''.join(words(regs.get(n, 0), d['w']) for n, d in doc['registri'].items()))
        h.write(struct.pack('<4Q', *(inputs.get(n, 0) for n in INPUTS)))
        truth.imposta({n: inputs.get(n, 0) for n in INPUTS})
        outputs = truth.valuta()
        truth.fronte()
        state = {**truth.stato(), **{n: truth.R[i] for n, i in place.items()}}
        h.write(b''.join(words(state[n], d['w']) for n, d in doc['registri'].items()) + b''.join(words(outputs[n], d['w']) for n, d in doc['uscite'].items())
                + b''.join(b''.join(words(x, d['w']) for x in state[n]) for n, d in doc['memorie'].items()))
print(f'{len(found) - full} states with the memories at zero written, {full} with full memories left to hard_states')
