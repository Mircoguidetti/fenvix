"""Divisione di una FPGA fra i core (PIANO §3.4): in due passi, con le memorie in 1 core su N, su un toro dato e pieno (k = NX·NY).

1. KaHyPar divide in k parti uguali le sole istruzioni urgenti, quelle da cui dipende un `XSEND` (`../quota-scambio/ridividi.py`).
2. KaHyPar divide tutto, con quelle ferme. Senza istruzioni urgenti, o con passi=1, c'è un passo solo, uguale a `dividi.dividi`.
3. Le memorie: N = 1 come oggi (`dividi._memorie`); N > 1 solo in k // N core in posti fissi (`../o8-memorie/o8.py`).
   Where these two say that the memories do not fit, `_repack` looks for another arrangement before the refusal.
4. I posti sul toro: come oggi (tutte le disposizioni fino a 8 core, poi la ricerca locale), con i core con memoria fermi nei loro posti.
"""
import bisect
import collections
import math
import time
import types

import percorsi  # noqa: F401
import dividi as D
import o8
import ridividi as RD
from compila import parole_per_core
from dividi import ErroreDividi

PACK_STEPS = 100000                              # how many times `_pack` may take a memory back before it gives up
FEW_STEPS = 1000                                 # the same, for the searches that are tried many times
CORE_STEPS = 300                                 # how many ways to fill a core `_fill` may try
HIGHER = 1.1                                     # how much `_repack` raises the ceiling of the instructions when nothing fits under it

LEVEL = 'no arrangement keeps the instructions of the memories level'


