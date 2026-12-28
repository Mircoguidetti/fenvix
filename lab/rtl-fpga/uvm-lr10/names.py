"""A finished program of multi-fpga for engine_v4.cpp: the program as run_v4.cpp reads it, and the names of its state in the same order.

    python names.py EXPORT_DIR CHIP.fnx NAME --work FOLDER OUT        -> OUT.run, OUT.names       (EXPORT_DIR: lr10-v4-run of pinned.sh, for export.py)

OUT.names, one line each: "register NAME WIDTH", "memory NAME WIDTH DEPTH WORDS EARLY" (WORDS: of 16 bits in one element; EARLY: 1 if the program reads it one cycle early:
a host that writes it while the engine stands still would leave an old word in the register of the read, so the engine refuses). Inputs and outputs are already in OUT.run.
A memory of the packet logic, that UVM does write, must not be one of those: run_early.py refuses.
"""
import os
import sys

export_dir, chip, name, flag, work, out = sys.argv[1:]
if flag != '--work':
    sys.exit(__doc__)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import run_early  # noqa: E402  (it puts the compiler in the path)
sys.path.insert(0, export_dir)
import export  # noqa: E402

m = export.fast_multi.Machine.from_files(name)
early = set(run_early.Early(chip, work, m).memories)
early |= {'u_logic/' + n.split('/', 3)[3] for n in m.doc['memorie'] if n.startswith(run_early.COPY)}        # near.py: a write to the first copy alone would leave the others old
export.write(m, out + '.run')
with open(out + '.names', 'w', encoding='utf-8') as h:
    for n in m.places:
        h.write(f'register {n} {m.doc["registri"][n]["w"]}\n')
    for n, x in m.doc['memorie'].items():
        h.write(f'memory {n} {x["w"]} {x["profondita"]} {x["parole_per_voce"]} {int(n in early)}\n')
print(f'{len(m.places)} registers, {len(m.doc["memorie"])} memories, {len(early)} of them read early or with copies, none of the packet logic; isa {m.doc["isa"]}, {m.doc["vcpl"]} cycles')
