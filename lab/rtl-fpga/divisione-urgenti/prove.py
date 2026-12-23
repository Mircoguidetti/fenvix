"""Prove degli strumenti (un paio di minuti). Uso: python3 prove.py CARTELLA_LAVORO     (python3 con PYTHONPATH sul venv; la cartella è quella di tutto.sh)
1. sposta.cpp: su grafi piccoli a caso il costo tenuto mossa per mossa è uguale a quello rifatto da capo in Python, e la divisione non peggiora mai.
2. La divisione nuova: ogni pozzo in una FPGA sola, i contatori di uno stesso registro insieme, i vertici interi; un vertice spezzato apposta viene rifiutato.
3. Il lavoro urgente per FPGA sui programmi compilati, contato in un secondo modo (all'indietro dagli XSEND con un'altra visita), uguale a ridividi.urgenti.
4. Il circuito è lo stesso: registri e memorie degli 8 programmi nuovi sono quelle degli 8 programmi di oggi.
"""
import collections
import ctypes
import os
import pickle
import random
import subprocess
import sys

import numpy as np

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [QUI, os.path.join(QUI, '..', 'quota-scambio')]
import ridividi as R  # noqa: E402
from dividi_urgenti import Grafo  # noqa: E402
from sposta_urgenti import csr  # noqa: E402

D = sys.argv[1]


def prova1():
    lib = f'/tmp/prove_sposta{os.getpid()}.so'
    subprocess.run(['g++', '-O2', '-shared', '-fPIC', '-o', lib, os.path.join(QUI, 'sposta.cpp')], check=True)
    dll, P, C = ctypes.CDLL(lib), lambda v: v.ctypes.data_as(ctypes.c_void_p), ctypes.c_double
    os.remove(lib)
    for prova in range(30):
        r = random.Random(prova)
        nv, no = r.randint(12, 40), r.randint(50, 300)
        nr = nv + r.randint(0, 20)
        padrone = np.array([*range(nv), *(r.randrange(nv) for _ in range(nr - nv))], np.int32)
        cr = [sorted(r.sample(range(no), r.randint(1, 25))) for _ in range(nr)]
        regs = [[i for i in range(nr) if padrone[i] == v] for v in range(nv)]
        coni = [sorted({x for i in regs[v] for x in cr[i]}) for v in range(nv)]
        letti = [sorted(r.sample(range(nr), r.randint(0, 6))) for _ in range(nv)]
        par, peso = np.array([r.choice([1, 16, 64]) for _ in range(nr)], np.int32), np.array([r.randint(0, 300) for _ in range(no)], np.int32)
        gruppi = [sorted(r.sample(range(nv), 4)) for _ in range(5)]
        b = np.array([r.randrange(8) for _ in range(nv)], np.int32)
        K, T, Cp, limite = 4., 20., 3., 40.

        def costo(b):
            c = 0
            for p in range(8):
                ops, urg = set(), set()
                for v in range(nv):
                    if b[v] == p:
                        ops |= set(coni[v])
                for i in range(nr):
                    fuori = {b[v] for v in range(nv) if i in letti[v] and v != padrone[i]} - {b[padrone[i]]}
                    if b[padrone[i]] == p and fuori:
                        urg |= set(cr[i])
                        c += Cp * len(fuori) * par[i] / 16
                o, u = peso[list(ops)].sum() / 100, peso[list(urg)].sum() / 100
                c += K * T / 4 * (u / T) ** 4 + o + 50 * max(0, o - limite)
            return c
        prima, out = costo(b), np.zeros(2)
        a = [*csr(coni), *csr(regs), *csr(letti), *csr(cr), par, padrone, peso]
        g = csr(gruppi)
        dll.sposta(nv, nr, no, *map(P, a), len(gruppi), *map(P, (*g, b)), C(K), C(T), C(Cp), C(limite), C(30), C(.1), ctypes.c_int64(3000), ctypes.c_uint64(prova), P(out))
        dopo = costo(b)
        assert abs(dopo - out[0]) < 1e-6 * dopo and dopo <= prima + 1e-6, (prova, prima, dopo, out[0])
    print('1. sposta.cpp: 30 grafi a caso, costo uguale a quello rifatto da capo')


def prova2():
    g = Grafo(os.path.join(D, 'grafo.pkl'))
    with open(os.path.join(D, 'rc.pkl'), 'rb') as f:
        d = pickle.load(f)
    b = g.blocco(d['blocco_pozzo'])                         # si ferma se un vertice è spezzato
    assert set(d['blocco_pozzo']) == set(g.pozzi) and set(d['blocco_pozzo'].values()) == set(range(8))
    assert all(len({int(b[v]) for v in s}) == 1 for s in g.insieme)
    quanti = collections.defaultdict(list)
    for k, v in g.pozzi.items():
        quanti[v].append(k)
    k = next(s for s in quanti.values() if len(s) > 1)[0]
    guasta = {**d['blocco_pozzo'], k: (d['blocco_pozzo'][k] + 1) % 8}
    try:
        g.blocco(guasta)
    except AssertionError as e:
        print(f'2. divisione nuova: {len(g.pozzi)} pozzi, {len(g.insieme)} gruppi di contatori interi; guasto apposta rifiutato ({str(e)[:50]}...)')
    else:
        raise SystemExit('un vertice spezzato è passato')


def prova34(k):
    urg = {}
    stato = {}
    for d in (f'oggi-{k}', f'rc-{k}'):
        u, s = [], collections.Counter()
        for p in range(8):
            with open(os.path.join(D, d, f'fpga{p}.pkl'), 'rb') as f:
                q = pickle.load(f)
            W = q['W']
            # secondo modo: le istruzioni in ordine, dall'ultima alla prima; una è urgente se una sua uscita serve a una urgente o a uno XSEND
            serve = {n for v in W.stato.values() for x, n in zip(v['parole'], v['next']) if x in q['esporta']}
            conta = 0
            for i in reversed(W.istr):
                if i.get('rd') in serve and i['nome'] != 'SET':
                    conta += 1
                    serve |= {i[c] for c in R.CAMPI_REG if c in i}
            assert conta == len(R.urgenti(W, q['esporta'])), (d, p, conta, len(R.urgenti(W, q['esporta'])))
            u.append(conta)
            s.update((n['nome'], len(n['parole'])) for n in W.stato.values() if not n['nome'].startswith('anticipa/'))
            s.update(('memoria', getattr(m, 'nome', None) or m['nome']) for m in W.memorie.values())
        urg[d], stato[d] = u, s
    print(f'3. {k}, urgenti per FPGA, due modi uguali: oggi {urg["oggi-" + k]}, nuova {urg["rc-" + k]}')
    assert stato['oggi-' + k] == stato['rc-' + k] and max(stato['rc-' + k].values()) == 1
    print(f'4. {k}, stesso circuito: {len(stato["rc-" + k])} fra registri e memorie, ognuno una volta sola, uguali a oggi (a parte le letture anticipate)')


if __name__ == '__main__':
    prova1()
    prova2()
    for k in ('a0', 'a1', 'a2'):
        prova34(k)