def posti_memoria(NX, NY, N):
    """core con memoria: k // N posti fissi, che dipendono solo dal toro e da N (la FPGA è già sintetizzata). Per N 2, 4 e 8 sono quelli di O8."""
    k, passo = NX * NY, o8.PASSO.get(N, 1)
    tutti = [c for c in range(k) if (c % NX + passo * (c // NX)) % N == 0]
    tutti += [c for c in range(k) if (c % NX + passo * (c // NX)) % N]     # toro non multiplo di N: si completa con i primi liberi
    return sorted(tutti[:k // N])


def parole_locali(W, N):
    """parole di memoria di un core con memoria: 2 URAM con N > 1 (O8), se no 1 o 2 come oggi."""
    return o8.W_MEM if N > 1 and W.memorie else parole_per_core(W)


def memories_fit(words, k, N, limit=None):
    """have these memories room in one FPGA of k cores? False also when `_anywhere` gave up."""
    if not words:
        return True
    places = k // N
    room = o8.W_MEM if N > 1 else parole_per_core(types.SimpleNamespace(memorie={0: {'P': max(words), 'n': 1}}))
    if sum(words) > places * room:                              # this and the next one only save time
        return False
    if sum(words) <= places * (room - max(words)):              # any order works
        return True
    return _anywhere(sorted(words, reverse=True), range(places), room, limit)[0] is not None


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


def _pack(words, places, room, weights=None, busy=None, ceiling=None, fullest=True, limit=None):
    """-> ([place of each memory], False), (None, False) when no arrangement exists, (None, True) when the steps ran out.

    words: from the biggest down. Each one goes to the fullest place that has room; when one does not fit, the last choice changes.
    ceiling: at most so many instructions in a place, counting the weight of each memory and those already there (`busy`).
    fullest=False: each one goes to the emptiest place instead, which leaves a little room everywhere for the small ones."""
    left, many, limit = {b: room for b in places}, len(words), PACK_STEPS if limit is None else limit
    if ceiling is None:
        weights, busy, ceiling = [0] * many, {b: 0 for b in places}, 0
    load = dict(busy)

    def choices(i):                                             # the fullest at the end; places equal in words and instructions are the same choice
        some = {(left[b], -load[b]): b for b in places if left[b] >= words[i] and load[b] + weights[i] <= ceiling}
        return [b for _l, b in sorted(some.items(), reverse=fullest)]

    where, open_, steps = [], [choices(0)], 0
    while True:
        if open_[-1]:
            b, i = open_[-1].pop(), len(where)
            left[b] -= words[i]
            load[b] += weights[i]
            where.append(b)
            if len(where) == many:
                return where, False
            open_.append(choices(len(where)))
        else:
            open_.pop()
            steps += 1
            if not where or steps > limit:
                return None, bool(where)
            b = where.pop()
            left[b] += words[len(where)]
            load[b] -= weights[len(where)]


def _fill(sizes, many, room):
    """-> {size: how many}: with the first of `sizes` (from the biggest down), those that leave the least room in one place, after at most CORE_STEPS tries."""
    best, tries, down = (room, {}), 0, [-w for w in sizes]

    def more(i, free, some):
        nonlocal best, tries
        tries += 1
        if some and free < best[0]:
            best = free, some
        for j in range(max(i, bisect.bisect_left(down, -free)), len(sizes) if i else 1):         # the first size always
            for n in range(min(many[sizes[j]], free // sizes[j]), 0, -1):
                if not best[0] or tries > CORE_STEPS:
                    return
                more(j + 1, free - n * sizes[j], {**some, sizes[j]: n})
    more(0, room, {})
    return best[1]


def _core_by_core(words, places, room):
    """-> the place of each memory, or None. One place after the other, each as full as `_fill` can. words: from the biggest down."""
    left, where = collections.defaultdict(list), [None] * len(words)
    for i, w in enumerate(words):
        left[w].append(i)
    for b in places:
        if left:
            for w, n in _fill(list(left), {w: len(x) for w, x in left.items()}, room).items():
                for _ in range(n):
                    where[left[w].pop()] = b
                if not left[w]:
                    del left[w]
    return None if left else where


def _anywhere(words, places, room, limit=None):
    """an arrangement without a ceiling, looked for in three ways, because each one misses what the others find. -> like `_pack`"""
    for fullest in (True, False):
        where, stopped = _pack(words, places, room, fullest=fullest, limit=limit)
        if not stopped:
            return where, False
    where = _core_by_core(words, places, room)
    return where, not where


def _level(words, weights, places, room, busy, average):
    """the arrangement with the instructions as level as they can be, or None when even the highest ceiling finds nothing.
    First at most `average` in a place; then a ceiling higher and higher."""
    busy = {b: busy[b] for b in places}
    ceiling, top = average, max(busy.values()) + sum(weights)
    while ceiling < HIGHER * top:
        where, _stopped = _pack(words, places, room, weights, busy, ceiling, False, FEW_STEPS)
        if where:
            return where
        ceiling *= HIGHER
    return None


def _repack(W, g, pezzo, k, places, room, refusal):
    """all the memories together, with or without instructions, in `places`. -> (parts, {memory: part}); `refusal` again if they do not fit.

    The instructions of the memories are kept level: see `_level`. The first search has no ceiling: it says whether they fit at all."""
    words = {m: d['P'] * d['n'] for m, d in W.memorie.items()}
    order = sorted(words, key=lambda m: (-words[m], m))
    sizes, weights = [words[m] for m in order], [g.pesi[g.memoria_di[m]] if m in g.memoria_di else 0 for m in order]
    fixed, busy = set(g.memoria_di.values()), collections.Counter()
    for v, b in enumerate(pezzo):
        if v not in fixed:
            busy[b] += g.pesi[v]
    where, stopped = _anywhere(sizes, places, room)             # is there an arrangement at all?
    if where is None:
        raise ErroreDividi(f'{refusal} (none found in two searches of {PACK_STEPS} steps and one core by core: there may be one)' if stopped and sum(sizes) <= len(places) * room else str(refusal))
    where = _level(sizes, weights, places, room, busy, o8.TOLLERANZA_ISTR * sum(g.pesi) / k) or where
    pezzo, mem = list(pezzo), dict(zip(order, where))
    for m, v in g.memoria_di.items():                           # all the LLD and LST of a memory are one vertex
        pezzo[v] = mem[m]
    return pezzo, mem


def _memorie_1(W, g, pezzo, k, level):
    """memories in every part. -> (new parts, {memory: part})."""
    room, new = parole_per_core(W), list(pezzo)
    try:
        if level:
            raise ErroreDividi(LEVEL)
        return new, D._memorie(W, g, new, k, room)              # it changes `new`
    except ErroreDividi as e:
        return _repack(W, g, pezzo, k, range(k), room, e)


def _memorie_n(W, g, pezzo, k, N, level):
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
    try:
        if level:
            raise ErroreDividi(LEVEL)
        return _memorie_o8(g, pezzo, k, M, gruppi, sole)
    except ErroreDividi as e:
        weight = collections.Counter()
        for v in gruppi:
            weight[pezzo[v]] += g.pesi[v]
        con = sorted(range(k), key=lambda b: (-weight[b], b))[:M]   # the parts that O8 takes
        return (*_repack(W, g, pezzo, k, con, o8.W_MEM, e), set(con))


def _memorie_o8(g, pezzo, k, M, gruppi, sole):
    """first the memories with instructions, as O8 does, then the others where there is most room."""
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


def dividi(W, esporta, NX, NY, N=1, seme=1, passi=2, eps=0.03, eps_u=0.03, level=False):
    """level: the memories placed by `_repack` at once, for when a core is too full with the first arrangement."""
    if N < 1 or NX < 1 or NY < 1 or passi not in (1, 2):
        raise ErroreDividi(f'parametri: toro {NX} x {NY}, memorie in 1 core su {N}, {passi} passi')
    t0, k, g = time.time(), NX * NY, D.Grafo(W)
    pezzo, km1, urgenti = _pezzi(W, g, esporta, k, seme, passi, eps, eps_u)
    fissi = None
    if N > 1 and W.memorie:
        pezzo, mem, con = _memorie_n(W, g, pezzo, k, N, level)
        fissi = posti_memoria(NX, NY, N)
    else:
        pezzo, mem = _memorie_1(W, g, pezzo, k, level)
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
