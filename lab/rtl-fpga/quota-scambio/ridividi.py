"""Divide una FPGA fra i core in due passi, così il lavoro che serve alle altre FPGA (urgente) è sparso su tutti i core:
1. KaHyPar divide in k parti uguali le sole istruzioni urgenti: quelle da cui dipende un XSEND. Con BANDE > 1 lo fa a fette, dalle
   prime a poter partire alle ultime, ogni fetta con le precedenti ferme: così i core hanno lavoro urgente uguale anche nel tempo;
2. KaHyPar divide tutto il programma, con quelle istruzioni ferme dove sono (`fixNodeToBlock`), con lo stesso 3 % di oggi sul totale.
Il resto (iperarchi, memorie, posti sul toro) è quello di fase2/compilatore/dividi.py, usato da fuori. KaHyPar non è modificato.

Uso (python del venv): python -I ridividi.py CARTELLA FPGA EPS_URGENTI SEME USCITA.pkl [BANDE]
"""
import collections
import os
import pickle
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'fase2', 'compilatore'), os.path.join(QUI, '..', 'fase2', 'motore'),
                os.path.join(QUI, '..', 'fase1', 'fnxir')]
import dividi as D  # noqa: E402
from compila import parole_per_core  # noqa: E402
from legalizza import CAMPI_REG  # noqa: E402


def urgenti(W, esporta):
    """le istruzioni (non SET) da cui dipende il `next` di una parola mandata a un'altra FPGA."""
    prod = D.produttori(W)
    nxt = {x: n for s in W.stato.values() for x, n in zip(s['parole'], s['next'])}
    pila, visti = [prod[nxt[x]] for x in esporta if nxt[x] in prod], set()
    while pila:
        k = pila.pop()
        if k in visti or W.istr[k]['nome'] == 'SET':
            continue
        visti.add(k)
        pila += [prod[W.istr[k][c]] for c in CAMPI_REG if c in W.istr[k] and W.istr[k][c] in prod]
    return visti


def _parti(pesi, archi, k, seme, eps, fermi=None):
    import kahypar
    idx, pin = [0], []
    for p in archi:
        pin += p
        idx.append(len(pin))
    h = kahypar.Hypergraph(len(pesi), len(archi), idx, pin, k, [1] * len(archi), pesi)
    for v, b in (fermi or {}).items():
        h.fixNodeToBlock(v, b)
    ctx = kahypar.Context()
    ctx.loadINIconfiguration(D.INI)
    ctx.setK(k)
    ctx.setEpsilon(eps)
    ctx.setSeed(seme)
    ctx.suppressOutput(True)
    kahypar.partition(h, ctx)
    return [h.blockID(i) for i in range(len(pesi))], kahypar.connectivityMinusOne(h)


def livelli(W, urg):
    """per ogni istruzione urgente, quante istruzioni urgenti ha prima di sé sul cammino più lungo."""
    prod, liv = D.produttori(W), {}
    for i in sorted(urg):
        pila = [i]
        while pila:
            q = pila[-1]
            prima = [prod[W.istr[q][c]] for c in CAMPI_REG if c in W.istr[q] and W.istr[q][c] in prod]
            manca = [z for z in prima if z in urg and z not in liv]
            if manca:
                pila += manca
            else:
                liv[q] = max((liv[z] + 1 for z in prima if z in urg), default=0)
                pila.pop()
    return liv


def ridividi(W, esporta, k, eps_u, seme=1, eps=0.03, bande=1):
    g, t0 = D.Grafo(W), time.time()
    urg = urgenti(W, esporta)
    peso_u = collections.Counter(g.vertice[q] for q in urg)
    liv, posto = livelli(W, urg), {}
    for q in urg:
        posto[g.vertice[q]] = max(posto.get(g.vertice[q], 0), liv[q])
    ordine, parte_u, visto = sorted(peso_u, key=lambda v: (posto[v], v)), {}, 0
    fette = [[] for _ in range(bande)]
    for v in ordine:
        fette[min(bande - 1, visto * bande // sum(peso_u.values()))].append(v)
        visto += peso_u[v]
    vs = []
    for fetta in fette:
        vs += fetta
        num = {v: i for i, v in enumerate(vs)}
        archi_u = [p for p in ([num[x] for x in pin if x in num] for _v, pin, _s in g.archi) if len(p) >= 2]
        parti, km1_u = _parti([peso_u[v] for v in vs], archi_u, k, seme, eps_u, {num[v]: b for v, b in parte_u.items()})
        parte_u = {v: parti[i] for v, i in num.items()}
    t1 = time.time()
    pezzo, km1 = _parti(g.pesi, [p for _v, p, _s in g.archi], k, seme, eps, parte_u)
    assert all(pezzo[v] == b for v, b in parte_u.items()), 'KaHyPar ha spostato un vertice fermo'
    t2 = time.time()
    mem = D._memorie(W, g, pezzo, k, parole_per_core(W))
    traffico = collections.Counter()
    for _v, pin, src in g.archi:
        for b in {pezzo[x] for x in pin} - {pezzo[src]}:
            traffico[(pezzo[src], b)] += 1
    NX = 1
    while NX * NX < k:
        NX += 1
    NY = (k + NX - 1) // NX
    pos = D._posti(traffico, k, NX, NY, 'migliore')
    carico, car_u = collections.Counter(), collections.Counter()
    for v, b in enumerate(pezzo):
        carico[b] += g.pesi[v]
        car_u[b] += peso_u.get(v, 0)
    print(f'urgenti {len(urg)} su {sum(g.pesi)}; per core al più {max(car_u.values())} (media {len(urg) / k:.0f}); carico al più {max(carico.values())} '
          f'(media {sum(g.pesi) / k:.0f}); km1 {km1:.0f} (solo urgenti {km1_u:.0f}); secondi {t1 - t0:.0f} + {t2 - t1:.0f} + {time.time() - t2:.0f}', flush=True)
    return D.Divisione({i: pos[pezzo[v]] for i, v in g.vertice.items()}, {m: pos[p] for m, p in mem.items()}, NX, NY, k, km1, time.time() - t0)


if __name__ == '__main__':
    cartella, p, eps_u, seme, uscita = sys.argv[1], int(sys.argv[2]), float(sys.argv[3]), int(sys.argv[4]), sys.argv[5]
    with open(os.path.join(cartella, f'fpga{p}.pkl'), 'rb') as f:
        d = pickle.load(f)
    print(f'FPGA {p}, km1 di A2 {d["div"].km1:.0f}: ', end='', flush=True)
    div = ridividi(d['W'], d['esporta'], 96, eps_u, seme, bande=int(sys.argv[6]) if len(sys.argv) > 6 else 1)
    with open(uscita, 'wb') as f:
        pickle.dump(div, f)
