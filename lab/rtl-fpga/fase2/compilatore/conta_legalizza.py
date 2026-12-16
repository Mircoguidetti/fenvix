"""Conta le istruzioni FNX-W che escono dalla legalizzazione (LEGALIZZAZIONE.md §3, ultimo punto).

Uso: python3 conta_legalizza.py FILE.fnx [FILE.fnx ...]   → una riga per file, più il conteggio per istruzione.
"""
import hashlib
import os
import sys
import time
from collections import Counter

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402
from legalizza import legalizza  # noqa: E402


def main(nomi):
    for nome in nomi:
        testo = open(nome).read()
        f = fnx.leggi_testo(testo)
        t = time.time()
        W = legalizza(f)
        dt = time.time() - t
        c = Counter(d['nome'] for d in W.istr)
        print(f'{os.path.basename(nome)} sha256 {hashlib.sha256(testo.encode()).hexdigest()[:16]}: '
              f'{len(f.nodi)} operazioni FNX-IR -> {len(W.istr)} istruzioni FNX-W '
              f'({len(W.istr) / len(f.nodi):.2f} per operazione), '
              f'{sum(1 for o in W.origine if o is not None)} valori, {dt:.1f} s')
        print('  ' + ', '.join(f'{k} {v}' for k, v in c.most_common()))


if __name__ == '__main__':
    main(sys.argv[1:])
