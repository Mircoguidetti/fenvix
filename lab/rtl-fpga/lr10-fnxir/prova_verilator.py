"""lr10-fnxir: il FNX-IR di una conversione (converti.sh) fa le stesse cose del Verilog da cui viene? Interprete della fase 1 e
due Verilator 5.054 (x-assign 0 e 1, decisione P1) sullo stesso Verilog (quello in CARTELLA/src: reset già sincrono,
involucro FnxTop), confrontati a ogni ciclo su tutti i registri, le memorie e le uscite, con il banco della fase 1
(banco/verilator.py e banco/confronto.py, da fuori). Ingressi: reset alto per i primi --reset cicli, poi tutti gli altri
ingressi a caso ogni ciclo (seme fisso): non è un programma, ma muove le porte, la rete e i core.
Uso: python3 -I prova_verilator.py CARTELLA [--cicli 120] [--reset 12] [--seme 1] [--guasto N] [--da-zero] [--stato-a-caso [--ogni 10]] [--cerca-guasti Q]
--da-zero: i due Verilator partono tutti e due con lo stato a 0, come l'interprete: nessun bit è libero (con x-assign 1 e
stato iniziale a 1 la maggior parte dello stato dipende da X, perché rocket-chip non dà il reset ai dati).
--stato-a-caso: Verilator parte da zero, fa 3 cicli di reset, poi ogni registro e ogni memoria che sta nel FNX-IR prende un
valore a caso (scritto con VPI): si muove tutto il chip, anche i core, che da spenti con ingressi a caso non partono. Lo stato
che sta solo in Verilator (per esempio code che nessuno scrive mai, che CIRCT toglie) resta al suo valore. Lo stato a caso si rifà ogni --ogni cicli. A ogni ciclo lo stato di Verilator si copia nell'interprete, tutti e
due fanno un passo e si confronta tutto. Le letture oltre la fine di una memoria (uno stato a caso le fa, il chip vero no) si
trattano come in uguali_strade.py: 4 copie dell'interprete con 4 valori diversi, gli elementi che cambiano non si confrontano.
--guasto N: cambia un'operazione del FNX-IR (la N-esima and diventa or): il confronto si deve fermare, se in quei cicli
quell'operazione conta qualcosa. --cerca-guasti Q: Q guasti a caso, interprete guasto contro interprete buono (senza
Verilator): quanti si vedono nello stato o nelle uscite entro --cicli, cioè quanto la prova muove il chip.
"""
import argparse
import ctypes
import glob
import os
import random
import shutil
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
F1 = os.path.join(QUI, '..', 'fase1')
sys.path[:0] = [os.path.join(F1, 'fnxir'), os.path.join(F1, 'banco'), QUI]
import fnx as FNX  # noqa: E402
import interprete  # noqa: E402
import verilator as V  # noqa: E402
from confronto import Differenza, Mappa, confronta  # noqa: E402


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
p.add_argument('--da-zero', action='store_true')
p.add_argument('--stato-a-caso', action='store_true')
p.add_argument('--ogni', type=int, default=10)
p.add_argument('--cerca-guasti', type=int)
a = p.parse_args()
f = FNX.leggi_testo(open(os.path.join(a.cartella, 'dt.fnx')).read())
AND = [i for i, n in f.nodi.items() if n[0] == 'and']


def rompi(i, op):
    f.nodi[i] = (op,) + tuple(f.nodi[i][1:])


if a.guasto is not None:
    rompi(AND[a.guasto], 'or')
ingressi = [(n, w) for _i, n, w in f.ingressi]
uscite = [(n, f.larghezza(v)) for n, v in f.uscite]
if a.cerca_guasti:
    def corsa(rif=None):
        it, b, out, prima = interprete.Interprete(f, 'generato'), Banco(ingressi, a.reset, a.seme), [], None
        cambiati = set()
        for k in range(a.cicli):
            it.imposta(b.ingressi(k))
            u = it.valuta()
            it.fronte()
            st = it.stato()
            if rif is None:
                out.append((dict(u), {n: tuple(v) if isinstance(v, list) and len(v) <= 64 else v
                                      for n, v in st.items() if not isinstance(v, list) or len(v) <= 64}))
                cambiati |= {n for n, v in out[-1][1].items() if prima is not None and prima[n] != v}
                prima = out[-1][1]
            elif u != rif[k][0] or any((tuple(st[n]) if isinstance(v, tuple) else st[n]) != v for n, v in rif[k][1].items()):
                return k
        return (out, len(cambiati), len(prima)) if rif is None else None
    rif, cambiati, quanti = corsa()
    print(f'{a.cicli} cicli: registri e memorie piccole che cambiano almeno una volta {cambiati} su {quanti}', flush=True)
    visti = []
    for q in random.Random(a.seme).sample(range(len(AND)), a.cerca_guasti):
        rompi(AND[q], 'or')
        k = corsa(rif)
        rompi(AND[q], 'and')
        visti.append(k is not None)
        print(f'guasto {q}: ' + ('non si vede' if k is None else f'si vede al ciclo {k}'), flush=True)
    print(f'guasti visti {sum(visti)} su {len(visti)}')
    sys.exit(0)
