"""Divisione del FNX-W in k core di una FPGA e posto dei pezzi sul toro (COMPILATORE.md C1, C1-bis).

Vertici: gruppi di istruzioni che stanno nello stesso core (catena di riporto, tutte le `LLD`/`LST` di una memoria,
ogni altra istruzione da sola). Le `SET` non sono vertici: le costanti vanno in registri con `init` (C1).
Iperarchi: uno per valore, pin = gruppo che lo produce + gruppi che lo usano; per una parola di stato il produttore è
il gruppo del suo `next`. KaHyPar 1.3.7 (venv della fase 1) non modificato, stessa configurazione della fase 1.

Uso: dividi(W, k, W_parole=16384) -> Divisione (core di ogni istruzione, core di ogni memoria, NX, NY).
"""
import collections
import itertools
import os

from legalizza import CAMPI_REG           # anche il percorso di fase1/fnxir
import split_memories

INI = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'dl', 'km1_kKaHyPar_sea20.ini')
TUTTE_LE_DISPOSIZIONI = 40320            # oltre, ricerca locale: scambi e spostamenti su core liberi (C1-bis)


class ErroreDividi(Exception):
    pass


def produttori(W):
    """valore -> indice dell'istruzione che lo scrive."""
    return {d['rd']: k for k, d in enumerate(W.istr) if d['rd'] is not None}


def costanti(W):
    """valore -> costante a 16 bit, per i valori fatti da `SET`."""
    return {d['rd']: d['v'] for d in W.istr if d['nome'] == 'SET'}


class Grafo:
    def __init__(self, W):
        I = W.istr
        prod = produttori(W)
        par = list(range(len(I)))

        def trova(x):
            while par[x] != x:
                par[x] = par[par[x]]
                x = par[x]
            return x

        def unisci(a, b):
            par[trova(a)] = trova(b)
        primo_di = {}
        for k, d in enumerate(I):
            if d['nome'] in ('ADDC', 'SUBB'):               # riporto: il SEND lo azzera (ISA §4), non passa fra core
                unisci(k, prod[d['c']])
            elif d['nome'] == 'GETC':
                unisci(k, prod[d['a']])
            if 'mem' in d:                                   # una memoria intera in un core
                if d['mem'] in primo_di:
                    unisci(k, primo_di[d['mem']])
                else:
                    primo_di[d['mem']] = k
        self.vertice = {}                                    # istruzione (non SET) -> vertice
        self.gruppi = []                                     # vertice -> istruzioni
        radice = {}
        for k, d in enumerate(I):
            if d['nome'] == 'SET':
                continue
            r = trova(k)
            if r not in radice:
                radice[r] = len(self.gruppi)
                self.gruppi.append([])
            self.vertice[k] = radice[r]
            self.gruppi[radice[r]].append(k)
        self.pesi = [len(g) for g in self.gruppi]
        self.memoria_di = {m: self.vertice[k] for m, k in primo_di.items()}
        self.next_di = {}                                    # parola di stato -> valore del next
        for s in W.stato.values():
            for x, n in zip(s['parole'], s['next']):
                self.next_di[x] = n
                if n in prod and I[prod[n]]['nome'] != 'SET':
                    self.pesi[self.vertice[prod[n]]] += 1    # la scrittura del padrone (OR stato, next, next)
        usi = collections.defaultdict(set)
        for k, d in enumerate(I):
            if d['nome'] == 'SET':
                continue
            for c in CAMPI_REG:
                if c in d:
                    usi[d[c]].add(self.vertice[k])
        self.archi = []                                      # (valore, [vertici], vertice che lo produce)
        for v, chi in usi.items():
            src = self.next_di.get(v, v)
            if src in prod and I[prod[src]]['nome'] != 'SET':
                pin = sorted(chi | {self.vertice[prod[src]]})
                if len(pin) >= 2:
                    self.archi.append((v, pin, self.vertice[prod[src]]))


class Divisione:
    def __init__(self, core, mem_core, NX, NY, k, km1, secondi):
        self.core = core            # istruzione (non SET) -> numero del core sul toro
        self.mem_core = mem_core    # memoria -> core
        self.NX, self.NY = NX, NY
        self.k, self.km1, self.secondi = k, km1, secondi


