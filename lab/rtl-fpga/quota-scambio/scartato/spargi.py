"""Sparge fra i core di una FPGA il lavoro che serve alle altre FPGA.

Il compilatore divide le istruzioni fra i core contando quante sono, non quando servono: il lavoro che finisce in un XSEND è poco
(10-26 % di quello della FPGA) ma sta ammassato in pochi core, e quei core lo finiscono tardi. Qui si usa da fuori il taglio di alberi
della fase 2 (`sposta.taglia`): a ogni passo tutti i core che, con le code dello scambio, non possono finire entro `P` mandano
sottoalberi ai core con meno fretta. A differenza di `sposta.sposta` si tagliano più core insieme e non ci si ferma al primo passo che
non migliora; si tiene la divisione con il periodo più piccolo.
"""
import collections

import dividi as D
import sposta as SP


VARIANTI = ((128, 6, 24), (64, 6, 24), (32, 6, 24), (128, 8, 6), (64, 4, 6), (32, 8, 6), (16, 6, 24), (64, 8, 2), (16, 4, 6))    # (S, V, core tagliati insieme)


def spargi(f, prova, P, passi=20, varianti=VARIANTI):
    """f: Fpga; prova(div) -> (periodo, prio dei nodi di base, minimo di Jackson per core). Si parte sempre dalla divisione migliore: se un
    passo non migliora si prova la variante dopo; ci si ferma sotto P, dopo `passi`, o quando nessuna variante migliora.
    Torna (periodo, divisione, storia)."""
    g = D.Grafo(f.W)
    con_mem = set(g.memoria_di.values())
    div = f.div
    v, prio, minimo = prova(div)
    storia, quale, falliti, nodi = [(v, int(max(minimo)))], 0, 0, f.P.nodi
    while v > P and len(storia) <= passi and falliti < len(varianti):
        S, V, molti = varianti[quale]
        colli = sorted(range(len(minimo)), key=lambda c: (-minimo[c], c))
        colli = [c for i, c in enumerate(colli[:molti]) if minimo[c] > P or i < 2]      # se tutti stanno sotto P, i due più tirati
        for z, q in zip(nodi, prio):
            z.prio = int(q)
        stima = {c: int(m) for c, m in enumerate(minimo)}
        for c in colli:
            stima[c] += 10 ** 6                             # chi si alleggerisce non riceve
        core, mosse = dict(div.core), 0
        for c in colli:
            nuovo, _scelti, quante = SP.taglia(nodi, core, c, stima, g, con_mem, S, V, div.NX, div.NY)
            for q, n in collections.Counter(nuovo[k] for k in nuovo if nuovo[k] != core[k]).items():
                stima[q] += n
            core, mosse = nuovo, mosse + quante
        if mosse:
            div2 = D.Divisione(core, dict(div.mem_core), div.NX, div.NY, div.k, div.km1, div.secondi)
            f.rifai(div2)
            v2, prio2, minimo2 = prova(div2)
            storia.append((v2, int(max(minimo2))))
            if (v2, max(minimo2)) < (v, max(minimo)):
                v, prio, minimo, div, nodi, falliti = v2, prio2, minimo2, div2, f.P.nodi, 0
                continue
        quale, falliti = (quale + 1) % len(varianti), falliti + 1
    f.rifai(div)
    return v, div, storia
