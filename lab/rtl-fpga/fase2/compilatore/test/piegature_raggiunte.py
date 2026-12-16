"""Conta quante volte le prove raggiungono le piegature senza guasto di `legalizza.py` (LEGALIZZAZIONE.md, L13):
`SHL`/`SRA` di 0 posizioni e `SLICE` da 0 a 16 bit. Atteso 0: nessuna chiamata le raggiunge. `SHR` di 0 è il
confronto (raggiunta, e ha un guasto).

Uso: python3 test/piegature_raggiunte.py   (dalla cartella compilatore/). Esce con 1 se una delle tre è raggiunta.
"""
import collections
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, '..'))
import legalizza as L  # noqa: E402
import test_legalizza as T  # noqa: E402

conta = collections.Counter()


def spia(nome):
    orig = getattr(L.Legalizza, nome)

    def f(self, a, k):
        if k == 0:
            conta[nome + ' di 0'] += 1
        return orig(self, a, k)
    setattr(L.Legalizza, nome, f)


for n in ('SHL', 'SHR', 'SRA'):
    spia(n)
_slice = L.Legalizza.SLICE


def slice_spia(self, a, lo, w):
    if lo == 0 and w == 16:
        conta['SLICE intera'] += 1
    return _slice(self, a, lo, w)


L.Legalizza.SLICE = slice_spia
T.LEG = L
for nome, prova in vars(T).items():
    if nome.startswith('prova_'):
        prova()
mai = ['SHL di 0', 'SRA di 0', 'SLICE intera']
print('piegature_raggiunte:', {n: conta[n] for n in mai + ['SHR di 0']})
sys.exit(1 if any(conta[n] for n in mai) else 0)
