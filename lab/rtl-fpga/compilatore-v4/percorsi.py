"""Dove stanno i pezzi che il compilatore v4 usa da fuori (nessuno di questi file cambia).

Il modello e la tabella dell'ISA sono quelli della fase 3 (ISA v2): `isa` e `modello_rif` si importano per primi, perché anche la fase 2
ha due moduli con lo stesso nome (ISA v1).
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.abspath(os.path.join(QUI, '..'))
MODELLO = os.path.join(LAB, 'fase3', 'modello')
if QUI in sys.path:
    sys.path.remove(QUI)
sys.path[:0] = [MODELLO]
import isa  # noqa: E402, F401
import modello_rif  # noqa: E402, F401

sys.path[:0] = [QUI] + [os.path.join(LAB, *x) for x in (
    ('fase2', 'compilatore'), ('fase1', 'fnxir'), ('quota-scambio',), ('o8-memorie',), ('fase1', 'banco'))]
for _m in (isa, modello_rif):
    if not os.path.abspath(_m.__file__).startswith(MODELLO):
        raise ImportError(f'{_m.__name__} viene da {_m.__file__}, non dalla fase 3: percorsi.py va importato per primo')
