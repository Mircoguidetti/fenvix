"""O8 (N4-MEMORIA.md §5, punto aperto A1): le memorie del chip solo in 1 core su N, messe insieme.

Si usa il compilatore della fase 2 da fuori: nessun suo file cambia. Dentro questo processo si sostituiscono
`compila.dividi` (divisione in core e posto sul toro) e `compila.parole_per_core` (W = 32.768 parole, 2 URAM, nei core
con memoria). Tutto il resto (KaHyPar, calendario, registri, riparto, spostamento di alberi, unione fra FPGA) è quello
di oggi.

Forma provata: su un toro NX x NY con k core, M = k // N core hanno 2 URAM di dati, gli altri nessuna. I core con
memoria sono sempre gli stessi (`posti_memoria`), come in una FPGA già sintetizzata. KaHyPar divide come oggi; gli M
pezzi con più istruzioni di memoria diventano i pezzi con memoria; ogni altra memoria va, con tutte le sue `LLD` e
`LST`, nel pezzo con memoria con cui divide più valori, se ci sta (parole, e istruzioni entro il 10% sopra la media).
N = 0: le memorie dove le mette il compilatore di oggi, con la ricerca dei posti fatta più in fretta (stesse scelte:
`prove.py`).
"""
import collections
import os
import sys
import time

import numpy as np

QUI = os.path.dirname(os.path.abspath(__file__))
FASE2 = os.path.join(QUI, '..', 'fase2')
sys.path[:0] = [os.path.join(FASE2, 'compilatore'), os.path.join(FASE2, 'motore'),
                os.path.join(QUI, '..', 'fase1', 'fnxir')]
import compila  # noqa: E402
import dividi as D  # noqa: E402

W_MEM = 32768                                    # parole di un core con memoria: 2 URAM (N4-MEMORIA §3)
TOLLERANZA_ISTR = 1.10                           # istruzioni di un core con memoria sulla media
PASSO = {2: 1, 4: 2, 8: 3}                       # posto fisso: core (x, y) con (x + passo·y) mod N = 0
ORIGINALI = (compila.dividi, compila.parole_per_core)


