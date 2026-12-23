"""Stato morto (PIANO §3.1): toglie dal FNX-IR registri e memorie che non arrivano a un'uscita, nemmeno passando per altro stato.

togli(f, osserva=()) -> (f2, nomi tolti). `osserva`: nomi di registri o memorie da tenere come se fossero uscite (debug): restano loro e
quello che li calcola. f non cambia. È la funzione di `../lr10-fnxir/togli_morti.py`, che è un programma: `prove.py` confronta le due uscite.
Se il chip ha dello stato ma nessuna uscita (né osservato) dipende da uno stato, si ferma: togliere tutto non è una compilazione.
"""
import copy

import percorsi  # noqa: F401
import fnx


class ErroreMorti(Exception):
    pass


def togli(f, osserva=()):
    di_nome = {d['nome']: i for d_ in (f.regs, f.mems) for i, d in d_.items()}
    sconosciuti = [n for n in osserva if n not in di_nome]
    if sconosciuti:
        raise ErroreMorti(f'da osservare ma non nel chip: {sconosciuti[:5]}')
    vivi, pila = set(), [v for _n, v in f.uscite] + [di_nome[n] for n in osserva]
    while pila:
        x = pila.pop()
        if x in vivi:
            continue
        vivi.add(x)
        if x in f.nodi:
            pila += f.nodi[x][2]                         # per memr anche la memoria (primo argomento)
        elif x in f.regs:
            pila.append(f.regs[x]['next'])
        elif x in f.mems:
            for s in f.mems[x]['scritture']:
                pila += s
    stati = list(f.regs) + list(f.mems)
    if stati and not any(i in vivi for i in stati):
        raise ErroreMorti('nessuna uscita del chip dipende da un registro o da una memoria: senza stato morto non resta niente. '
                          'Usare --osserva NOME oppure --tieni-stato-morto')
    tolti = [d['nome'] for d_ in (f.regs, f.mems) for i, d in d_.items() if i not in vivi]
    g = copy.copy(f)
    g.nodi = {i: n for i, n in f.nodi.items() if i in vivi}
    g.regs = {i: d for i, d in f.regs.items() if i in vivi}
    g.mems = {i: d for i, d in f.mems.items() if i in vivi}
    return fnx.leggi_testo(g.testo()), tolti             # il lettore controlla che ogni nome usato sia definito
