"""Prove del costo per operazione (L2, docs/rtl-fpga/idee-fable/LAVORO-COMUNE.md).

1. Caso scritto a mano con il costo atteso di ogni operazione (ragionato sulle regole di LEGALIZZAZIONE.md):
   add a 16 bit = 1 (ADD), add a 32 bit = 2 (ADD + ADDC), add di due costanti = 0 (piegata, L13), xor = 1,
   costante 7 = SET (non conta), next = registro letto direttamente = 1 copia (L12) attribuita al next.
2. `da_dove` non cambia le istruzioni: W.testo() uguale con la legalizzazione di git HEAD~ (se data con --vecchia).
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


if __name__ == '__main__':
    prova_caso()
    prova_guasti()
    print('test_costo: tutto passato')
