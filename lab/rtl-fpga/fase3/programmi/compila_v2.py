"""Programmi ISA v2 (banco diviso) dal compilatore della fase 2 usato da fuori (docs/rtl-fpga/fase3/PROGETTO-fase3.md, P2).

Il compilatore della fase 2 (`lab/rtl-fpga/fase2/compilatore/`) scrive `isa` = 1 e sceglie i registri senza guardare
le parti (ISA.md §9). Qui non si cambia nessun suo file: solo dentro questo processo si sostituisce
`calendario._registri` (l'unica scelta dei registri, `calendario.py` r. 268-320) con una scansione lineare a due parti:
- parte della pipeline, registri 0 ... R − Rn − 1: valori scritti da istruzioni del core (nodi `op`), padroni delle
  parole di stato (scritti da `scrivi`, un `OR`), costanti e ingressi (scritti dall'host, che può scrivere ovunque);
- parte della rete, registri R − Rn ... R − 1: valori che arrivano con un `SEND` (nodi `invio`) e copie delle parole di
  stato (scritte dai `SEND` dei nodi `copia`).
Il calendario non cambia: `_registri` gira dopo il calendario e ne legge solo i tempi. Il documento esce con `isa` = 2 e
`Rn`. È uno strumento di prova della fase 3, non il compilatore v2 (che è un lavoro a parte).

Solo F = 1 (`compila.compila`): con F > 1 gli arrivi dello scambio fra FPGA andrebbero contati a parte.

Uso da Python: `compila(fnx, k=None, L=14, Rn=256, v2=True)` -> (doc, prog, info); con v2=False il compilatore di oggi.
"""
import collections
import heapq
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
COMP = os.path.join(QUI, '..', '..', 'fase2', 'compilatore')
sys.path[:0] = [COMP]
import calendario as CAL  # noqa: E402
import compila as COMPILA  # noqa: E402
import compila_fpga  # noqa: E402

R = 2048
INF = float('inf')
ORIGINALE = CAL._registri


class ErroreParti(CAL.ErroreRegistri):
    """un core non sta in una delle due parti. È un ErroreRegistri, quindi il compilatore chiama `registri.ripara`;
    ma ripara conta i registri con l'allocatore v1 (`_conta_registri`, non sostituito qui) e non sposta niente: il
    risultato è lo stesso ErroreParti, mai un programma sbagliato (revisione P1-P2, B1)."""


def _scansione(vite, fissi, primo, ultimo, c, quale):
    """scansione lineare come `calendario._alloca`, dentro [primo, ultimo]: fissi prima, poi le vite per inizio."""
    reg = {}
    for x in fissi:
        reg[x] = primo + len(reg)
    prossimo = primo + len(reg)
    liberi, occupati = [], []
    for inizio, fine, x in sorted(vite, key=lambda v: (v[0], v[2])):
        while occupati and occupati[0][0] <= inizio:
            heapq.heappush(liberi, heapq.heappop(occupati)[1])
        if liberi:
            r = heapq.heappop(liberi)
        else:
            r, prossimo = prossimo, prossimo + 1
        reg[x] = r
        heapq.heappush(occupati, (fine, r))
    usati = max(reg.values(), default=primo - 1) - primo + 1
    if usati > ultimo - primo + 1:
        raise ErroreParti(f'core {c}: {usati} registri nella parte {quale}, più di {ultimo - primo + 1}')
    return reg, usati


def alloca_v2(P, W, Rn, ferma=True):
    """come `calendario._alloca`, con le due parti dell'ISA v2."""
    nodi = P.nodi
    fine_lettura = collections.defaultdict(lambda: -1)
    for z in nodi:
        for x in z.legge:
            fine_lettura[(z.core, x)] = max(fine_lettura[(z.core, x)], z.t)
    padroni, copie = collections.defaultdict(set), collections.defaultdict(set)
    for x, o in P.padrone.items():
        padroni[o].add(x)
        for c in P.copie[x]:
            copie[c].add(x)
    vite_p, vite_n = collections.defaultdict(list), collections.defaultdict(list)
    uscite = {x for _n, _w, xs in W.uscite for x in xs}
    for z in nodi:
        if z.tipo == 'op' and z.scrive is not None:
            fine = INF if z.scrive in uscite else fine_lettura[(z.core, z.scrive)]
            vite_p[z.core].append((z.t, max(fine, z.t), z.scrive))
        elif z.tipo == 'invio':
            vite_n[z.dest].append((z.t, fine_lettura[(z.dest, z.x)], z.x))
    tutti = set(vite_p) | set(vite_n) | set(padroni) | set(copie) | set(P.cost) | set(P.ingr)
    for c in sorted(tutti):
        fissi_p = sorted(padroni.get(c, ())) + sorted(P.cost.get(c, {})) + sorted(P.ingr.get(c, ()))
        doppi = set(fissi_p) & copie.get(c, set())
        if doppi:          # un valore che è padrone (o costante, ingresso) e copia nello stesso core: non succede
            raise CAL.ErroreCalendario(f'core {c}: valori sia della pipeline sia della rete: {sorted(doppi)[:5]}')
        try:
            rp, up = _scansione(vite_p[c], fissi_p, 0, R - Rn - 1, c, 'della pipeline')
            rn, un = _scansione(vite_n[c], sorted(copie.get(c, ())), R - Rn, R - 1, c, 'della rete')
        except ErroreParti:
            if ferma:
                raise
            continue
        comuni = set(rp) & set(rn)
        if comuni:
            raise CAL.ErroreCalendario(f'core {c}: valori in tutte e due le parti: {sorted(comuni)[:5]}')
        P.registri_usati[c] = up + un
        P.parti = getattr(P, 'parti', {})
        P.parti[c] = (up, un)
        for x, r in list(rp.items()) + list(rn.items()):
            P.reg[(c, x)] = r


def compila(fnx, k=None, L=14, Rn=256, v2=True, **kw):
    """FNX-IR -> (doc, prog, info) come `compila_fpga.prepara` + `compila.compila`; con v2 il documento è ISA v2."""
    if v2:
        CAL._registri = lambda P, W: alloca_v2(P, W, Rn, True)
    else:
        CAL._registri = ORIGINALE
    fnx, images = fnx.take_images()
    try:
        W = compila_fpga.prepara(fnx, split=True)
        doc, prog, info = COMPILA.compila(W, k=k, L=L, **kw)
    finally:
        CAL._registri = ORIGINALE
    if v2:
        doc = dict(doc, isa=2, Rn=Rn)
    doc = dict(doc, memorie=compila_fpga.split_memories.join(doc['memorie'], compila_fpga.split_memories.big(fnx)))
    doc = compila_fpga.program_images.attach(doc, images, [])
    compila_fpga.program_images.check(doc, fnx, images, {})
    return doc, prog, info
