"""Prove di ricorrenze.py su grafi fatti a mano e casuali. Uso: venv/bin/python -I test_ricorrenze.py"""
import os
import random
import sys
from fractions import Fraction as Fr

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ricorrenze as R  # noqa: E402


def grafo(archi):
    U = np.array([a for a, _b, _w in archi], dtype=np.int64)
    V = np.array([b for _a, b, _w in archi], dtype=np.int64)
    W = np.array([w for _a, _b, w in archi], dtype=np.int64)
    return U, V, W


def tre_modi(n, archi):
    U, V, W = grafo(archi)
    pr = R.prepara(R.componenti(n, U, V), U, V)
    k = R.recmii(pr, W)
    lo, hi = R.recmii(pr, W, "binaria")
    ciclo = R.ciclo_che_decide(pr, W, k)
    assert Fr(sum(dict(((a, b), w) for a, b, w in archi)[e] for e in ciclo), len(ciclo)) == k
    tutti = R.tutti_i_cicli(n, {(a, b): w for a, b, w in archi})
    assert k == tutti, (k, tutti)
    assert lo <= k <= hi, (lo, k, hi)
    return k


def prova_mano_1():
    # due registri su due FPGA: d1 = 3, d2 = 5 istruzioni, L = 100 cicli su ogni arco
    d1, d2, L = 3, 5, 100
    k = tre_modi(2, [(0, 1, d1 * R.LAT + L), (1, 0, d2 * R.LAT + L)])
    assert k == Fr((d1 + d2) * R.LAT, 2) + L, k


def prova_mano_2():
    # anello di un arco pesante (200) più un ciclo lungo più leggero: vince l'anello
    k = tre_modi(4, [(0, 0, 200), (0, 1, 50), (1, 2, 50), (2, 3, 50), (3, 0, 50)])
    assert k == 200, k
    # e al contrario: il ciclo lungo con media 120 batte l'anello da 100
    k = tre_modi(4, [(0, 0, 100), (0, 1, 120), (1, 2, 120), (2, 3, 120), (3, 0, 120)])
    assert k == 120, k


def prova_mano_3():
    # nessun ciclo: nessuna componente
    U, V, _W = grafo([(0, 1, 5), (1, 2, 5)])
    assert R.componenti(3, U, V) == []


def prova_casuali(quante=200, seme=1):
    rnd = random.Random(seme)
    for _ in range(quante):
        n = rnd.randint(1, 7)
        archi = {}
        for _e in range(rnd.randint(1, 14)):
            a, b = rnd.randrange(n), rnd.randrange(n)
            archi[(a, b)] = rnd.randint(1, 1000)
        lista = [(a, b, w) for (a, b), w in archi.items()]
        U, V, W = grafo(lista)
        if not R.componenti(n, U, V):
            assert R.tutti_i_cicli(n, archi) is None
            continue
        tre_modi(n, lista)
    return quante


def prova_guasto():
    # se la prova dei tre modi non controllasse niente, un Karp sbagliato passerebbe: qui lo rompiamo di proposito
    vero = R.karp
    R.karp = lambda n, u, v, w: vero(n, u, v, w) + 1
    try:
        tre_modi(2, [(0, 1, 10), (1, 0, 20)])
    except (AssertionError, SystemExit):
        return
    finally:
        R.karp = vero
    raise AssertionError("guasto non preso")


def prova_guasto_bf():
    # Bellman-Ford rotto (dice sempre "nessun ciclo positivo"): la ricerca binaria deve fermarsi
    vero = R.ciclo_positivo
    R.ciclo_positivo = lambda n, u, v, w, P: False
    try:
        tre_modi(2, [(0, 1, 10), (1, 0, 20)])
    except (AssertionError, SystemExit):
        return
    finally:
        R.ciclo_positivo = vero
    raise AssertionError("guasto di Bellman-Ford non preso")


def prova_ciclo_che_decide():
    # il ciclo pesante 1 -> 2 -> 1 (media 300) deve uscire, non l'anello su 0 (100) né il ciclo 0 -> 1 -> 0 (60)
    U, V, W = grafo([(0, 0, 100), (0, 1, 20), (1, 0, 100), (1, 2, 300), (2, 1, 300)])
    pr = R.prepara(R.componenti(3, U, V), U, V)
    k = R.recmii(pr, W)
    assert k == 300, k
    ciclo = R.ciclo_che_decide(pr, W, k)
    assert sorted(ciclo) == [(1, 2), (2, 1)], ciclo
    # due componenti di taglia diversa, quasi pari (controesempio del revisore, giro 2): anello 3 e ciclo di media 10/3
    U, V, W = grafo([(0, 0, 3), (1, 2, 3), (2, 3, 3), (3, 1, 4)])
    for comp in (R.componenti(4, U, V), list(reversed(R.componenti(4, U, V)))):
        pr = R.prepara(comp, U, V)
        k = R.recmii(pr, W)
        assert k == Fr(10, 3), k
        assert sorted(R.ciclo_che_decide(pr, W, k)) == [(1, 2), (2, 3), (3, 1)]


if __name__ == "__main__":
    prova_mano_1()
    prova_mano_2()
    prova_mano_3()
    n = prova_casuali()
    prova_guasto()
    prova_guasto_bf()
    prova_ciclo_che_decide()
    print(f"ok: 3 grafi a mano, {n} grafi casuali (Karp = binaria = enumerazione = ciclo che decide), "
          f"guasti di Karp e di Bellman-Ford presi, ciclo che decide giusto")
