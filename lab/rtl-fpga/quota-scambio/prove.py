"""Prove di lista.cpp, scambio.py e verifica.py. Uso: python3 prove.py CARTELLA [FPGA]   (circa un minuto)
1. con nessuno scambio lista.cpp dà gli stessi tempi di `calendario._calendario`, nodo per nodo, su una FPGA vera di Rocket;
2. `periodo_fasi` contro la media massima sui giri di FPGA, contati uno per uno, su matrici a caso;
3. guasti messi apposta in un calendario vero: `verifica` e `verifica_lotti` li devono prendere tutti;
4. `raggruppa` (parole in lotti) contro tutte le scelte possibili, `limite.py` contro tutti i giri di parole, su casi piccoli;
5. il periodo con tutte le FPGA che partono insieme e il lotto delle parole non lette, contro un conto a mano.
"""
import itertools
import random
import sys
import types

import numpy as np

import rete
import scambio
from limite import Parole
from rete import COPIA, GIRA, INVIO, L, OP, SCRIVI, XINVIO, XRCV
from verifica import troppo, verifica, verifica_lotti


def uguale(f):
    g = f.grafo()
    t = g.calendario()
    rete.CAL._calendario(f.P, f.NX, f.NY, L)
    suoi = np.array([z.t for z in f.P.nodi])
    assert (t == suoi).all(), f'{(t != suoi).sum()} nodi con un ciclo diverso'
    assert int((t + g.dura).max()) == f.P.vcpl == f.vcpl
    print(f'1. FPGA {f.p}: {g.n} nodi, stessi cicli del compilatore, VCPL {f.vcpl}')


