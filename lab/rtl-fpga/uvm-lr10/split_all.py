"""The partition `words` of a chip between 8 FPGAs, with the state that no output needs kept (--keep-dead-state of compile_multi.py): UVM reads that state by name.

    python split_all.py SEED CHIP.fnx OUT.json [--without-dead-state]

multi-fpga/github/split.py takes that state away first, so its partition is of another circuit. With --without-dead-state it has to be the same as split.py's, byte for byte.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.dirname(HERE)
seed, chip, out, *more = sys.argv[1:]
if more not in ([], ['--without-dead-state']):
    sys.exit(__doc__)
os.environ.update(SPLIT_WEIGHT='words', SPLIT_SEED=seed)
sys.path.insert(0, os.path.join(LAB, 'multi-fpga'))
import lane  # noqa: E402, F401  (the folders of the compiler in the path)
import anticipa  # noqa: E402
import catene_mux  # noqa: E402
import dividi_fpga  # noqa: E402
import fnx  # noqa: E402
import fronte  # noqa: E402
import morti  # noqa: E402

sys.path.append(os.path.join(LAB, 'speed-ideas'))
sys.argv = ['weighted_split.py', LAB, '-']
import weighted_split  # noqa: E402

weighted_split.install()
with open(chip, encoding='utf-8') as h:
    f = fnx.leggi_testo(h.read())
if more:
    f = morti.togli(f)[0]
g, reads = anticipa.anticipa(catene_mux.catene_mux(f)[0])                       # the steps of `fronte.prepara` before the partition
d = dividi_fpga.dividi_fpga(g, 8)
fronte.salva_divisione(d, out)
print(f'split words {seed}: words {d.km1}, operations {[len(x) for x in d.ops]}, reads that can be done early {len(reads)}')
