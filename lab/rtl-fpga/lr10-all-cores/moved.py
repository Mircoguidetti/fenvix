"""Which registers and memories changed at least once in a run of the model, core by core.

Usage: python3 -I moved.py PROGRAM SAVED CORES       PROGRAM: name given to compila4.py. SAVED: written by run_model --save at the end.
The names of the registers of a core of the chip hold tile_prci_domain (core 0) or tile_prci_domain_N (core N); the rest is caches and network.
"""
import json
import re
import statistics
import struct
import sys

program, saved, cores = sys.argv[1], sys.argv[2], int(sys.argv[3])
with open(program + '.fnxp.json', encoding='utf-8') as h:
    doc = json.load(h)
with open(saved, 'rb') as h:
    data = h.read()
_program, _words, cycle, done_at, v, m, regs = struct.unpack_from('<2Q5q', data)
start = 56 + 2 * v + v + 2 * m
if regs != len(doc['registri']) or len(data) != start + regs + m or done_at < 0:
    sys.exit('the saved machine is not of this program, or its run is not finished')
# anticipa/...: registers added by the compiler for memories read one cycle early; they are not in the chip
register_moved = {n: x for n, x in zip(doc['registri'], data[start:start + regs]) if not n.startswith('anticipa/')}
words = data[start + regs:]
order = {(k['fpga'], k['core']): i for i, k in enumerate(doc['core'])}
size = doc['W']
if size * len(order) != m:
    sys.exit('the memory of the saved machine has another size')
memory_moved = {}
for name, d in doc['memorie'].items():
    at = order[d['fpga'], d['core']] * size + d['base']
    memory_moved[name] = any(words[at:at + d['profondita'] * d['parole_per_voce']])
print(f'{cycle} cycles: change {sum(register_moved.values())} of {len(register_moved)} registers of the chip, {sum(memory_moved.values())} of {len(memory_moved)} memories')
per_core = {}
for kind, moved in ((0, register_moved), (1, memory_moved)):
    for name, x in moved.items():
        found = re.search(r'(?:^|/)tile_prci_domain(?:_(\d+))?/', name)
        where = int(found.group(1) or 0) if found else 'rest'
        per_core.setdefault(where, [[0, 0], [0, 0]])[kind][0] += bool(x)
        per_core[where][kind][1] += 1
tiles = {k: x for k, x in per_core.items() if k != 'rest'}
if sorted(tiles) != list(range(cores)):
    sys.exit(f'cores found by name: {sorted(tiles)}')
share = [x[0][0] / x[0][1] for _k, x in sorted(tiles.items())]
print(f'in the {cores} cores: registers that change, lowest {min(share):.1%} (core {share.index(min(share))}), median {statistics.median(share):.1%}, highest {max(share):.1%} '
      f'(core {share.index(max(share))}); core 0: {tiles[0][0][0]} of {tiles[0][0][1]}')
if 'rest' in per_core:
    r = per_core['rest']
    print(f'outside the cores: {r[0][0]} of {r[0][1]} registers, {r[1][0]} of {r[1][1]} memories')
