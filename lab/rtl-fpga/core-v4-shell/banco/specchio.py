"""Programmi per l'anello (PIANO-sintesi-v4.md §3.1).

Il contratto ISA v4 non ha lotti di stato di una FPGA verso sé stessa, quindi l'anello si prova con un programma **a specchio**:
due FPGA con gli stessi core, lo stesso stato e lotti uguali nei due versi. Ognuna riceve, parola per parola, quello che ha
mandato: è quello che fa l'anello con una FPGA sola. Il modello le fa tutte e due, la CL una.

Il programma di partenza è di `core-v4/banco/denso4.py` con F = 1, dove però una cassetta di stato può stare nella FPGA del
padrone e le uscite possono essere tante, così un lotto per l'host ha più righe (due righe del generatore cambiate qui, in una
copia in memoria; il file resta com'è). Poi si raddoppia.
"""
import copy
import os
import sys
import types

QUI = os.path.dirname(os.path.abspath(__file__))
BANCO4 = os.path.join(QUI, '..', '..', 'core-v4', 'banco')
sys.path[:0] = [BANCO4, os.path.join(BANCO4, '..', 'modello')]
import denso4  # noqa: E402

_testo = open(denso4.__file__).read()
for _vero, _mio in (('if g != f and r.random() < .7:', 'if r.random() < .7:'),
                    ('for i in range(max(1, F * NC // 4)):', 'for i in range(USCITE or max(1, F * NC // 4)):')):
    assert _testo.count(_vero) == 1, f'denso4.py è cambiato: «{_vero}» non c\'è più'
    _testo = _testo.replace(_vero, _mio)
_stessa = types.ModuleType('denso4_stessa_fpga')
_stessa.__file__ = denso4.__file__
exec(compile(_testo, denso4.__file__, 'exec'), _stessa.__dict__)

GEMELLO = "'"                                                   # il nome di una cosa nella FPGA 1: quello della 0 con un apice


def raddoppia(doc, istr):
    """dalla FPGA sola (con lotti 0 -> 0) alle due uguali (0 -> 1 e 1 -> 0)."""
    d = copy.deepcopy(doc)
    assert d['F'] == 1 and not any(x['tipo'] == 'fermata' for x in d['lotti'])
    di = lambda p: [1, *p[1:]]
    d['F'] = 2
    d['core'] += [dict(copy.deepcopy(k), fpga=1) for k in doc['core']]
    for n, x in doc['registri'].items():
        d['registri'][n + GEMELLO] = dict(w=x['w'], padrone=[di(p) for p in x['padrone']], copie=[[di(p) for p in c] for c in x['copie']])
    for n, x in doc['uscite'].items():
        d['uscite'][n + GEMELLO] = dict(w=x['w'], parole=[di(p) for p in x['parole']])
    for n, x in doc['memorie'].items():
        d['memorie'][n + GEMELLO] = dict(x, fpga=1)
    d['loadable'] += [n + GEMELLO for n in doc['loadable']]
    for n, x in doc['ingressi'].items():
        d['ingressi'][n + GEMELLO] = dict(x)
    lotti = []
    for x in doc['lotti']:                                      # uno per verso, vicini: i numeri locali vengono uguali
        for f in (0, 1):
            y = copy.deepcopy(x)
            for capo, chi in (('da', f), ('a', 1 - f if x['tipo'] == 'stato' else f)):
                if x[capo] != 'host':
                    y[capo] = chi
            if f:
                for z in y['voci']:
                    for tipo in ('stato', 'ingresso', 'uscita'):
                        if tipo in z:
                            z[tipo] = [z[tipo][0] + GEMELLO, z[tipo][1]]
            lotti.append(y)
    d['lotti'] = lotti
    return d, {**istr, **{(1, c): w for (_f, c), w in istr.items()}}


def a_specchio(seme, uscite=0, **par):
    _stessa.USCITE = uscite
    doc, istr, cont = _stessa.genera(seme, F=1, fermata=False, **par)
    return (*raddoppia(doc, istr), cont)


def con_fermata(seme, **par):
    """una FPGA sola: la fermata va a lei stessa e all'host."""
    return denso4.genera(seme, F=1, fermata=True, **par)
