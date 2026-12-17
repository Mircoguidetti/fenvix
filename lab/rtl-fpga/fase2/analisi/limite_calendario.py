"""Voce C: quanto si può guadagnare cambiando solo il calendario (analisi, MISURATO sul calendario vero).

Per ogni FPGA prende il grafo del calendario (`calendario.Piano.nodi`: nodi, core, archi con contributo) e il VCPL
che dà il calendario a lista di oggi, e calcola tre limiti sotto i quali NESSUN calendario può scendere con la stessa
divisione e gli stessi nodi (la rete del toro non è contata: i limiti restano validi, sono solo meno stretti):
- `cammino`: il cammino più lungo del grafo, con la durata dell'ultimo nodo (L, o L + salti + 1 per un invio);
- `carico`: il core con più nodi: n nodi partono in n cicli diversi, l'ultimo finisce dopo almeno L;
- `core`: per ogni core, il problema a una macchina con testa e coda: ogni nodo j del core ha una testa r_j (il primo
  ciclo in cui può partire, dal cammino più lungo dalle sorgenti, senza contare gli altri core) e una coda q_j (il
  cammino più lungo da j alla fine, con la sua durata, cioè `prio`); il core fa partire un nodo per ciclo. Con durate
  di un ciclo e teste intere, la regola di Jackson (a ogni ciclo, fra i nodi già liberi, quello con la coda più
  lunga) dà il minimo esatto di max(t_j + q_j) per quel core da solo. Il massimo sui core è un limite valido per
  tutto il calendario, perché ogni calendario vero rispetta teste, code e un nodo per ciclo in ogni core.
Stampa per ogni FPGA: VCPL di oggi, i tre limiti, il core che dà il limite `core`, e il rapporto VCPL / limite.

Uso (da fase2/): venv/python analisi/limite_calendario.py FILE.fnx [F] [--k K] [--L L] [--senza-catene]
"""
import argparse
import collections
import hashlib
import heapq
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', 'motore'),
                os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import calendario  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402


def durata(z, L):
    return L + z.h + 1 if z.tipo in ('invio', 'copia') else L


def limiti(nodi, L):
    """(cammino, carico, core, core che dà il limite) per un calendario già fatto (prio calcolate da _priorita)."""
    testa = [0] * len(nodi)
    manca = [z.pred for z in nodi]
    pronti = [z for z in nodi if z.pred == 0]
    while pronti:                                   # teste: cammino più lungo dalle sorgenti, regole del calendario
        z = pronti.pop()
        for s, c in z.succ:
            testa[s.n] = max(testa[s.n], testa[z.n] + c, testa[z.n] + 1 if s.core == z.core else 0)
            manca[s.n] -= 1
            if manca[s.n] == 0:
                pronti.append(s)
    for z in nodi:                                  # code: la stessa formula di calendario._priorita
        assert z.prio >= durata(z, L)
    cammino = max(testa[z.n] + z.prio for z in nodi)
    per_core = collections.defaultdict(list)
    for z in nodi:
        per_core[z.core].append((testa[z.n], z.prio))
    carico = max(len(v) for v in per_core.values()) - 1 + L
    migliore, quale = 0, None
    for c, v in per_core.items():
        v.sort()
        h, i, t, fine = [], 0, 0, 0
        while i < len(v) or h:
            if not h and v[i][0] > t:
                t = v[i][0]
            while i < len(v) and v[i][0] <= t:
                heapq.heappush(h, -v[i][1])
                i += 1
            q = -heapq.heappop(h)
            fine = max(fine, t + q)
            t += 1
        if fine > migliore:
            migliore, quale = fine, c
    return cammino, carico, migliore, quale


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('F', type=int, nargs='?', default=8)
    a.add_argument('--k', type=int, default=256)
    a.add_argument('--senza-catene', action='store_true')
    a.add_argument('--L', type=int, default=14)
    x = a.parse_args()
    testo = open(x.fnx).read()
    print(f'# {x.fnx} (sha {hashlib.sha256(testo.encode()).hexdigest()[:16]}), F {x.F}, k {x.k} per FPGA, catene '
          f'{"no" if x.senza_catene else "sì"}, L {x.L}')
    f = fnx.leggi_testo(testo)
    del testo
    righe = []
    originale = calendario._registri

    def avvolta(P, W):
        r = originale(P, W)
        cammino, carico, core, quale = limiti(P.nodi, x.L)
        assert P.vcpl >= max(cammino, carico, core), (P.vcpl, cammino, carico, core)
        righe.append((P.vcpl, cammino, carico, core, quale, len(P.nodi)))
        return r
    calendario._registri = avvolta
    t0 = time.time()
    _d, _p, info = compila_fpga.compila_fpga(f, x.F, k=x.k, L=x.L, catene=not x.senza_catene, sposta=False)
    print(f'VCPL {info["vcpl"]}, per FPGA {info.get("vcpl_fpga", [info["vcpl"]])}; {time.time() - t0:.0f} s')
    for i, (v, cammino, carico, core, quale, n) in enumerate(righe):
        lim = max(cammino, carico, core)
        print(f'FPGA {i}: VCPL {v}; limiti cammino {cammino}, carico {carico}, core {core} (core {quale}); '
              f'nodi {n}; VCPL / limite {v / lim:.2f}')
    v = info['vcpl']
    lim = max(max(r[1:4]) for r in righe)
    print(f'Tutto: VCPL {v}, limite (la FPGA con il limite più alto) {lim}, VCPL / limite {v / lim:.2f}')


if __name__ == '__main__':
    main()
