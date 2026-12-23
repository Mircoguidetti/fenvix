"""Divide il chip fra le 8 FPGA in due passi, così il lavoro che serve alle altre FPGA (urgente) è diviso in parti uguali:
1. KaHyPar divide in 8 parti uguali i soli vertici che mandano un registro, pesati con le sole operazioni urgenti;
2. KaHyPar divide tutto il chip con quei vertici fermi, con lo stesso ipergrafo, lo stesso 3 % e lo stesso seme di oggi.
Chi manda dipende dalla divisione: si parte da quella di oggi e si ripete. Di tutti i giri si tiene quello col più piccolo
"lavoro urgente della FPGA più carica" (KaHyPar deve restare entro il 3 % sul totale: si controlla). KaHyPar non è modificato.
Le parole di questo conto sono prima di impacchettare i contatori e di scegliere le letture: quelle vere le dà prepara_corta.py.

Il controllo (--cieca) usa lo stesso grafo e gli stessi vincoli, un solo passo, senza guardare l'urgente.

Uso (python3 di sistema, che ha numpy, con PYTHONPATH sui pacchetti del venv, che ha kahypar): python3 dividi_urgenti.py GRAFO.pkl OGGI.pkl SEME USCITA.pkl [--cieca] [--giri 3]
USCITA.pkl ha la forma che vuole prepara_corta.py: blocco_pozzo, anticipa, fpga_nome.
"""
import argparse
import collections
import os
import pickle
import time

import numpy as np

F = 8
INI = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'dl', 'km1_kKaHyPar_sea20.ini')


class Grafo:
    def __init__(self, nome):
        with open(nome, 'rb') as f:
            self.__dict__.update(pickle.load(f))
        self.lettori = collections.defaultdict(list)            # registro -> vertici che lo leggono (il padrone escluso)
        ind, reg = self.letti
        for v in range(self.nv):
            for r in reg[ind[v]:ind[v + 1]].tolist():
                if self.padrone[r] != v:
                    self.lettori[r].append(v)
        self.archi = [self.arc[a:b].tolist() for a, b in zip(self.ind[:-1], self.ind[1:])]
        ai, av = self.arg
        self.args = [av[a:b].tolist() for a, b in zip(ai[:-1], ai[1:])]

    def blocco(self, divisione):
        """FPGA di ogni vertice, dalla divisione salvata (chiave del pozzo -> FPGA)."""
        b = np.full(self.nv, -1)
        for k, v in self.pozzi.items():
            assert b[v] in (-1, divisione[k]), f'vertice spezzato: {k}'
            b[v] = divisione[k]
        assert (b >= 0).all()
        return b

    def mandati(self, b):
        """registri letti da un'altra FPGA -> le FPGA che li leggono."""
        return {r: s for r, l in self.lettori.items() if (s := {int(b[v]) for v in l} - {int(b[self.padrone[r]])})}

    def cono(self, registri):
        """operazioni da cui dipende il valore dopo di quei registri."""
        visti, pila = set(), [self.prossimo[r] for r in registri]
        while pila:
            x = pila.pop()
            if x is None or x < 0 or x in visti:
                continue
            visti.add(x)
            pila += self.args[x]
        return visti

    def conto(self, b, peso=None):
        """per FPGA: operazioni (con le copie), operazioni urgenti, parole mandate (una volta per chi le legge), parole ricevute.
        Con `peso` (pesi.py) istruzioni al posto di operazioni."""
        peso = np.ones(len(self.args)) if peso is None else peso
        ind, op = self.coni
        ops, urg, da, a = [], [], [0] * F, [0] * F
        man = self.mandati(b)
        for r, s in man.items():
            for q in s:
                da[b[self.padrone[r]]] += int(self.parole[r])
                a[q] += int(self.parole[r])
        for p in range(F):
            segno = np.zeros(len(self.args), bool)
            for v in np.flatnonzero(b == p):
                segno[op[ind[v]:ind[v + 1]]] = True
            ops.append(round(float(peso[segno].sum())))
            urg.append(round(float(peso[list(self.cono([r for r in man if b[self.padrone[r]] == p]))].sum())))
        km1 = sum((len({int(b[v]) for v in p}) - 1) * int(w) for p, w in zip(self.archi, self.pesi_archi)) / 4     # SCALA di dividi_fpga
        return dict(ops=ops, urgenti=urg, da=da, a=a, km1=km1)


def kahypar_parti(nv, archi, pesi_archi, pesi, seme, eps, fermi=None):
    import kahypar
    ind, arc = [0], []
    for p in archi:
        arc += p
        ind.append(len(arc))
    h = kahypar.Hypergraph(nv, len(archi), ind, arc, F, pesi_archi, pesi)
    for v, x in (fermi or {}).items():
        h.fixNodeToBlock(v, int(x))
    c = kahypar.Context()
    c.loadINIconfiguration(INI)
    c.setK(F)
    c.setEpsilon(eps)
    c.setSeed(seme)
    c.suppressOutput(True)
    kahypar.partition(h, c)
    return [h.blockID(v) for v in range(nv)]


