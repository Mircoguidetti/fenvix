"""Prove del costo per operazione (L2, docs/rtl-fpga/idee-fable/LAVORO-COMUNE.md).

1. Caso scritto a mano con il costo atteso di ogni operazione (ragionato sulle regole di LEGALIZZAZIONE.md):
   add a 16 bit = 1 (ADD), add a 32 bit = 2 (ADD + ADDC), add di due costanti = 0 (piegata, L13), xor = 1,
   costante 7 = SET (non conta), next = registro letto direttamente = 1 copia (L12) attribuita al next.
2. Guasti: origine inesistente e liste non allineate danno ErroreCosto.
3. Uscita e scrittura di memoria: istruzioni attribuite a ('uscita', nome) e ('memw', mem).
Che `da_dove` non cambi le istruzioni lo prova idee-fable/uguale_legalizza.py.
Uso: python3 test/test_costo.py   (dalla cartella compilatore/).
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
sys.path.insert(0, os.path.join(QUI, '..', '..', '..', 'fase1', 'fnxir'))
import costo  # noqa: E402
import fnx  # noqa: E402
import legalizza  # noqa: E402


def caso():
    f = fnx.Fnx()
    f.nome, f.clock = 'p', 'clk'
    a, b = f.ingresso('a', 16), f.ingresso('b', 32)
    r, r2, r3 = f.registro('r', 16, 0), f.registro('r2', 32, 0), f.registro('r3', 16, 0)
    x = f.op('add', 16, [a, r])
    y = f.op('add', 32, [b, r2])
    k1, k2 = f.op('const', 16, [], [3]), f.op('const', 16, [], [4])
    z = f.op('add', 16, [k1, k2])
    w = f.op('xor', 16, [x, z])
    f.prossimo(r, w)
    f.prossimo(r2, y)
    f.prossimo(r3, r)
    f.uscita('o', x)
    return f, {'op': {x: 1, y: 2, w: 1}, 'next': {r3: 1}}


def prova_caso():
    f, atteso = caso()
    c = costo.costi(f)
    assert c['op'] == atteso['op'], c['op']
    assert c['next'] == atteso['next'], c['next']
    assert c['memw'] == {} and c['uscita'] == {}, c
    assert c['set'] == 1 and c['totale'] == 5 and c['istruzioni'] == 6, c
    print('caso a mano: costi come attesi', c['op'], c['next'])


def prova_guasti():
    f, _ = caso()
    W = legalizza.legalizza(f)
    W.da_dove[0] = ('op', 999)
    try:
        costo.costi(f, W)
    except costo.ErroreCosto as e:
        print('guasto preso:', e)
    else:
        raise AssertionError('origine inesistente non presa')
    W = legalizza.legalizza(f)
    W.da_dove.pop()
    try:
        costo.costi(f, W)
    except costo.ErroreCosto as e:
        print('guasto preso:', e)
    else:
        raise AssertionError('liste non allineate non prese')


def prova_uscita_memw_cse():
    """uscita che legge un registro = 1 copia (L12) all'uscita; scrittura di memoria = 1 LST alla memoria;
    due add uguali: la seconda è riusata dal CSE e non costa niente."""
    f = fnx.Fnx()
    f.nome, f.clock = 'q', 'clk'
    en, ind, d, e = f.ingresso('en', 1), f.ingresso('ind', 2), f.ingresso('d', 16), f.ingresso('e', 16)
    r, r2 = f.registro('r', 16, 0), f.registro('r2', 16, 0)
    m = f.memoria('m', 16, 4, 'm')
    x1, x2 = f.op('add', 16, [d, e]), f.op('add', 16, [d, e])
    f.prossimo(r, x1)
    f.prossimo(r2, f.op('xor', 16, [x1, x2]))
    f.scrivi(m, en, ind, d)
    f.uscita('o', r)
    c = costo.costi(f)
    assert c['uscita'] == {'o': 1} and c['memw'] == {m: 1}, c
    assert c['op'].get(x1) == 1 and x2 not in c['op'], c['op']
    print('uscita, memw, CSE: costi come attesi', c['op'], c['uscita'], c['memw'])


if __name__ == '__main__':
    prova_caso()
    prova_guasti()
    prova_uscita_memw_cse()
    print('test_costo: tutto passato')
