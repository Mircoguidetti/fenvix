"""P3: il Rocket piccolo della fase 1 in FNX-IR, e la prova che in quei cicli il suo programma arriva alla fine giusta.

Uso: python rocket_piccolo.py USCITA.fnx [--cicli 12000]      (prima: bash ../installa-rocket.sh)
"""
import argparse
import glob
import os
import sys

import percorsi
sys.path[1:1] = [os.path.join(percorsi.LAB, 'fase1', 'fnxir'), os.path.join(percorsi.LAB, 'fase1', 'banco'), os.path.join(percorsi.LAB, 'fase1')]
import converti  # noqa: E402
import interprete  # noqa: E402
from prova_rocket import MEMORIA_MMIO, controllo_atteso  # noqa: E402

a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
a.add_argument('uscita')
a.add_argument('--cicli', type=int, default=12000)
x = a.parse_args()
D = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'src-rocket', 'gen-tiny-prova2')
testo, _i = converti.mlir_da_firrtl(os.path.join(D, 'FnxRocketTop.fir'), glob.glob(os.path.join(D, '*.anno.json'))[0], ignora_sconosciute=True)
f, _r = converti.converti_testo(testo, 'firrtl')
with open(x.uscita, 'w', encoding='utf-8') as h:
    h.write(f.testo())
it = interprete.Interprete(f)
for c in range(x.cicli):
    it.imposta({'reset': int(c < 20)})
    it.valuta()
    it.fronte()
p = it.stato()[MEMORIA_MMIO]
fine, valore = p[0] & 0xFFFFFFFF, p[0] >> 32
print(f'{len(f.nodi)} operazioni, {len(f.regs)} registri, {len(f.mems)} memorie; dopo {x.cicli} cicli: segno di fine {fine:#x}, valore {valore:#x} '
      f'(atteso {controllo_atteso():#x}), mcycle {p[2] & 0xFFFFFFFF}')
sys.exit(not (fine == 0xC0FFEE01 and valore == controllo_atteso()))
