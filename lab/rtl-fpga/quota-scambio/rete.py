"""Una FPGA come grafo del calendario, con gli arrivi dalle altre FPGA (PIANO.md §3, passi 1 e 2).

I nodi e le dipendenze li fa `calendario.pianifica` della fase 2, usato da fuori: qui si spegne solo la scelta dei tempi e dei
registri, che si rifà con lista.cpp. In più, per ogni parola che arriva da un'altra FPGA, i nodi della v4 (ISA-v4 §3):
  XRCV in un core che la legge (costa un'istruzione), e per gli altri core o un altro XRCV o un SEND da quel core.
"""
import collections
import ctypes
import os
import pickle
import sys

import numpy as np

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'fase2', 'compilatore'), os.path.join(QUI, '..', 'fase2', 'motore'),
                os.path.join(QUI, '..', 'fase1', 'fnxir')]
import calendario as CAL  # noqa: E402

L = 14
LISTA = os.environ.get('QUOTA_LISTA', '/tmp/q/lista.so')       # g++ -O2 -shared -fPIC -o /tmp/q/lista.so lista.cpp
TIPI = ('op', 'invio', 'scrivi', 'copia', 'xinvio', 'xrcv', 'gira')     # gira: SEND di un valore preso con XRCV
OP, INVIO, SCRIVI, COPIA, XINVIO, XRCV, GIRA = range(7)
_so = None


def so():
    global _so
    if _so is None:
        _so = ctypes.CDLL(LISTA)
    return _so


def _p(a):
    assert a.dtype == np.int32 and a.flags['C_CONTIGUOUS']
    return a.ctypes.data_as(ctypes.POINTER(ctypes.c_int32))


def salti(a, b, NX, NY):
    return (b % NX - a % NX) % NX + (b // NX - a // NX) % NY


class Fpga:
    def __init__(self, cartella, p):
        with open(os.path.join(cartella, f'fpga{p}.pkl'), 'rb') as f:
            d = pickle.load(f)
        self.p, self.W, self.div, self.vcpl, self.arrivi = p, d['W'], d['div'], d['vcpl'], d['arrivi']
        self.NX, self.NY = self.div.NX, self.div.NY
        self.esporta = d['esporta']
        self.rifai(self.div)

    def rifai(self, div):
        """il grafo per una divisione fra i core (quella di A2, o una spostata)."""
        self.div = div
        vecchi = CAL._calendario, CAL._registri
        CAL._calendario, CAL._registri = (lambda *a: None), (lambda *a: None)
        try:
            self.P = P = CAL.pianifica(self.W, div, L, self.esporta)
        finally:
            CAL._calendario, CAL._registri = vecchi
        nodi = P.nodi
        self.base = dict(core=[z.core for z in nodi], tipo=[TIPI.index(z.tipo) for z in nodi],
                         dest=[z.dest if z.tipo in ('invio', 'copia') else -1 for z in nodi], h=[z.h for z in nodi],
                         val=[-1 if z.x is None else z.x for z in nodi])
        self.archi = [(z.n, s.n, c) for z in nodi for s, c in z.succ]
        self.xinvii = [(z.n, z.dest) for z in nodi if z.tipo == 'xinvio']                  # (nodo, casella)
        self.lettori = collections.defaultdict(lambda: collections.defaultdict(list))       # parola -> core -> nodi
        for z in nodi:
            for x in set(z.legge):
                if x in self.arrivi:
                    self.lettori[x][z.core].append(z.n)
        self.carico = collections.Counter(self.base['core'])
        self.k_di = [-1 if z.k is None else z.k for z in nodi]                              # istruzione FNX-W di ogni nodo `op`

    def alleggerisci(self):
        """butta i nodi (circa 400 MB per FPGA): resta il programma, il grafo già fatto non cambia, `rifai` li rifà."""
        self.P = self.base = self.archi = None

    def grafo(self, entrate=None):
        """entrate: {parola: (core che fa XRCV, ...)}: gli altri lettori ricevono un SEND dal primo. None: niente XRCV, i valori ci
        sono dal ciclo 0 (il core di oggi)."""
        b = {k: list(v) for k, v in self.base.items()}
        archi, xrcv = list(self.archi), []

        def nodo(core, tipo, dest, h, val):
            for k, v in zip(('core', 'tipo', 'dest', 'h', 'val'), (core, tipo, dest, h, val)):
                b[k].append(v)
            return len(b['core']) - 1
        for x, chi in (entrate or {}).items():
            fatti = {}
            for c in chi:
                fatti[c] = n = nodo(c, XRCV, -1, 0, x)
                xrcv.append((n, x))
                archi += [(n, r, L) for r in self.lettori[x].get(c, ())]
            for c in self.lettori[x]:
                if c not in fatti:
                    h = salti(chi[0], c, self.NX, self.NY)
                    n = nodo(chi[0], GIRA, c, h, x)
                    archi.append((fatti[chi[0]], n, L))
                    archi += [(n, r, L + h + 1) for r in self.lettori[x][c]]
        return Grafo(self, b, archi, xrcv)


class Grafo:
    def __init__(self, f, b, archi, xrcv):
        self.f, self.n = f, len(b['core'])
        self.core, self.tipo, self.dest, self.h, self.val = (np.array(b[k], np.int32) for k in ('core', 'tipo', 'dest', 'h', 'val'))
        a = np.array(archi, np.int32).reshape(-1, 3)
        a = a[np.argsort(a[:, 0], kind='stable')]
        self.da, self.succ, self.peso = a[:, 0].copy(), a[:, 1].copy(), a[:, 2].copy()
        self.inizio = np.searchsorted(self.da, np.arange(self.n + 1)).astype(np.int32)
        self.rete = np.isin(self.tipo, (INVIO, COPIA, GIRA))
        self.dura = np.where(self.rete, L + self.h + 1, L).astype(np.int32)     # dall'emissione all'effetto
        self.xs = np.array([n for n, _s in f.xinvii], np.int32)
        self.casella = np.array([s for _n, s in f.xinvii], np.int32)
        self.xr = np.array([n for n, _x in xrcv], np.int32)
        self.xr_parola = [f.arrivi[x] for _n, x in xrcv]                          # (FPGA che manda, casella)

    def priorita(self, coda):
        prio = np.zeros(self.n, np.int32)
        assert so().priorita(self.n, _p(self.inizio), _p(self.succ), _p(self.peso), _p(coda), _p(prio)) == 0, 'cerchio'
        return prio

    def calendario(self, testa=None, coda=None, prio=None):
        testa = np.zeros(self.n, np.int32) if testa is None else testa
        coda = self.dura if coda is None else coda
        prio = self.priorita(coda) if prio is None else prio
        t = np.full(self.n, -1, np.int32)
        assert so().calendario(self.n, self.f.NX, self.f.NY, L, _p(self.core), _p(self.dest), _p(self.inizio), _p(self.succ), _p(self.peso),
                               _p(testa), _p(prio), _p(t)) >= 0, 'nodi mai pronti'
        return t

    def teste(self, testa=None):
        out = np.zeros(self.n, np.int32)
        testa = np.zeros(self.n, np.int32) if testa is None else testa
        assert so().teste(self.n, _p(self.core), _p(self.inizio), _p(self.succ), _p(self.peso), _p(testa), _p(out)) == 0
        return out

    def jackson(self, teste, prio):
        """per core: sotto questo periodo nessun calendario di questa divisione può scendere, con queste teste e code."""
        out = np.zeros(self.f.NX * self.f.NY, np.int32)
        so().jackson(self.n, len(out), _p(self.core), _p(teste), _p(prio), _p(out))
        return out