def fasi(n=300):
    r = random.Random(1)
    scambio.F, vecchia = 5, scambio.F
    for _ in range(n):
        w = np.full((5, 5), scambio.MENO, np.int64)
        for o in range(5):
            for g in range(5):
                if o != g and r.random() < .8:
                    w[o, g] = r.randrange(-500, 3000)
        meglio = 100
        for k in range(2, 6):
            for giro in itertools.permutations(range(5), k):
                somma = sum(int(w[giro[i], giro[(i + 1) % k]]) for i in range(k))
                meglio = max(meglio, -(-somma // k))
        P, d = scambio.periodo_fasi(w, 100)
        assert P == meglio, (P, meglio)
        assert all(w[o, g] <= P + d[g] - d[o] for o in range(5) for g in range(5))
    scambio.F = vecchia
    print(f'2. periodo con le fasi: {n} matrici a caso, uguale alla media massima sui giri')


def guasti(f):
    g = f.grafo(scambio.entrate(f, 'uno', 2600))
    a = 40
    coda, testa = g.dura.copy(), np.zeros(g.n, np.int32)
    coda[g.xs], testa[g.xr] = L + 2666, a
    t = g.calendario(testa, coda)
    P = int((t + g.dura).max())
    scad = {f.arrivi[x]: a for x in f.lettori}
    err, conti = verifica(g, t, P, scad)
    assert not err, err
    r, presi, fatti = random.Random(2), 0, 0
    succ = {}
    for i, (x, y, w) in enumerate(zip(g.da.tolist(), g.succ.tolist(), g.peso.tolist())):
        succ.setdefault(x, []).append((y, w))
    per_tipo = {q: [n for n in range(g.n) if g.tipo[n] == q] for q in range(7)}
    casi = []
    for q in (OP, INVIO, SCRIVI, COPIA, XINVIO, XRCV, GIRA):
        for n in r.sample(per_tipo[q], min(3, len(per_tipo[q]))):
            casi.append((f'{rete.TIPI[q]} nello stesso ciclo di un altro', n, None))
        for n in r.sample([n for n in per_tipo[q] if n in succ], 3) if any(n in succ for n in per_tipo[q][:2000]) else ():
            y, w = min(succ[n], key=lambda s: t[s[0]] - s[1])
            casi.append((f'{rete.TIPI[q]} un ciclo troppo tardi per chi lo legge', n, int(t[y]) - w + 1))
    casi += [('XRCV prima della scadenza', per_tipo[XRCV][0], a - 1), ('dopo la fine', per_tipo[XINVIO][0], P - L + 1)]
    for nome, n, q in casi:
        t2 = t.copy()
        if q is None:
            q = next(int(t[m]) for m in np.flatnonzero(g.core == g.core[n]) if m != n)
        if q == t[n]:
            continue
        t2[n] = q
        fatti += 1
        if verifica(g, t2, P, scad)[0]:
            presi += 1
        else:
            print('   NON PRESO:', nome, n, int(t[n]), '->', q)
    # lotti: due FPGA finte che si scambiano i nodi veri di questa
    print(f'3. calendario vero con scambio: 0 errori, {conti}; guasti presi {presi} su {fatti}')
    assert presi == fatti
    fa = lambda p, manda, legge: types.SimpleNamespace(
        n=2, tipo=np.array([XINVIO, XRCV]), val=np.array([0, 7]), xs=np.array([0]), casella=np.array([manda]),
        f=types.SimpleNamespace(p=p, lettori={7}, arrivi={7: legge}))
    due = [fa(0, 3, (1, 4)), fa(1, 4, (0, 3))]
    base = [np.array([100, 50]), np.array([200, 30])]           # da 0 a 1: 100 + 14 + X <= P + 30; da 1 a 0: 200 + 14 + X <= P + 50
    for X, P2, fase, giusto in ((100, 264, (0, 0), True), (100, 263, (0, 0), False), (100, 224, (40, 0), True), (100, 223, (40, 0), False),
                                (101, 264, (0, 0), False)):
        e, _l = verifica_lotti(due, base, P2, X, fase)
        assert (not e) == giusto, (X, P2, fase, e)
    assert verifica_lotti(due, [np.array([100, 50]), np.array([260, 30])], 264, 100, (0, 0))[0]
    assert set(troppo(dict(pipeline=1793, rete=257, cassetta=257, parole=4097))) == {'pipeline', 'rete', 'cassetta', 'parole'}
    print('   lotti in tempo: 6 casi a mano giusti; tetti del core v4 controllati')


def gruppi(n=300):
    """`raggruppa` contro tutti i modi di tagliare la fila delle parole; il limite contro tutti i giri di parole."""
    r = random.Random(4)
    for _ in range(n):
        N, k = r.randint(1, 8), r.randint(1, 4)
        s, scad = np.array([r.randint(0, 50) for _ in range(N)]), np.array([r.randint(0, 50) for _ in range(N)])
        sc = object.__new__(scambio.Scambio)
        sc.g, sc.lotto = [], {(0, i, 1): i for i in range(N)}
        nuove = sc.raggruppa(dict(s=s), scad, k)
        assert sc.n <= k and sorted(sc.lotto) == [(0, i, 1) for i in range(N)]
        attesa = max(s[i] - nuove[j] for (_o, i, _g), j in sc.lotto.items())
        fila = sorted(range(N), key=lambda i: (s[i], scad[i]))
        meglio = min(max(max(s[i] for i in fila[a:b]) - min(scad[i] for i in fila[a:b]) for a, b in zip((0, *c), (*c, N)))
                     for q in range(min(k, N)) for c in itertools.combinations(range(1, N), q))
        assert attesa == meglio, (s, scad, k, attesa, meglio)
        assert all(nuove[j] == min(scad[i] for (_o, i, _g), q in sc.lotto.items() if q == j) for j in range(sc.n))
    # limite: FPGA finte con 2-3 parole per verso e cammini a caso, contro tutti i giri semplici fra le parole
    for prova in range(60):
        k, X = r.randint(1, 3), r.randint(0, 3000)
        cam = {(p, x, s): r.randint(14, 2000) for p in range(2) for x in range(k) for s in range(k) if r.random() < .7}
        if prova == 0:                                  # il caso del revisore: contato sulle coppie dava 3.680
            k, X, cam = 2, 2666, {(0, 0, 0): 1000, (0, 1, 1): 14, (1, 0, 1): 1000, (1, 1, 0): 14}
        grafi = [rete.Grafo(types.SimpleNamespace(p=p, NX=3, NY=2, arrivi={x: (1 - p, x) for x in range(k)}, xinvii=[(k + s, s) for s in range(k)]),
                            dict(core=list(range(2 * k)), tipo=[XRCV] * k + [XINVIO] * k, dest=[-1] * 2 * k, h=[0] * 2 * k, val=list(range(2 * k))),
                            [(x, k + s, c) for (q, x, s), c in cam.items() if q == p], [(x, x) for x in range(k)]) for p in range(2)]
        nodi, meglio = [(p, x) for p in range(2) for x in range(k)], 100.
        for q in range(2, 2 * k + 1, 2):
            for giro in itertools.permutations(nodi, q):        # (p, x) -> (1 - p, s): da XRCV di x in p a XSEND di s, che è la parola s di 1 - p
                pesi = [cam.get((a[0], a[1], b[1])) if a[0] != b[0] else None for a, b in zip(giro, giro[1:] + giro[:1])]
                if None not in pesi:
                    meglio = max(meglio, sum(pesi) / q + L + X)
        assert Parole(grafi).limite(X, 100)[0] == int(np.ceil(meglio - 1e-9)), (cam, X, meglio)
        assert prova or meglio == 3187, meglio
    print(f'4. lotti: {n} casi a caso, uguale alla scelta migliore provandole tutte; limite: 60 casi a caso, uguale al giro peggiore provandoli tutti')


def periodi(n=400):
    """`periodo`, `non_lette` e `verifica_lotti` su 8 FPGA finte con parole a caso, contro un conto fatto a mano (prova del revisore, giro 3)."""
    r, rifiutati, stretti, F, fatti = random.Random(3), 0, 0, scambio.F, 0
    while fatti < n:
        arrivi, manda = [{} for _ in range(F)], [set() for _ in range(F)]
        for g in range(F):
            for x in range(r.randint(0, 6)):
                o, s = r.choice([q for q in range(F) if q != g]), r.randint(0, 4)
                if (o, s) not in arrivi[g].values():
                    arrivi[g][x] = o, s
                    manda[o].add(s)
        lettori = [{x for x in arrivi[g] if r.random() < .7} for g in range(F)]
        if not any(lettori):
            continue
        fatti, grafi, t = fatti + 1, [], {}
        for p in range(F):
            ms, lx = sorted(manda[p]), sorted(lettori[p])
            N = len(ms) + len(lx) + 1
            grafi.append(types.SimpleNamespace(
                f=types.SimpleNamespace(p=p, lettori=lettori[p], arrivi=arrivi[p]), n=N, tipo=np.array([XINVIO] * len(ms) + [XRCV] * len(lx) + [0]),
                val=np.array([0] * len(ms) + lx + [0]), dura=np.full(N, L), xs=np.arange(len(ms)), casella=np.array(ms, int),
                xr=np.arange(len(ms), len(ms) + len(lx)), xr_parola=[arrivi[p][x] for x in lx]))
            t[p] = np.array([r.randint(0, 900) for _ in range(N)])
        X, sc = r.randint(1, 1500), scambio.Scambio(grafi)
        P = sc.periodo(t, X)['P']
        partenza = {(p, s): int(t[p][i]) for p in range(F) for i, s in enumerate(grafi[p].casella.tolist())}
        ultimo, primo = {}, {}
        for g in range(F):
            for i, x in enumerate(sorted(lettori[g])):
                o, s = arrivi[g][x]
                ultimo[o, g] = max(ultimo.get((o, g), -1), partenza[o, s])
                primo[o, g] = min(primo.get((o, g), 10 ** 9), int(t[g][grafi[g].xr[i]]))
        calcolo = max(int(t[p].max()) + L for p in range(F))
        assert P == max([calcolo] + [ultimo[k] + L + X - primo[k] for k in ultimo])
        lotto, da, a, altre = sc.non_lette(P)
        assert len(lotto) == sum(map(len, arrivi)) and len(da) == len(a) == sc.n + len(altre)
        assert all(da[i] == o and a[i] == g for (o, _s, g), i in lotto.items())
        controllo = lambda P: verifica_lotti(grafi, [t[p] for p in range(F)], P, X, [0] * F, lambda o, s, g: (o, g, lotto[o, s, g]))[0]
        tardi = any(partenza[q] + L + X > 2 * P - 1 for g in range(F) for x, q in arrivi[g].items() if x not in lettori[g])
        assert bool(controllo(P)) == tardi
        if P > calcolo:
            stretti += 1
            rifiutati += bool(controllo(P - 1))
    assert rifiutati == stretti
    print(f'5. periodo e parole non lette: {n} casi a caso, uguali al conto a mano; un ciclo in meno rifiutato {rifiutati} volte su {stretti}')


if __name__ == '__main__':
    periodi()
    gruppi()
    F0 = rete.Fpga(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 2)
    fasi()
    guasti(F0)
    uguale(F0)
    print('PROVE: OK')
