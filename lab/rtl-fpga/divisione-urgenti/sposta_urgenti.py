"""Piano B (PIANO.md §7): parte da una divisione del chip e sposta gruppi fra le 8 FPGA finché il lavoro urgente della più carica scende.
A differenza di dividi_urgenti.py, a ogni mossa rifà il conto vero di chi manda, quindi non crea lavoro urgente nuovo senza accorgersene.

Uso (python3 di sistema, PYTHONPATH come dividi_urgenti.py): python3 sposta_urgenti.py GRAFO.pkl PESI.pkl PARTENZA.pkl SEME USCITA.pkl
     [--T 33000] [--K 8] [--C 3] [--mosse 1.3e6] [--caldo 60] [--freddo 0.5] [--parti 3] [--limite: di serie il lavoro della FPGA più carica alla partenza]
"""
import argparse
import collections
import ctypes
import os
import pickle
import subprocess
import time

import numpy as np

from dividi_urgenti import Grafo, Uniti, salva

QUI = os.path.dirname(os.path.abspath(__file__))


def csr(liste):
    ind = np.zeros(len(liste) + 1, np.int64)
    ind[1:] = np.cumsum([len(x) for x in liste])
    return ind, np.fromiter((y for x in liste for y in x), np.int32, int(ind[-1]))


def unisci(ind, val, u):
    """righe dei vertici uniti: unione delle righe dei loro vertici."""
    liste = [[] for _ in range(u.n)]
    for v in range(len(ind) - 1):
        liste[u.di[v]].append(val[ind[v]:ind[v + 1]])
    return csr([x[0] if len(x) == 1 else np.unique(np.concatenate(x)) for x in liste])


def blocchi(nomi, padrone):
    """gruppi di vertici con lo stesso prefisso di nome, a ogni profondità (da 2 vertici in su)."""
    g = collections.defaultdict(set)
    for n, v in zip(nomi, padrone.tolist()):
        if not n.startswith('anticipa/'):
            pezzi = n.split('/')
            for k in range(1, len(pezzi)):
                g['/'.join(pezzi[:k])].add(v)
    return sorted({tuple(sorted(s)) for s in g.values() if 2 <= len(s) <= 5000})


def main():
    a = argparse.ArgumentParser()
    for n in ('grafo', 'pesi', 'partenza'):
        a.add_argument(n)
    a.add_argument('seme', type=int)
    a.add_argument('uscita')
    a.add_argument('--parti', type=int, default=1, help='FPGA su cui spargere, prima di cominciare, i gruppi di contatori della più carica')
    for n, v in dict(T=33000, K=8, C=3, mosse=1.3e6, caldo=60, freddo=.5, limite=0).items():
        a.add_argument('--' + n, type=float, default=v)
    x = a.parse_args()
    t0 = time.time()
    g, u = Grafo(x.grafo), None
    with open(x.partenza, 'rb') as f:
        prima = pickle.load(f)
    assert prima['fnx_sha'] == g.fnx_sha
    with open(x.pesi, 'rb') as f:
        peso = pickle.load(f)
    peso100 = np.rint(100 * peso).astype(np.int32)
    u = Uniti(g)
    b = g.blocco(prima['blocco_pozzo'])
    bu = np.zeros(u.n, np.int32)
    bu[u.di] = b
    assert (bu[u.di] == b).all(), 'la partenza divide i contatori di uno stesso registro nuovo'
    conti = [g.conto(b, peso)]
    limite = x.limite or max(conti[0]['ops'])
    if x.parti > 1:                                          # una mossa alla volta non ci arriva: il primo gruppo copia la parte comune dei contatori
        urg = conti[0]['urgenti']
        p = urg.index(max(urg))
        gruppi = [v for v in g.insieme if b[v[0]] == p]
        verso = [p] + sorted((q for q in range(8) if q != p), key=lambda q: urg[q])[:x.parti - 1]
        for i, v in enumerate(gruppi):
            bu[u.di[v[0]]] = verso[i * x.parti // len(gruppi)]
        print(f'{len(gruppi)} gruppi di contatori dalla FPGA {p} alle FPGA {verso}', flush=True)
        conti.append(g.conto(bu[u.di], peso))
    lib = os.path.join(os.environ.get('URGENTI_LIB', '/tmp'), 'sposta_urgenti.so')
    if not os.path.exists(lib) or os.path.getmtime(lib) < os.path.getmtime(os.path.join(QUI, 'sposta.cpp')):
        subprocess.run(['g++', '-O2', '-march=native', '-shared', '-fPIC', '-o', lib + str(os.getpid()), os.path.join(QUI, 'sposta.cpp')], check=True)
        os.replace(lib + str(os.getpid()), lib)
    padrone = u.di[g.padrone].astype(np.int32)
    coni, letti = unisci(*g.coni, u), unisci(*g.letti, u)
    regs = csr([l for l in _per_padrone(padrone, u.n)])
    cr = csr([sorted(g.cono([r])) for r in range(len(g.nomi))])
    grp = csr(blocchi(g.nomi, padrone))
    contatori = np.array([n.rsplit('/', 1)[-1].startswith('count') and 'tl2axi4' in n for n in g.nomi])
    parole16 = np.where(contatori, 1, 16 * g.parole).astype(np.int32)
    print(f'pronto: {u.n} vertici, {len(cr[1])} operazioni nei coni dei registri, {len(grp[0]) - 1} blocchi, {contatori.sum()} contatori, {time.time() - t0:.0f} s', flush=True)
    dll = ctypes.CDLL(lib)
    P = lambda v: v.ctypes.data_as(ctypes.c_void_p)
    D = ctypes.c_double
    out = np.zeros(2)
    dll.sposta(u.n, len(g.nomi), len(g.args), *map(P, (*coni, *regs, *letti, *cr, parole16, padrone, peso100)), len(grp[0]) - 1, *map(P, (*grp, bu)),
               D(x.K), D(x.T), D(x.C), D(limite), D(x.caldo), D(x.freddo), ctypes.c_int64(int(x.mosse)), ctypes.c_uint64(x.seme), P(out))
    conti.append(g.conto(bu[u.di], peso))
    for nome, c in zip(('partenza', 'contatori sparsi', 'dopo') if x.parti > 1 else ('partenza', 'dopo'), conti):
        print(f'{nome}: km1 {c["km1"]:.0f}, istruzioni urgenti {c["urgenti"]}, istruzioni {c["ops"]} = {sum(c["ops"])}, parole {sum(c["a"])}, in arrivo {c["a"]}, in uscita {c["da"]}', flush=True)
    print(f'parametri {vars(x)}, limite {limite}')
    salva(g, bu[u.di], {**conti[-1], 'parametri': vars(x)}, x.uscita)
    print(f'costo {out[0]:.0f}, mosse accettate {out[1]:.0f}, vertici spostati {(bu[u.di] != b).sum()}, {time.time() - t0:.0f} s', flush=True)


def _per_padrone(padrone, n):
    r = [[] for _ in range(n)]
    for i, v in enumerate(padrone.tolist()):
        r[v].append(i)
    return r


if __name__ == '__main__':
    main()
