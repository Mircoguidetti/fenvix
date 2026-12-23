"""Mette in CARTELLA/fpga<p>.pkl una divisione fra i core vera al posto del segnaposto di prepara_corta.py, e sceglie il seme:
per ogni FPGA quello col calcolo più corto senza scambio. Le divisioni sono CARTELLA/s<seme>-<p>.pkl, fatte da ridividi.py.

Uso: python3 metti_div.py CARTELLA SEME [SEME ...]     → scrive CARTELLA/meglio-<p>.pkl e stampa il calcolo di ogni seme
"""
import multiprocessing
import os
import pickle
import shutil
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'quota-scambio'))


def una(p):
    import rete
    nome = os.path.join(CARTELLA, f'fpga{p}.pkl')
    with open(nome, 'rb') as f:
        d = pickle.load(f)
    if not hasattr(d['div'], 'core'):
        with open(os.path.join(CARTELLA, f's{SEMI[0]}-{p}.pkl'), 'rb') as f:
            d['div'] = pickle.load(f)
        with open(nome + '.nuovo', 'wb') as f:
            pickle.dump(d, f)
        os.replace(nome + '.nuovo', nome)
    r = []
    f = rete.Fpga(CARTELLA, p)
    for s in SEMI:
        with open(os.path.join(CARTELLA, f's{s}-{p}.pkl'), 'rb') as h:
            f.rifai(pickle.load(h))
        g = f.grafo()
        r.append(int((g.calendario() + g.dura).max()))
    m = SEMI[r.index(min(r))]
    shutil.copyfile(os.path.join(CARTELLA, f's{m}-{p}.pkl'), os.path.join(CARTELLA, f'meglio-{p}.pkl'))
    return r, m


if __name__ == '__main__':
    CARTELLA, SEMI = sys.argv[1], sys.argv[2:]
    with multiprocessing.get_context('fork').Pool(3, maxtasksperchild=1) as pool:
        r = pool.map(una, range(8), chunksize=1)
    for i, s in enumerate(SEMI):
        print(f'seme {s}: calcolo per FPGA {[q[0][i] for q in r]}, al più {max(q[0][i] for q in r)}')
    print(f'meglio: semi {[q[1] for q in r]}, calcolo {[min(q[0]) for q in r]}, al più {max(min(q[0]) for q in r)}')
