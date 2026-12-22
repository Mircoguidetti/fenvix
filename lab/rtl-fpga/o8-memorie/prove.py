"""Prove di `o8.py`, senza chip grandi. Uso: venv-o8/python -I prove.py

1. La ricerca dei posti veloce fa le stesse scelte di `dividi._posti`; con il vincolo ogni pezzo con memoria sta in un
   posto con memoria e nessuno scambio permesso abbassa il costo (costo rifatto da zero).
2. `assegna`: memorie solo negli M pezzi con memoria, entro 32.768 parole, gli altri vertici fermi; anche con 4 memorie
   da 32.768 parole nello stesso pezzo; se non ci stanno, errore.
3. Guasti messi apposta (4): ognuno deve essere preso dagli stessi controlli.
"""
import collections
import os
import random
import sys
import types

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import o8  # noqa: E402
import dividi as D  # noqa: E402  (il percorso lo mette o8)


def toro(k):
    NX = next(n for n in range(1, 99) if n * n >= k)
    return NX, (k + NX - 1) // NX


def costo(traffico, pos, NX, NY):
    return sum(n * D.salti(pos[a], pos[b], NX, NY) for (a, b), n in traffico.items())


def controlla_posti(t, k, NX, NY, con, fissi, pos):
    assert len(set(pos)) == k and max(pos) < NX * NY, 'posti ripetuti o fuori'
    assert {pos[p] for p in con} <= set(fissi), 'pezzo con memoria in un core senza memoria'
    c0 = costo(t, pos, NX, NY)
    for i in range(k):
        for j in range(i):
            p = list(pos)
            p[i], p[j] = p[j], p[i]
            if {p[x] for x in con} <= set(fissi):
                assert costo(t, p, NX, NY) >= c0, 'uno scambio abbassa il costo'


def prova_posti(casi=60):
    r = random.Random(7)
    for _ in range(casi):
        k = r.randint(9, 30)                     # sopra 8 core `_posti` usa la ricerca locale
        NX, NY = toro(k)
        t = collections.Counter()
        for _ in range(r.randint(k, 6 * k)):
            a, b = r.sample(range(k), 2)
            t[(a, b)] += r.randint(1, 40)
        assert o8.posti(t, k, NX, NY) == D._posti(t, k, NX, NY, 'migliore'), 'posti diversi da dividi._posti'
        for N in (2, 4, 8):
            fissi = o8.posti_memoria(k, NX, NY, N)
            con = set(r.sample(range(k), k // N))
            controlla_posti(t, k, NX, NY, con, fissi, o8.posti(t, k, NX, NY, con, fissi))
    for k in (80, 96, 120, 126, 144, 151, 256, 384, 404):
        for N in (2, 4, 8):
            f = o8.posti_memoria(k, *toro(k), N)
            assert len(set(f)) == k // N and max(f) < k + toro(k)[0]
    return casi


def controlla_assegna(gruppi, k, M, prima, pezzo, con):
    assert len(con) == M, 'pezzi con memoria diversi da M'
    parole = collections.Counter()
    for v, (p, _w) in gruppi.items():
        assert pezzo[v] in con, 'memoria in un pezzo senza memoria'
        parole[pezzo[v]] += p
    assert max(parole.values(), default=0) <= 32768, 'più di 32.768 parole'
    assert all(a == b for v, (a, b) in enumerate(zip(prima, pezzo)) if v not in gruppi), 'mosso un vertice senza memoria'


def caso(r, grandi=0):
    k, n = r.randint(8, 24), r.randint(200, 500)
    pezzo = [r.randrange(k) for _ in range(n)]
    g = types.SimpleNamespace(pesi=[r.randint(1, 6) for _ in range(n)],
                              archi=[(0, p, p[0]) for p in (sorted(r.sample(range(n), r.randint(2, 5)))
                                                            for _ in range(2 * n))])
    gruppi = {}
    for i, v in enumerate(r.sample(range(n), r.randint(5, 40))):
        if i < grandi:
            pezzo[v] = 0                         # tutte nello stesso pezzo
        gruppi[v] = (32768 if i < grandi else r.choice((4, 64, 160, 2048)), g.pesi[v])
    return gruppi, g, pezzo, k


def prova_assegna(casi=200):
    r = random.Random(11)
    for i in range(casi):
        gruppi, g, pezzo, k = caso(r, grandi=4 if i % 2 else 0)
        for M in (8, max(8, k // 2)):          # 4 grandi e al più 36 piccole: 8 core bastano sempre
            nuovo, con = o8.assegna(gruppi, g, pezzo, k, M)
            controlla_assegna(gruppi, k, M, pezzo, nuovo, con)
    gruppi, g, pezzo, k = caso(r, grandi=4)
    try:
        o8.assegna(gruppi, g, pezzo, k, 3)       # 4 memorie da 2 URAM in 3 core: non può stare
    except D.ErroreDividi:
        return casi
    raise AssertionError('4 memorie da 32.768 parole in 3 core senza errore')


def guasti():
    """Ogni guasto deve far fallire una delle due prove."""
    veri = o8.W_MEM, o8.assegna, o8.posti, o8.posti_memoria

    def ferma(*a):                               # le memorie restano dov'erano
        return a[2], set(range(a[4]))

    def senza_vincolo(t, k, NX, NY, con=None, fissi=None):
        return veri[2](t, k, NX, NY)

    def costo_a_caso(t, k, NX, NY, con=None, fissi=None):
        return veri[2](collections.Counter(), k, NX, NY, con, fissi)
    presi = []
    for nome, attr, falso in (('tetto delle parole raddoppiato', 'W_MEM', 65536), ('memorie ferme', 'assegna', ferma),
                              ('posti senza vincolo', 'posti', senza_vincolo),
                              ('posti senza traffico', 'posti', costo_a_caso)):
        setattr(o8, attr, falso)
        try:
            prova_assegna(60)
            prova_posti(10)
        except AssertionError as e:
            presi.append(f'{nome} ({e})')
        finally:
            o8.W_MEM, o8.assegna, o8.posti, o8.posti_memoria = veri
    assert len(presi) == 4, presi
    return presi


if __name__ == '__main__':
    print(f'posti: {prova_posti()} casi uguali a dividi._posti e {3 * 60} con il vincolo, tutti minimi locali')
    print(f'assegna: {prova_assegna()} casi giusti')
    for g in guasti():
        print('guasto preso:', g)
