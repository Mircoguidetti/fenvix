"""The partition of a chip between 8 FPGAs, with another weight or another seed of KaHyPar, saved for `compile_multi.py --partition`.

    python split.py ops|words SEED CHIP.fnx OUT.json [--keep-dead-state]

The weights and the seed are those of `../../speed-ideas/weighted_split.py`, which changes them in memory. `ops 1` is the partition of the compiler.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.dirname(os.path.dirname(HERE))
weight, seed, chip, out, *keep = sys.argv[1:]
if keep not in ([], ['--keep-dead-state']):
    sys.exit(__doc__)
os.environ.update(SPLIT_WEIGHT=weight, SPLIT_SEED=seed)
sys.path.insert(0, os.path.dirname(HERE))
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
if not keep:
    f = morti.togli(f)[0]
g, _reads = anticipa.anticipa(catene_mux.catene_mux(f)[0])                      # the steps of `fronte.prepara` before the partition
d = dividi_fpga.dividi_fpga(g, 8)
fronte.salva_divisione(d, out)
print(f'split {weight} {seed}: words {d.km1}, operations {[len(x) for x in d.ops]}')
