"""Costo per operazione FNX-IR in istruzioni del motore (lavoro comune L2, docs/rtl-fpga/idee-fable/LAVORO-COMUNE.md).

Costo = istruzioni FNX-W fatte nascere dalla legalizzazione (dopo `togli_inutili`, prima di `bilancia` e `lut`).
Le `SET` non contano (le costanti stanno nei registri dall'inizio, bilancia.py). Un'istruzione riusata dal CSE conta
solo per l'operazione che l'ha fatta nascere. Origini: ('op', fid), ('next', reg), ('uscita', nome), ('memw', mem).
`W.da_dove` è valida solo sull'FNX-W uscito da `legalizza` (bilancia e lut non la tengono aggiornata).

Uso: python3 -I costo.py FILE.fnx [-o FILE.costo.json]
"""
import argparse
import collections
import json
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402
from legalizza import legalizza  # noqa: E402


class ErroreCosto(Exception):
    pass


def costi(f, W=None):
    """-> dict con 'op' {fid: n}, 'next' {reg: n}, 'memw' {mem: n}, 'uscita' {nome: n}, 'totale', 'set'."""
    if W is None:
        W = legalizza(f)
    if len(W.da_dove) != len(W.istr):
        raise ErroreCosto(f'da_dove ({len(W.da_dove)}) e istr ({len(W.istr)}) non allineate')
    c = {k: collections.Counter() for k in ('op', 'next', 'memw', 'uscita')}
    n_set = 0
    uscite = {n for n, _v in f.uscite}
    for d, (tipo, chi) in zip(W.istr, W.da_dove):
        if tipo == 'cost':
            if d['nome'] != 'SET':
                raise ErroreCosto(f'istruzione {d["nome"]} senza origine')
            n_set += 1
            continue
        if d['nome'] == 'SET':
            raise ErroreCosto(f'SET con origine {tipo} {chi}')
        if tipo == 'op' and chi not in f.nodi:
            raise ErroreCosto(f'origine op %{chi} non è un nodo FNX-IR')
        if tipo == 'next' and chi not in f.regs:
            raise ErroreCosto(f'origine next %{chi} non è un registro')
        if tipo == 'memw' and chi not in f.mems:
            raise ErroreCosto(f'origine memw %{chi} non è una memoria')
        if tipo == 'uscita' and chi not in uscite:
            raise ErroreCosto(f'origine uscita {chi} non è un\'uscita')
        if tipo not in c:
            raise ErroreCosto(f'origine sconosciuta {tipo}')
        c[tipo][chi] += 1
    out = {k: dict(v) for k, v in c.items()}
    out['totale'] = sum(sum(v.values()) for v in c.values())
    out['set'] = n_set
    out['istruzioni'] = len(W.istr)
    return out


def main():
    a = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    a.add_argument('fnx')
    a.add_argument('-o')
    x = a.parse_args()
    f = fnx.leggi_testo(open(x.fnx).read())
    c = costi(f)
    dati = {'op': {str(k): v for k, v in c['op'].items()},
            'next': {f.regs[k]['nome']: v for k, v in c['next'].items()},
            'memw': {f.mems[k]['nome']: v for k, v in c['memw'].items()},
            'uscita': c['uscita'], 'totale': c['totale'], 'set': c['set'], 'istruzioni': c['istruzioni']}
    with open(x.o or (os.path.splitext(x.fnx)[0] + '.costo.json'), 'w') as g:
        json.dump(dati, g, indent=0, sort_keys=True)
    print(f'{os.path.basename(x.fnx)}: {len(f.nodi)} operazioni FNX-IR, costo totale {c["totale"]} istruzioni '
          f'(più {c["set"]} SET); op {sum(c["op"].values())}, next {sum(c["next"].values())}, '
          f'memw {sum(c["memw"].values())}, uscite {sum(c["uscita"].values())}')


if __name__ == '__main__':
    main()
