"""lr10-fnxir: il FNX-IR di una conversione (converti.sh) fa le stesse cose del Verilog da cui viene? Interprete della fase 1 e
due Verilator 5.054 (x-assign 0 e 1, decisione P1) sullo stesso Verilog (quello in CARTELLA/src: reset già sincrono,
involucro FnxTop), confrontati a ogni ciclo su tutti i registri, le memorie e le uscite, con il banco della fase 1
(banco/verilator.py e banco/confronto.py, da fuori). Ingressi: reset alto per i primi --reset cicli, poi tutti gli altri
ingressi a caso ogni ciclo (seme fisso): non è un programma, ma muove le porte, la rete e i core.
Uso: python3 -I prova_verilator.py CARTELLA [--cicli 120] [--reset 12] [--seme 1] [--guasto N]
--guasto N: cambia un'operazione del FNX-IR (la N-esima and diventa or): il confronto si deve fermare.
"""
import argparse
import glob
import os
import random
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
F1 = os.path.join(QUI, '..', 'fase1')
sys.path[:0] = [os.path.join(F1, 'fnxir'), os.path.join(F1, 'banco')]
import fnx as FNX  # noqa: E402
import interprete  # noqa: E402
import verilator as V  # noqa: E402
from confronto import Differenza, confronta  # noqa: E402


class Banco:
    def __init__(self, ingressi, reset, seme):
        self.ing, self.n, self.r, self.finito = ingressi, reset, random.Random(seme), False

    def ingressi(self, k):
        return {n: (int(k < self.n) if n == 'reset' else self.r.getrandbits(w)) for n, w in self.ing}

    def osserva(self, k, o):
        pass

    def usate(self, k, o):
        return {}


p = argparse.ArgumentParser()
p.add_argument('cartella')
p.add_argument('--cicli', type=int, default=120)
p.add_argument('--reset', type=int, default=12)
p.add_argument('--seme', type=int, default=1)
p.add_argument('--guasto', type=int)
a = p.parse_args()
f = FNX.leggi_testo(open(os.path.join(a.cartella, 'dt.fnx')).read())
if a.guasto is not None:
    i = [i for i, n in f.nodi.items() if n[0] == 'and'][a.guasto]
    f.nodi[i] = ('or',) + tuple(f.nodi[i][1:])
ingressi = [(n, w) for _i, n, w in f.ingressi]
uscite = [(n, f.larghezza(v)) for n, v in f.uscite]
src = sorted(glob.glob(os.path.join(a.cartella, 'src', '*.sv'))) + sorted(glob.glob(os.path.join(a.cartella, 'src', '*top.mems.v')))
src.append(os.path.join(os.environ.get('FERMO', '/tmp/fermo'), 'lab/rtl-fpga/luce-giro4/rocket/plusarg_stub.v'))
t = time.time()
so = [os.path.join(a.cartella, f'vl{x}', 'libvl.so') for x in '01']
for x in '01':
    if not os.path.exists(so[int(x)]):
        V.compila(src, 'FnxTop', os.path.join(a.cartella, f'vl{x}'), ingressi, uscite, f.clock,
                  definizioni=('SYNTHESIS', 'PRINTF_COND=0', 'STOP_COND=0', 'ASSERT_VERBOSE_COND=0'), x_assign=x,
                  x_initial='0' if x == '0' else 'unique')
print(f'Verilator pronto in {time.time() - t:.0f} s', flush=True)
vl0 = V.ModelloVerilator(so[0], 'FnxTop', ingressi, uscite, f.clock)
vl1 = V.ModelloVerilator(so[1], 'FnxTop', ingressi, uscite, f.clock, rand_reset=1)
it = interprete.Interprete(f, 'generato')
t = time.time()
try:
    r = confronta(it, vl0, vl1, f, 'FnxTop', Banco(ingressi, a.reset, a.seme), a.cicli, 'verilog')
except Differenza as e:
    print(f'DIVERSI: {str(e)[:600]}')
    sys.exit(1)
print(f"UGUALI: {r['cicli']} cicli, seme {a.seme}, {r['registri_confrontati']} registri e {r['memorie_confrontate']} memorie; "
      f"bit-ciclo stretti {r['bit_ciclo_stretti']}, liberi perché dipendono da X {r['bit_ciclo_x']}; nomi mai stretti "
      f"{len(r['mai_stretti'])}; solo in Verilator {len(r['solo_verilator'])}; {time.time() - t:.0f} s")