def posti_memoria(k, NX, NY, N):
    """I core con memoria nella forma fissa: M = k // N, sparsi sul toro."""
    tutti = [c for c in range(NX * NY) if (c % NX + PASSO[N] * (c // NX)) % N == 0]
    M = k // N
    if len(tutti) < M:                           # toro non multiplo di N: si completa con i primi core liberi
        tutti += [c for c in range(NX * NY) if c not in set(tutti)][:M - len(tutti)]
    return sorted(tutti[:M])


def posti(traffico, k, NX, NY, mem_pezzi=None, mem_posti=None):
    """`dividi._posti` (disposizione 'migliore', ricerca locale) con i costi per differenza: stesse mosse, nello stesso
    ordine. Con mem_pezzi e mem_posti i pezzi con memoria restano nei posti con memoria."""
    P = NX * NY
    c = np.arange(P)
    S = (c[None, :] % NX - c[:, None] % NX) % NX + (c[None, :] // NX - c[:, None] // NX) % NY
    T = np.zeros((k, k), dtype=np.int64)
    for (a, b), n in traffico.items():
        T[a, b] += n
    vincolo = mem_posti is not None
    if vincolo:
        con = sorted(mem_pezzi)
        liberi = [p for p in range(P) if p not in set(mem_posti)] + list(mem_posti)[len(con):]
        pos = np.zeros(k, dtype=np.int64)
        for i, p in zip(con, mem_posti):
            pos[i] = p
        for i, p in zip([i for i in range(k) if i not in set(con)], liberi):
            pos[i] = p
        e_mem = np.zeros(k, dtype=bool)
        e_mem[con] = True
        posto_mem = np.zeros(P, dtype=bool)
        posto_mem[list(mem_posti)] = True
    else:
        pos = np.arange(k)
    chi = np.full(P, -1)
    chi[pos] = np.arange(k)

    def differenze(i):
        """costo(dopo) - costo(ora) se il pezzo i va nel posto q, per ogni q (scambio se q è occupato)."""
        pi = pos[i]
        A = S[:, pos] @ T[i] + S[pos, :].T @ T[:, i]              # costo di i in ogni posto q
        d = A - A[pi]
        occ = np.nonzero(chi >= 0)[0]
        j = chi[occ]
        pj = occ
        B = T[j] @ S[pi, pos] + T[:, j].T @ S[pos, pi]             # costo di j nel posto di i
        C = (T[j] * S[pj][:, pos]).sum(1) + (T[:, j].T * S[pos][:, pj].T).sum(1)
        d[occ] += B - C + T[i, j] * S[pj, pi] + T[j, i] * S[pi, pj] + T[i, j] * S[pi, pj] + T[j, i] * S[pj, pi]
        d[pi] = 0
        if vincolo:                              # un pezzo con memoria non esce dai posti con memoria
            vietato = np.zeros(P, dtype=bool)
            if e_mem[i]:
                vietato |= ~posto_mem
            if not posto_mem[pi]:
                vietato[occ[e_mem[j]]] = True
            d[vietato] = 0
        return d
    cambiato = True
    while cambiato:
        cambiato = False
        for i in range(k):
            q = 0
            while q < P:
                buoni = np.nonzero(differenze(i)[q:] < 0)[0]
                if not len(buoni):
                    break
                q += int(buoni[0])
                p, j = pos[i], chi[q]
                chi[p] = j
                if j >= 0:
                    pos[j] = p
                pos[i], chi[q] = q, i
                cambiato = True
                q += 1
    return [int(p) for p in pos]


def gruppi_memoria(W, g):
    """vertice di memoria -> (parole, istruzioni). Una memoria senza `LLD` né `LST` non ha un vertice."""
    parole = collections.Counter()
    for m, d in W.memorie.items():
        p = d['P'] * d['n']
        if p > W_MEM:
            raise D.ErroreDividi(f'memoria {d["nome"]}: {p} parole, più di {W_MEM}')
        if m in g.memoria_di:
            parole[g.memoria_di[m]] += p
        elif p:
            raise D.ErroreDividi(f'memoria {d["nome"]} senza LLD né LST: caso non previsto qui')
    return {v: (p, g.pesi[v]) for v, p in parole.items()}


def assegna(gruppi, g, pezzo, k, M):
    """-> (pezzo nuovo, insieme dei pezzi con memoria). `pezzo` non si tocca; cambiano solo i vertici di memoria."""
    pezzo = list(pezzo)
    carico, di_mem = collections.Counter(), collections.Counter()
    for v, b in enumerate(pezzo):
        carico[b] += g.pesi[v]
    for v, (_p, w) in gruppi.items():
        di_mem[pezzo[v]] += w
    con = sorted(range(k), key=lambda b: (-di_mem[b], b))[:M]
    dentro = set(con)
    tetto = TOLLERANZA_ISTR * sum(g.pesi) / k
    archi_di = collections.defaultdict(list)
    for j, (_v, pin, _s) in enumerate(g.archi):
        for x in pin:
            if x in gruppi:
                archi_di[x].append(j)
    parole = collections.Counter()
    for v in sorted(gruppi, key=lambda v: (-gruppi[v][0], v)):  # le grandi prima: ognuna a casa sua se ci sta
        p, w = gruppi[v]
        if pezzo[v] in dentro and parole[pezzo[v]] + p <= W_MEM:
            parole[pezzo[v]] += p
            continue
        legami = collections.Counter()
        for j in archi_di[v]:
            for b in {pezzo[x] for x in g.archi[j][1] if x != v}:
                legami[b] += 1
        ok = [b for b in con if parole[b] + p <= W_MEM]
        if not ok:
            raise D.ErroreDividi(f'le memorie ({sum(p for p, _ in gruppi.values())} parole) non stanno in {M} core da '
                                 f'{W_MEM} parole')
        leggeri = [b for b in ok if carico[b] + w <= tetto]
        if leggeri:
            b = max(leggeri, key=lambda b: (legami[b], -carico[b], -b))
        else:
            b = min(ok, key=lambda b: (carico[b], b))
        carico[pezzo[v]] -= w
        carico[b] += w
        parole[b] += p
        pezzo[v] = b
    return pezzo, dentro


def fa_dividi(N, seme=1, epsilon=0.03):
    """La funzione che prende il posto di `dividi.dividi` in `compila`."""
    def dividi(W, k, W_parole=16384, disposizione='migliore'):
        g = D.Grafo(W)
        t = time.time()
        pezzo, km1_kahypar = D._kahypar(g, k, seme, epsilon)
        if N == 0:
            mem, con = D._memorie(W, g, pezzo, k, W_parole), None
        else:
            if k // N < 1:
                raise D.ErroreDividi(f'k {k} con 1 core su {N}: nessun core con memoria')
            pezzo, con = assegna(gruppi_memoria(W, g), g, pezzo, k, k // N)
            mem = {m: pezzo[g.memoria_di[m]] if m in g.memoria_di else min(con) for m in W.memorie}
        secondi = time.time() - t
        traffico = collections.Counter()
        for _v, pin, src in g.archi:             # come `dividi.dividi`
            for b in {pezzo[x] for x in pin} - {pezzo[src]}:
                traffico[(pezzo[src], b)] += 1
        NX = 1
        while NX * NX < k:
            NX += 1
        NY = (k + NX - 1) // NX
        pos = posti(traffico, k, NX, NY, con, posti_memoria(k, NX, NY, N) if N else None)
        core = {i: pos[pezzo[v]] for i, v in g.vertice.items()}
        return D.Divisione(core, {m: pos[p] for m, p in mem.items()}, NX, NY, k, km1_kahypar, secondi)
    return dividi


def usa(N, seme=1):
    """Sostituisce la divisione nel compilatore di questo processo. N = 'oggi': il compilatore di oggi, com'è."""
    if N == 'oggi':
        if seme != 1:
            raise ValueError('il compilatore di oggi ha un seme solo, 1')
        compila.dividi, compila.parole_per_core = ORIGINALI
        return
    compila.dividi = fa_dividi(N, seme)
    compila.parole_per_core = (lambda W: W_MEM) if N else ORIGINALI[1]
