"""The FNX-IR version 2 of a chip from FIRRTL with its asynchronous resets, and the report of the converter, for genera.py --fnx --rapporto:
what g4/fnx_da_firrtl.py does for version 0, with the converter of N5 (n5-clock/fnxir2/converti2.py) instead.
Usage: venv/bin/python -I rocket_v2.py FILE.fir FILE.anno.json NAME=PERIOD[@PHASE] OUT_FOLDER"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'n5-clock', 'fnxir2'))
import converti2 as C2  # noqa: E402

fir, notes, clock, out = sys.argv[1:]
os.makedirs(out, exist_ok=True)
mlir, info = C2.C.mlir_da_firrtl(fir, notes, ignora_sconosciute=True)
f, report = C2.converti2_testo(mlir, 'firrtl', C2.leggi_clock([clock]))
with open(os.path.join(out, 'chip.fnx2'), 'w') as fh:
    fh.write(f.testo())
with open(os.path.join(out, 'rapporto2.json'), 'w') as fh:
    json.dump(report, fh)
print(f'{f.nome}: {len(f.nodi)} operations, {len(f.regs)} registers, {len(f.mems)} memories, asynchronous: '
      + ', '.join(f.regs[q]['nome'] for q in f.areset) + f'; {info}')