def salti(a, b, NX, NY):
    return (b % NX - a % NX) % NX + (b // NX - a // NX) % NY


def _kahypar(g, k, seme, epsilon):
    import kahypar
    idx, pin = [0], []
    for _v, p, _s in g.archi:
        pin += p
        idx.append(len(pin))
    h = kahypar.Hypergraph(len(g.pesi), len(g.archi), idx, pin, k, [1] * len(g.archi), g.pesi)
    ctx = kahypar.Context()
    ctx.loadINIconfiguration(INI)
    ctx.setK(k)
    ctx.setEpsilon(epsilon)
    ctx.setSeed(seme)
    ctx.suppressOutput(True)
    kahypar.partition(h, ctx)
    return [h.blockID(i) for i in range(len(g.pesi))], kahypar.connectivityMinusOne(h)


def _memorie(W, g, pezzo, k, W_parole):
    """C1: se le memorie di un pezzo superano W parole, la più piccola va nel pezzo con meno memoria."""
    parole = {m: d['P'] * d['n'] for m, d in W.memorie.items()}
    for m, p in parole.items():
        if p > W_parole:
            raise ErroreDividi(f'memoria {W.memorie[m]["nome"]}: {p} parole, più di {W_parole}')
    dove = {m: (pezzo[g.memoria_di[m]] if m in g.memoria_di else 0) for m in W.memorie}
    for _giro in range(len(parole) + 1):
        uso = collections.Counter()
        for m, p in dove.items():
            uso[p] += parole[m]
        pieni = [p for p in range(k) if uso[p] > W_parole]
        if not pieni:
            return dove
        p = pieni[0]
        m = min((m for m in dove if dove[m] == p), key=lambda m: parole[m])
        dest = min(range(k), key=lambda q: uso[q])
        if uso[dest] + parole[m] > W_parole:
            break
        dove[m] = dest
        if m in g.memoria_di:
            pezzo[g.memoria_di[m]] = dest
    if any(split_memories.MARK in d['nome'] for d in W.memorie.values()):
        # i pezzi di una memoria tagliata riempiono un core intero, e qui sopra le memorie piccole prendono i core vuoti uno alla volta: da capo, la più
        # grande per prima. Solo con memorie tagliate: gli altri circuiti hanno lo stesso programma di prima, anche fra i semi che non ci stavano
        uso = collections.Counter()
        for m in sorted(parole, key=lambda m: -parole[m]):
            if uso[dove[m]] + parole[m] > W_parole:
                dove[m] = min(range(k), key=lambda q: uso[q])
            uso[dove[m]] += parole[m]
            if m in g.memoria_di:
                pezzo[g.memoria_di[m]] = dove[m]
        if max(uso.values()) <= W_parole:
            return dove
    raise ErroreDividi(f'le memorie ({sum(parole.values())} parole) non stanno in {k} core da {W_parole} parole')


def _posti(traffico, k, NX, NY, disposizione):
    """C1-bis: pezzo -> core del toro, con la somma dei salti pesata dal traffico più piccola."""
    posti = list(range(NX * NY))

    def costo(pos):
        return sum(n * salti(pos[a], pos[b], NX, NY) for (a, b), n in traffico.items())
    if disposizione == 'in fila' or k == 1:
        return list(range(k))
    if disposizione == 'a caso':
        import random
        r = random.Random(k)
        pos = r.sample(posti, k)
        return pos
    totale = 1
    for i in range(k):
        totale *= len(posti) - i
    if totale <= TUTTE_LE_DISPOSIZIONI:
        return list(min(itertools.permutations(posti, k), key=costo))
    pos = list(range(k))
    migliore = costo(pos)
    cambiato = True
    while cambiato:
        cambiato = False
        for i in range(k):
            for q in posti:
                prova = list(pos)
                if q in prova:
                    j = prova.index(q)
                    prova[i], prova[j] = prova[j], prova[i]
                else:
                    prova[i] = q
                c = costo(prova)
                if c < migliore:
                    pos, migliore, cambiato = prova, c, True
    return pos


def dividi(W, k, W_parole=16384, seme=1, epsilon=0.03, disposizione='migliore'):
    import time
    g = Grafo(W)
    t = time.time()
    nv = len(g.pesi)
    if k == 1 or nv <= 1:
        pezzo, km1 = [0] * nv, 0
    elif nv <= k:
        pezzo, km1 = list(range(nv)), None
    elif not g.archi:                        # KaHyPar 1.3.7 si ferma (segmentation fault) senza iperarchi: a mano
        carico = [0] * k
        pezzo = []
        for p in g.pesi:
            q = carico.index(min(carico))
            pezzo.append(q)
            carico[q] += p
        km1 = 0
    else:
        pezzo, km1 = _kahypar(g, k, seme, epsilon)
    secondi = time.time() - t
    mem = _memorie(W, g, pezzo, k, W_parole)
    traffico = collections.Counter()
    for _v, pin, src in g.archi:             # un invio per (valore, pezzo che lo usa), dal pezzo che lo produce
        for b in {pezzo[x] for x in pin} - {pezzo[src]}:
            traffico[(pezzo[src], b)] += 1
    NX = 1
    while NX * NX < k:
        NX += 1
    NY = (k + NX - 1) // NX
    pos = _posti(traffico, k, NX, NY, disposizione)
    core = {i: pos[pezzo[v]] for i, v in g.vertice.items()}
    return Divisione(core, {m: pos[p] for m, p in mem.items()}, NX, NY, k, km1, secondi)
