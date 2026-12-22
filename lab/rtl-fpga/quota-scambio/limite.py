"""Il periodo sotto il quale nessun calendario può scendere con queste divisioni e queste XRCV, contando solo le dipendenze (PIANO.md §3, passo 5).

Una parola che entra nella FPGA p e serve a calcolare quello che p manda obbliga: XSEND >= XRCV + cammino. Un giro di parole fra le FPGA
dà P >= media dei (cammino + L + X) lungo il giro. I giri si fanno sulle parole, non sulle coppie di FPGA: vale per qualunque numero di lotti.
Si parte dal limite del calcolo; finché i cammini crescono senza fermarsi si cerca il giro che li fa crescere e P sale alla sua media.
Quando si fermano, P è il più piccolo possibile; ogni P più basso è escluso da un giro trovato davvero.
Uso: python3 limite.py CARTELLA 'FILE-%.pkl' X...
"""
import multiprocessing
import sys

import numpy as np

import rete
from insieme import grafo_di

NIENTE = -10 ** 7


class Parole:
    """i giri fra le parole. parola = (FPGA che la riceve, posto fra le sue XRCV)."""

    def __init__(self, grafi):
        self.g = grafi
        posto = {}
        for q, g in enumerate(grafi):
            for i, (o, s) in enumerate(g.xr_parola):
                posto.setdefault((o, s), []).append((q, i))
        # per ogni FPGA: (posizione fra gli XSEND, FPGA che la riceve, posto là)
        self.verso = [np.array([(j, q, i) for j, s in enumerate(g.casella.tolist()) for q, i in posto.get((p, s), ())], int).reshape(-1, 3)
                      for p, g in enumerate(grafi)]
        self.viene = {(q, i): (p, j) for p, v in enumerate(self.verso) for j, q, i in v.tolist()}
        self.prima = []                                         # per nodo, gli archi che ci entrano: (ordine, inizio)
        for g in grafi:
            o = np.argsort(g.succ, kind='stable')
            self.prima.append((o, np.searchsorted(g.succ[o], np.arange(g.n + 1))))

    def fine(self, p, f):
        g = self.g[p]
        testa = np.full(g.n, NIENTE, np.int32)
        testa[g.xr] = f[p]
        return g.teste(testa)

    def da_dove(self, p, f, fine, n):
        """l'XRCV da cui viene il cammino più lungo fino al nodo n, e quant'è lungo."""
        g, (ordine, inizio), arrivo = self.g[p], self.prima[p], int(fine[n])
        posto = {int(x): i for i, x in enumerate(g.xr)}
        while not (n in posto and fine[n] == f[p][posto[n]]):
            for a in ordine[inizio[n]:inizio[n + 1]]:
                d = int(g.da[a])
                if fine[d] + max(int(g.peso[a]), int(g.core[d] == g.core[n])) == fine[n]:
                    n = d
                    break
            else:
                raise AssertionError('cammino interrotto')
        return posto[n], arrivo - int(f[p][posto[n]])

    def giro(self, storia, X):
        """storia: i valori delle parole passo per passo. Dalla parola più alta si torna indietro, ogni volta alla parola che le ha dato quel
        valore al passo prima. Una parola ritrovata è salita: il giro in mezzo ha media sopra P. Torna (media, quante parole) o None."""
        q = max((q for q in range(len(self.g)) if len(storia[-1][q])), key=lambda q: storia[-1][q].max())
        y, quando = (q, int(storia[-1][q].argmax())), len(storia) - 1
        pesi, dove = [], {}
        while True:
            q, i = y
            while quando and storia[quando - 1][q][i] == storia[quando][q][i]:
                quando -= 1
            if y in dove:
                giro = pesi[dove[y]:]
                return sum(giro) / len(giro), len(giro)
            if not quando:
                return None
            dove[y] = len(pesi)
            p, j = self.viene[y]
            f = storia[quando - 1]
            k, lungo = self.da_dove(p, f, self.fine(p, f), int(self.g[p].xs[j]))
            pesi.append(lungo + rete.L + X)
            y, quando = (p, k), quando - 1

    def limite(self, X, minimo):
        """(P più piccolo >= minimo, parole del giro che lo decide: 0 se decide `minimo`)."""
        P, quante, cerca = minimo, 0, 16
        storia = [[np.zeros(len(g.xr), np.int64) for g in self.g]]
        while True:
            f = storia[-1]
            nuovo = [x.copy() for x in f]
            for p, v in enumerate(self.verso):
                e = self.fine(p, f)[self.g[p].xs[v[:, 0]]] + rete.L + X - P
                for q in range(len(self.g)):
                    k = v[:, 1] == q
                    np.maximum.at(nuovo[q], v[k, 2], e[k])
            if all((a == b).all() for a, b in zip(f, nuovo)):
                return P, quante
            storia.append(nuovo)
            if len(storia) > cerca:
                r = self.giro(storia, X)
                if r:
                    assert r[0] > P, (r, P)
                    P, quante, cerca, storia = int(np.ceil(r[0] - 1e-9)), r[1], 16, storia[:1]
                else:
                    cerca *= 2


if __name__ == '__main__':
    with multiprocessing.get_context('fork').Pool(3, maxtasksperchild=1) as pool:
        grafi = [r[0] for r in pool.map(grafo_di, [(sys.argv[1], p, sys.argv[2], False) for p in range(8)], chunksize=1)]
    carico = max(int(np.bincount(g.core).max()) for g in grafi)
    vuoto = max(int((g.teste() + g.dura).max()) for g in grafi)
    w = Parole(grafi)
    print(f'calcolo: istruzioni nel core più carico {carico}, cammino più lungo {vuoto}')
    for X in map(int, sys.argv[3:]):
        P, n = w.limite(X, max(carico, vuoto))
        print(f'X {X}: nessun calendario sotto {P} ({f"giro di {n} parole fra le FPGA" if n else "decide il calcolo"})', flush=True)