src = sorted(glob.glob(os.path.join(a.cartella, 'src', '*.sv'))) + sorted(glob.glob(os.path.join(a.cartella, 'src', '*top.mems.v')))
src.append(os.path.join(os.environ.get('FERMO', '/tmp/fermo'), 'lab/rtl-fpga/luce-giro4/rocket/plusarg_stub.v'))
t = time.time()
so = [os.path.join(a.cartella, f'vl{x}', 'libvl.so') for x in '01']
for x in '0' if a.stato_a_caso else '01':
    if not os.path.exists(so[int(x)]):
        V.compila(src, 'FnxTop', os.path.join(a.cartella, f'vl{x}'), ingressi, uscite, f.clock,
                  definizioni=('SYNTHESIS', 'PRINTF_COND=0', 'STOP_COND=0', 'ASSERT_VERBOSE_COND=0'), x_assign=x,
                  x_initial='0' if x == '0' else 'unique')
print(f'Verilator pronto in {time.time() - t:.0f} s', flush=True)
if a.stato_a_caso:
    from uguali_strade import ConFuori
    vl0, r = V.ModelloVerilator(so[0], 'FnxTop', ingressi, uscite, f.clock), random.Random(a.seme)
    for _k in range(3):
        vl0.imposta({n: int(n == 'reset') for n, _w in ingressi})
        vl0.valuta()
        vl0.fronte()
    m = Mappa(f, 'FnxTop', *vl0.stato_grezzo(), 'verilog', None, vl0.cifre)
    if m.mancanti:
        sys.exit(f'nomi mancanti in Verilator: {m.mancanti[:5]}')
    prof = {d['nome']: d['profondita'] for d in f.mems.values()}
    vl0.lib.vl_imposta.argtypes = [ctypes.c_char_p, ctypes.c_char_p]

    def stato_a_caso():
        s0 = {}
        for d in f.regs.values():
            if not d['interno']:
                s0[d['nome']] = v = r.getrandbits(d['larghezza'])
                assert vl0.lib.vl_imposta(m.regs[d['nome']].encode(), f'{v:x}'.encode()) == 0, d['nome']
        for d in f.mems.values():
            nv, verso = m.mems[d['nome']]
            s0[d['nome']] = v = [r.getrandbits(d['larghezza']) for _ in range(d['profondita'])]
            for x in range(d['profondita']):
                assert vl0.lib.vl_imposta(f'{nv}[{x}]'.encode(), f'{v[verso(x)]:x}'.encode()) == 0, d['nome']
        if m.da_verilator(*vl0.stato_grezzo(), prof) != s0:
            sys.exit('lo stato scritto in Verilator non è quello riletto')
        return s0
    it, b = ConFuori(f), Banco(ingressi, a.reset, a.seme)
    t, confronti, saltati, cambiati = time.time(), 0, 0, set()
    for k in range(a.cicli):
        if k % a.ogni == 0:                     # stato nuovo a caso: dopo pochi cicli i bit di validità si svuotano
            s0 = stato_a_caso()
        ing, copie = b.ingressi(k), []
        for fuori in (0, (1 << 512) - 1, r.getrandbits(512), r.getrandbits(512)):
            it.R = {i: s0[d['nome']] if not d['interno'] else d['init'] for i, d in f.regs.items()}
            it.M = {i: list(s0[d['nome']]) for i, d in f.mems.items()}
            it.M['fuori'] = fuori
            it.imposta(ing)
            c = {('uscita', n): v for n, v in it.valuta().items()}
            it.fronte()
            c.update(it.stato())
            copie.append(c)
        vl0.imposta(ing)
        v = {('uscita', n): x for n, x in vl0.valuta().items()}
        vl0.fronte()
        s1 = m.da_verilator(*vl0.stato_grezzo(), prof)
        v.update(s1)
        for n, x in v.items():
            if any(c[n] != copie[0][n] for c in copie[1:]):
                saltati += 1
            elif x != copie[0][n]:
                print(f'DIVERSI: ciclo {k}, {n}: Verilator {str(x)[:200]}, interprete {str(copie[0][n])[:200]}')
                sys.exit(1)
            else:
                confronti += 1
        cambiati |= {n for n in s1 if s1[n] != s0[n]}
        s0 = s1
    print(f'UGUALI: {a.cicli} cicli, stato nuovo a caso ogni {a.ogni}, seme {a.seme}: {confronti} confronti di registri, memorie intere e '
          f'uscite, {saltati} non confrontati (letture oltre la memoria); registri e memorie che cambiano almeno una volta '
          f'{len(cambiati)} su {len(s0)}; {time.time() - t:.0f} s')
    sys.exit(0)
it = interprete.Interprete(f, 'generato')
vl0 = V.ModelloVerilator(so[0], 'FnxTop', ingressi, uscite, f.clock)
if a.da_zero:
    so[1] = os.path.join(a.cartella, 'vl0', 'libvl-copia.so')       # due copie: il modello ha variabili globali
    shutil.copy(so[0], so[1])
vl1 = V.ModelloVerilator(so[1], 'FnxTop', ingressi, uscite, f.clock, rand_reset=0 if a.da_zero else 1)
t = time.time()
try:
    r = confronta(it, vl0, vl1, f, 'FnxTop', Banco(ingressi, a.reset, a.seme), a.cicli, 'verilog')
except Differenza as e:
    print(f'DIVERSI: {str(e)[:600]}')
    sys.exit(1)
print(f"UGUALI: {r['cicli']} cicli, seme {a.seme}{', da zero' if a.da_zero else ''}, {r['registri_confrontati']} registri e {r['memorie_confrontate']} memorie; "
      f"bit-ciclo stretti {r['bit_ciclo_stretti']}, liberi perché dipendono da X {r['bit_ciclo_x']}; nomi mai stretti "
      f"{len(r['mai_stretti'])}; solo in Verilator {len(r['solo_verilator'])}; {time.time() - t:.0f} s")
