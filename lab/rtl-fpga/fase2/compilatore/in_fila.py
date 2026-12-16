"""Ordinatore in fila, solo per le prove (LEGALIZZAZIONE.md §3, DL3).

Mette tutte le istruzioni FNX-W in un solo core, nell'ordine della lista, con le attese giuste (`NOP` fino a quando
gli argomenti sono visibili, latenza L); un registro si riusa dopo l'ultima lettura
del suo valore; alla fine scrive i `next` dei registri FNX-IR con
una copia (`OR r, x, x`) nel registro fisso dello stato. Rispetta i legami di L14: tutte le `LLD` sono prima delle
`LST` (la legalizzazione le mette alla fine), tutte le letture dello stato sono prima delle scritture dei `next`,
le uscite e lo stato tengono il loro registro fino a fine Vcycle. Il risultato è un programma per `modello_rif.py`.
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'motore'))
import isa as ISA  # noqa: E402

from legalizza import CAMPI_REG  # noqa: E402


class ErroreInFila(Exception):
    pass


def in_fila(W, L=3, tab=None, guasto=None):
    """→ (doc, {(0, 0): [parole di 64 bit]}). `guasto` serve solo a `test_legalizza.py` (prova delle prove)."""
    tab = tab or ISA.leggi_tabella()
    reg, libere, usati = {}, [], [0]

    def nuovo(x):
        if x in reg:
            raise ErroreInFila(f'valore %{x} con due registri')
        if libere:
            reg[x] = libere.pop()
        else:
            reg[x] = usati[0]
            usati[0] += 1
        if reg[x] >= 2048:
            raise ErroreInFila('più di 2.048 registri: il programma di prova è troppo grande')
        return reg[x]
    # un registro si riusa dopo l'ultima lettura del suo valore (in fila: l'ultima lettura è già emessa, e il valore
    # era già visibile, quindi la scrittura nuova non trova effetti in volo); stato, ingressi, uscite e sorgenti dei
    # next tengono il loro registro fino a fine Vcycle (L14)
    fissi = {x for d in W.stato.values() for x in d['parole'] + d['next']}
    fissi |= {x for d in W.ingressi.values() for x in d['parole']}
    fissi |= {x for _n, _w, xs in W.uscite for x in xs}
    ultimo = {}
    for k, d in enumerate(W.istr):
        for c in CAMPI_REG:
            if c in d:
                ultimo[d[c]] = k
    init = []
    for d in W.stato.values():
        for j, x in enumerate(d['parole']):
            r = nuovo(x)
            v = (d['init'] >> (16 * j)) & 0xFFFF
            if v:
                init.append([r, v])
    for d in W.ingressi.values():
        for x in d['parole']:
            nuovo(x)
    base, memorie = {}, {}
    for m, d in W.memorie.items():
        base[m] = sum(W.memorie[k]['P'] * W.memorie[k]['n'] for k in base)
        memorie[d['nome']] = {'fpga': 0, 'core': 0, 'base': base[m], 'parole_per_voce': d['n'],
                              'profondita': d['P'], 'w': d['w']}
    parole_mem = sum(d['P'] * d['n'] for d in W.memorie.values())
    if parole_mem > 32768:
        raise ErroreInFila(f'memorie per {parole_mem} parole, più di 32.768: non stanno in un core solo')
    visibile = {x: 0 for x in reg}
    prog, ciclo = [], 0

    def emetti(nome, campi, args):
        nonlocal ciclo
        pronto = max([visibile[a] for a in args] + [ciclo])
        if pronto > ciclo:
            prog.append(ISA.codifica(tab, 'NOP', n=pronto - ciclo))
            ciclo = pronto
        prog.append(ISA.codifica(tab, nome, **campi))
        ciclo += 1
    scritture = [(d['parole'][j], x) for d in W.stato.values() for j, x in enumerate(d['next'])]
    fatte = set()

    def scrivi_next(solo_pronte):
        for k, (s, x) in enumerate(scritture):
            if k not in fatte and (not solo_pronte or x in visibile):
                fatte.add(k)
                emetti('OR', dict(rd=reg[s], a=reg[x], b=reg[x]), [x])
    if guasto == 'next prima della lettura':      # ogni next appena il valore c'è: chi legge dopo vede il nuovo
        scrivi_next(True)
    for k, d in enumerate(W.istr):
        campi = {c: v for c, v in d.items() if c not in ('nome', 'rd', 'mem', 'i')}
        args = [d[c] for c in CAMPI_REG if c in d]
        for c in CAMPI_REG:
            if c in d:
                campi[c] = reg[d[c]]
        if 'mem' in d:
            campi['base'] = base[d['mem']] + d['i']
        if d['rd'] is not None:
            campi['rd'] = nuovo(d['rd'])
        emetti(d['nome'], campi, args)
        if d['rd'] is not None:
            visibile[d['rd']] = ciclo - 1 + L
        for x in set(args):
            if ultimo[x] == k and x not in fissi:
                libere.append(reg[x])
        if guasto == 'next prima della lettura':
            scrivi_next(True)
    scrivi_next(False)
    vcpl = max(ciclo - 1 + L, 1)
    doc = {'isa': 1, 'F': 1, 'NX': 1, 'NY': 1, 'R': 2048, 'W': max(parole_mem, 1), 'P': 4096, 'L': L,
           'vcpl': vcpl,
           'core': [{'fpga': 0, 'core': 0, 'init': init, 'tabella': [0] * 32}],
           'registri': {d['nome']: {'w': d['w'], 'padrone': [[0, 0, reg[x]] for x in d['parole']]}
                        for d in W.stato.values()},
           'ingressi': {d['nome']: {'w': d['w'], 'parole': [[[0, 0, reg[x]]] for x in d['parole']]}
                        for d in W.ingressi.values()},
           'uscite': {n: {'w': w, 'parole': [[0, 0, reg[x]] for x in xs]} for n, w, xs in W.uscite},
           'memorie': memorie}
    if len(prog) > 4096:
        raise ErroreInFila(f'{len(prog)} istruzioni, più di 4.096')
    return doc, {(0, 0): prog}