class Uniti:
    """i vertici con i contatori di uno stesso registro nuovo diventano uno solo (se no A2 non li può impacchettare)."""

    def __init__(self, g):
        padre = list(range(g.nv))

        def trova(x):
            while padre[x] != x:
                x = padre[x]
            return x
        for gruppo in g.insieme:
            for v in gruppo[1:]:
                a, b = trova(gruppo[0]), trova(v)
                padre[max(a, b)] = min(a, b)
        self.di = np.unique([trova(v) for v in range(g.nv)], return_inverse=True)[1]
        self.n = int(self.di.max()) + 1

    def archi(self, archi, pesi):
        """archi sui vertici uniti; quelli rimasti con un vertice solo spariscono, quelli uguali si sommano."""
        r = collections.Counter()
        for p, w in zip(archi, pesi):
            q = tuple(sorted({int(self.di[v]) for v in p}))
            if len(q) > 1:
                r[q] += int(w)
        voci = sorted(r.items())
        return [list(p) for p, _w in voci], [w for _p, w in voci]


def passo_urgenti(g, u, b, seme, eps):
    """{vertice unito che manda: FPGA}, con le operazioni urgenti divise in parti uguali."""
    man = g.mandati(b)
    di_v = collections.defaultdict(list)
    for r in man:
        di_v[int(u.di[g.padrone[r]])].append(r)
    vs = sorted(di_v)
    coni = [g.cono(di_v[v]) for v in vs]
    quanti = collections.defaultdict(list)                      # operazione -> vertici urgenti che la contengono
    for i, c in enumerate(coni):
        for x in c:
            quanti[x].append(i)
    pesi = [0.0] * len(vs)
    reti = collections.Counter()
    for l in quanti.values():
        for i in l:
            pesi[i] += 1 / len(l)
        if len(l) > 1:
            reti[tuple(l)] += 4
    num = {v: i for i, v in enumerate(vs)}
    for r in man:                                               # registri mandati letti da altri vertici che mandano
        l = {num[x] for y in g.lettori[r] if (x := int(u.di[y])) in num} | {num[int(u.di[g.padrone[r]])]}
        if len(l) > 1:
            reti[tuple(sorted(l))] += 4 * int(g.parole[r])
    voci = sorted(reti.items())
    parti = kahypar_parti(len(vs), [list(p) for p, _w in voci], [w for _p, w in voci], [max(1, round(x)) for x in pesi], seme, eps)
    return dict(zip(vs, parti))


def salva(g, b, conto, uscita):
    """la divisione nella forma che legge prepara_corta.py."""
    dopo = {k: int(b[v]) for k, v in g.pozzi.items()}
    ant = [q for _n, q in sorted((int(k[1].split('/')[1]), q) for k, q in dopo.items() if k[0] == 'r' and k[1].startswith('anticipa/'))]
    with open(uscita, 'wb') as f:
        pickle.dump(dict(blocco_pozzo=dopo, anticipa=ant, fpga_nome={n: dopo['r', n] for n in g.nomi}, conto=conto, fnx_sha=g.fnx_sha), f)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('grafo')
    a.add_argument('oggi')
    a.add_argument('seme', type=int)
    a.add_argument('uscita')
    a.add_argument('--cieca', action='store_true')
    a.add_argument('--giri', type=int, default=3)
    a.add_argument('--eps-urgenti', type=float, default=0.03)
    x = a.parse_args()
    t0 = time.time()
    g = Grafo(x.grafo)
    with open(x.oggi, 'rb') as f:
        oggi = pickle.load(f)
    assert oggi['fnx_sha'] == g.fnx_sha, 'divisione e grafo di due chip diversi'
    b = g.blocco(oggi['blocco_pozzo'])

    def dici(nome, b):
        c = g.conto(b)
        print(f'{nome}: km1 {c["km1"]:.0f}, urgenti {c["urgenti"]}, operazioni {c["ops"]}, parole {sum(c["a"])}, in arrivo {c["a"]}, in uscita {c["da"]}, '
              f'{time.time() - t0:.0f} s', flush=True)
        return c
    dici('oggi', b)
    u = Uniti(g)
    archi, pesi_archi = u.archi(g.archi, g.pesi_archi)
    pesi = np.bincount(u.di, weights=g.pesi).astype(int).tolist()
    trovate = []
    for giro in range(1 if x.cieca else x.giri):
        fermi = None if x.cieca else passo_urgenti(g, u, b, x.seme, x.eps_urgenti)
        parti = np.array(kahypar_parti(u.n, archi, pesi_archi, pesi, x.seme, 0.03, fermi))
        b = parti[u.di]
        per_fpga = np.bincount(parti, weights=pesi, minlength=F)
        assert per_fpga.max() <= 1.03 * np.ceil(sum(pesi) / F) + 1, per_fpga
        trovate.append((dici('cieca' if x.cieca else f'giro {giro + 1}, vertici che mandano {len(fermi)}', b), b))
    c, b = min(trovate, key=lambda t: max(t[0]['urgenti']))
    salva(g, b, c, x.uscita)
    print(f'tenuta quella con {max(c["urgenti"])} operazioni urgenti nella FPGA più carica', flush=True)


if __name__ == '__main__':
    main()
