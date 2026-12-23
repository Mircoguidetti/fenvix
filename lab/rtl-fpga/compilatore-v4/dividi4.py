"""Divisione di una FPGA fra i core (PIANO §3.4): in due passi, con le memorie in 1 core su N, su un toro dato e pieno (k = NX·NY).

1. KaHyPar divide in k parti uguali le sole istruzioni urgenti, quelle da cui dipende un `XSEND` (`../quota-scambio/ridividi.py`).
2. KaHyPar divide tutto, con quelle ferme. Senza istruzioni urgenti, o con passi=1, c'è un passo solo, uguale a `dividi.dividi`.
3. Le memorie: N = 1 come oggi (`dividi._memorie`); N > 1 solo in k // N core in posti fissi (`../o8-memorie/o8.py`).
4. I posti sul toro: come oggi (tutte le disposizioni fino a 8 core, poi la ricerca locale), con i core con memoria fermi nei loro posti.
"""
import collections
import math
import time

import percorsi  # noqa: F401
import dividi as D
import o8
import ridividi as RD
from compila import parole_per_core
from dividi import ErroreDividi


def posti_memoria(NX, NY, N):
    """core con memoria: k // N posti fissi, che dipendono solo dal toro e da N (la FPGA è già sintetizzata). Per N 2, 4 e 8 sono quelli di O8."""
    k, passo = NX * NY, o8.PASSO.get(N, 1)
    tutti = [c for c in range(k) if (c % NX + passo * (c // NX)) % N == 0]
    tutti += [c for c in range(k) if (c % NX + passo * (c // NX)) % N]     # toro non multiplo di N: si completa con i primi liberi
    return sorted(tutti[:k // N])


def parole_locali(W, N):
    """parole di memoria di un core con memoria: 2 URAM con N > 1 (O8), se no 1 o 2 come oggi."""
    return o8.W_MEM if N > 1 and W.memorie else parole_per_core(W)


def _a_mano(pesi, k):
    """pochi vertici, o nessun iperarco (KaHyPar 1.3.7 lì si ferma): ognuno alla parte meno carica, come `dividi.dividi`."""
    if len(pesi) <= k:
        return list(range(len(pesi)))
    carico, parti = [0] * k, []
    for p in pesi:
        q = carico.index(min(carico))
        parti.append(q)
        carico[q] += p
    return parti


def _pezzi(W, g, esporta, k, seme, passi, eps, eps_u):
    """vertice -> parte, e quante istruzioni urgenti."""
    nv, archi = len(g.pesi), [p for _v, p, _s in g.archi]
    urg = RD.urgenti(W, esporta) if passi == 2 and esporta else set()
    if k == 1 or nv <= 1:
        return [0] * nv, 0, len(urg)
    if nv <= k or not archi:
        return _a_mano(g.pesi, k), 0, len(urg)
    if not urg:
        return (*D._kahypar(g, k, seme, eps), 0)
    peso_u = collections.Counter(g.vertice[q] for q in urg)
    vs = sorted(peso_u)
    num = {v: i for i, v in enumerate(vs)}
    archi_u = [p for p in ([num[x] for x in pin if x in num] for pin in archi) if len(p) >= 2]
    pesi_u = [peso_u[v] for v in vs]
    if len(vs) <= k or not archi_u:
        parti = _a_mano(pesi_u, k)
    else:
        parti = RD._parti(pesi_u, archi_u, k, seme, eps_u)[0]
    fermi = {v: parti[i] for v, i in num.items()}
    if len(fermi) == nv:
        return [fermi[v] for v in range(nv)], None, len(urg)
    pezzo, km1 = RD._parti(g.pesi, archi, k, seme, eps, fermi)
    if any(pezzo[v] != b for v, b in fermi.items()):
        raise ErroreDividi('KaHyPar ha spostato un vertice fermo')
    return pezzo, km1, len(urg)


def _memorie_n(W, g, pezzo, k, N):
    """memorie solo in k // N parti. -> (parti nuove, {memoria: parte}, insieme delle parti con memoria)."""
    M = k // N
    if M < 1:
        raise ErroreDividi(f'{k} core con le memorie in 1 su {N}: nessun core con memoria')
    gruppi = collections.Counter()
    sole = {}                                                   # memorie senza LLD né LST: nessun vertice (O8 lì si ferma)
    for m, d in W.memorie.items():
        p = d['P'] * d['n']
        if p > o8.W_MEM:
            raise ErroreDividi(f'memoria {d["nome"]}: {p} parole, più di {o8.W_MEM}')
        if m in g.memoria_di:
            gruppi[g.memoria_di[m]] += p
        else:
            sole[m] = p
    pezzo, con = o8.assegna({v: (p, g.pesi[v]) for v, p in gruppi.items()}, g, pezzo, k, M)
    uso = collections.Counter()
    for v, p in gruppi.items():
        uso[pezzo[v]] += p
    dove = {m: pezzo[v] for m, v in g.memoria_di.items()}
    for m, p in sorted(sole.items(), key=lambda mp: (-mp[1], mp[0])):
        b = min(sorted(con), key=lambda q: uso[q])
        if uso[b] + p > o8.W_MEM:
            raise ErroreDividi(f'le memorie non stanno in {M} core da {o8.W_MEM} parole')
        uso[b] += p
        dove[m] = b
    return pezzo, dove, con


def dividi(W, esporta, NX, NY, N=1, seme=1, passi=2, eps=0.03, eps_u=0.03):
    if N < 1 or NX < 1 or NY < 1 or passi not in (1, 2):
        raise ErroreDividi(f'parametri: toro {NX} x {NY}, memorie in 1 core su {N}, {passi} passi')
    t0, k, g = time.time(), NX * NY, D.Grafo(W)
    pezzo, km1, urgenti = _pezzi(W, g, esporta, k, seme, passi, eps, eps_u)
    fissi = None
    if N > 1 and W.memorie:
        pezzo, mem, con = _memorie_n(W, g, pezzo, k, N)
        fissi = posti_memoria(NX, NY, N)
    else:
        mem = D._memorie(W, g, pezzo, k, parole_per_core(W))
    traffico = collections.Counter()
    for _v, pin, src in g.archi:                                # un invio per (valore, parte che lo usa), come `dividi.dividi`
        for b in {pezzo[x] for x in pin} - {pezzo[src]}:
            traffico[(pezzo[src], b)] += 1
    if fissi is not None:
        pos = o8.posti(traffico, k, NX, NY, con, fissi)
    elif math.factorial(k) <= D.TUTTE_LE_DISPOSIZIONI:
        pos = D._posti(traffico, k, NX, NY, 'migliore')
    else:
        pos = o8.posti(traffico, k, NX, NY)
    div = D.Divisione({i: pos[pezzo[v]] for i, v in g.vertice.items()}, {m: pos[p] for m, p in mem.items()}, NX, NY, k, km1,
                      time.time() - t0)
    div.urgenti = urgenti
    return div
