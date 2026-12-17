"""Divisione fra F FPGA con copia della logica (FRA-FPGA.md X2), sul FNX-IR dopo le letture anticipate (X1).

Vertici = pozzi: ogni registro (cono del suo `next`), ogni memoria (coni delle sue scritture), ogni uscita (suo cono).
I coni si fermano ai registri e agli ingressi; una lettura `memr` nel cono lega il pozzo alla sua memoria (stesso
vertice: dopo X1 succede per i next dei registri D, che leggono la memoria, e per le letture non anticipate).
Peso del vertice = somma, sulle operazioni del cono, di 1 / (vertici che la contengono). Iperarchi: (a) operazioni
condivise, raggruppate per insieme di vertici, peso = quante (tagliarlo = copiarle); (b) registri letti da altri
vertici, peso = alfa x parole di 16 bit (tagliarlo = scambiarli). KaHyPar 1.3.7 com'è, km1, epsilon 3%, seme 1.
Forma compatta: marcature in `array`, firma di 128 bit per l'insieme dei vertici di ogni operazione.

dividi_fpga(g, F, alfa=1.0) -> DivisioneFpga: fpga del padrone di ogni registro, memoria e uscita; operazioni di ogni FPGA.
"""
import array
import collections
import hashlib
import os
import random
import time

SCALA = 4                   # pesi degli iperarchi x 4 prima di arrotondare: alfa = 0,25 vale ancora 1 per parola
INI = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'dl', 'km1_kKaHyPar_sea20.ini')


class ErroreDividiFpga(Exception):
    pass


class DivisioneFpga:
    def __init__(self):
        self.F = 1
        self.fpga_reg = {}      # id del registro -> FPGA del padrone
        self.fpga_mem = {}      # id della memoria -> FPGA
        self.fpga_uscita = []   # indice dell'uscita in g.uscite -> FPGA
        self.ops = []           # FPGA -> set di id delle operazioni (con le copie)
        self.letti = []         # FPGA -> set di id dei registri e degli ingressi letti nei suoi coni
        self.vertici = 0
        self.piu_grande = 0     # operazioni del vertice più grande (limite dei gruppi di memorie)
        self.km1 = 0
        self.secondi = 0.0
        self.metodo = ''        # 'fissa', 'a caso', 'una', 'guardia' (senza iperarchi) o 'kahypar'
        self.impronta = None    # sha256 del testo del FNX-IR su cui è fatta (CATENE-MUX.md S5)


def impronta(g):
    """sha256 del testo FNX-IR (il testo porta gli id: due FNX-IR con id diversi hanno impronte diverse)."""
    return hashlib.sha256(g.testo().encode()).hexdigest()


def _parole(w):
    return -(-w // 16)


def chiave(g, t, i):
    """nome stabile di un pozzo: ('r', nome del registro), ('m', nome della memoria), ('o', indice dell'uscita)."""
    return (t, g.regs[i]['nome']) if t == 'r' else (t, g.mems[i]['nome']) if t == 'm' else (t, i)


def dividi_fpga(g, F, alfa=1.0, seme=1, epsilon=0.03, a_caso=None, fissa=None):
    """a_caso: un random.Random per le prove, che mette ogni vertice in una FPGA a caso al posto di KaHyPar.
    fissa: {chiave del pozzo: FPGA} (X1 voce B: la stessa divisione su un FNX-IR con meno letture anticipate); i pozzi
    di un vertice devono avere la stessa FPGA."""
    t0 = time.time()
    ops = g.nodi
    idx = {x: j for j, x in enumerate(ops)}
    N = len(ops)
    lista = list(ops)
    regs = list(g.regs)
    ingressi = {i for i, _n, _w in g.ingressi}
    # pozzi, in ordine fisso: registri, memorie, uscite
    pozzi = [('r', i, [d['next']]) for i, d in g.regs.items()]
    pozzi += [('m', m, [x for s in d['scritture'] for x in s]) for m, d in g.mems.items()]
    pozzi += [('o', j, [v]) for j, (_n, v) in enumerate(g.uscite)]
    marca = array.array('l', [-1]) * N

    def cono(p, radici):
        """operazioni (indici) del cono, registri/ingressi letti e memorie lette."""
        dentro, letti, mem = [], set(), set()
        pila = list(radici)
        while pila:
            x = pila.pop()
            j = idx.get(x)
            if j is None:
                letti.add(x)
                continue
            if marca[j] == p:
                continue
            marca[j] = p
            dentro.append(j)
            o = ops[x]
            if o[0] == 'memr':
                mem.add(o[2][0])
                pila.append(o[2][1])
            else:
                pila.extend(o[2])
        return dentro, letti, mem
    # vertici = pozzi uniti per memoria letta (union-find)
    padre = list(range(len(pozzi)))

    def trova(a):
        while padre[a] != a:
            padre[a] = padre[padre[a]]
            a = padre[a]
        return a
    di_mem = {m: k for k, (t, m, _r) in enumerate(pozzi) if t == 'm'}
    for k, (_t, _i, radici) in enumerate(pozzi):
        _dentro, _letti, mem = cono(k, radici)
        for m in mem:
            a, b = trova(k), trova(di_mem[m])
            if a != b:
                padre[max(a, b)] = min(a, b)
    radice = sorted({trova(k) for k in range(len(pozzi))})
    vnum = {r: v for v, r in enumerate(radice)}
    vert = [vnum[trova(k)] for k in range(len(pozzi))]
    nv = len(radice)
    membri = [[] for _ in range(nv)]
    for k in range(len(pozzi)):
        membri[vert[k]].append(k)
    # firma dell'insieme dei vertici di ogni operazione e quanti vertici la contengono
    rnd = random.Random(seme)
    firma_v = [(rnd.getrandbits(64), rnd.getrandbits(64)) for _ in range(nv)]
    h1, h2 = array.array('Q', [0]) * N, array.array('Q', [0]) * N
    conta = array.array('l', [0]) * N
    marca = array.array('l', [-1]) * N

    def cono_vertice(v):
        rad = [x for k in membri[v] for x in pozzi[k][2]]
        return cono(v, rad)
    dimensione = [0] * nv
    letti_v = [set() for _ in range(nv)]
    for v in range(nv):
        dentro, letti, _mem = cono_vertice(v)
        dimensione[v] = len(dentro)
        letti_v[v] = letti
        k1, k2 = firma_v[v]
        for j in dentro:
            h1[j] ^= k1
            h2[j] ^= k2
            conta[j] += 1
    gruppo = {}
    gid = array.array('l', [-1]) * N
    for j in range(N):
        if conta[j] > 1:
            gid[j] = gruppo.setdefault((h1[j], h2[j], conta[j]), len(gruppo))
    del h1, h2
    pin = [[] for _ in range(len(gruppo))]
    quanti = [0] * len(gruppo)
    for j in range(N):
        if gid[j] >= 0:
            quanti[gid[j]] += 1
    peso = [0.0] * nv
    marca = array.array('l', [-1]) * N
    solo = array.array('l', [-1]) * N          # operazione in un solo vertice: quale
    for v in range(nv):
        dentro, _l, _m = cono_vertice(v)
        for j in dentro:
            peso[v] += 1.0 / conta[j]
            q = gid[j]
            if q >= 0:
                if not pin[q] or pin[q][-1] != v:
                    pin[q].append(v)
            else:
                solo[j] = v
    reti = collections.Counter()
    for q, p in enumerate(pin):
        reti[tuple(p)] += quanti[q]
    padrone_v = {}
    for k, (t, i, _r) in enumerate(pozzi):
        if t == 'r':
            padrone_v[i] = vert[k]
    lettori = collections.defaultdict(set)
    for v in range(nv):
        for x in letti_v[v]:
            if x in padrone_v and padrone_v[x] != v:
                lettori[x].add(v)
    for x in regs:
        if lettori[x]:
            reti[tuple(sorted(lettori[x] | {padrone_v[x]}))] += alfa * _parole(g.larghezze[x])
    liste = sorted((p, w) for p, w in reti.items() if len(p) > 1 and w > 0)
    d = DivisioneFpga()
    d.F, d.vertici, d.piu_grande = F, nv, max(dimensione, default=0)
    d.impronta = impronta(g)
    pesi = [max(1, round(x)) for x in peso]
    t1 = time.time()
    if fissa is not None:
        d.metodo = 'fissa'
        blocco = [None] * nv
        for k, (t, i, _r) in enumerate(pozzi):
            b = fissa[chiave(g, t, i)]
            if blocco[vert[k]] not in (None, b):
                raise ErroreDividiFpga(f'pozzi dello stesso vertice in due FPGA: {chiave(g, t, i)}')
            blocco[vert[k]] = b
    elif a_caso is not None:
        d.metodo = 'a caso'
        blocco = [a_caso.randrange(F) for _ in range(nv)]
    elif F == 1 or nv <= 1:
        d.metodo = 'una'
        blocco = [0] * nv
    elif not liste or nv <= F:                # KaHyPar 1.3.7 cade senza iperarchi: alla FPGA meno carica, in ordine
        d.metodo = 'guardia'
        carico, blocco = [0] * F, []
        for p in pesi:
            q = carico.index(min(carico))
            blocco.append(q)
            carico[q] += p
    else:
        d.metodo = 'kahypar'
        import kahypar
        ind, arc = [0], []
        for p, _w in liste:
            arc += list(p)
            ind.append(len(arc))
        h = kahypar.Hypergraph(nv, len(liste), ind, arc, F, [max(1, round(SCALA * w)) for _p, w in liste], pesi)
        c = kahypar.Context()
        c.loadINIconfiguration(INI)
        c.setK(F)
        c.setEpsilon(epsilon)
        c.setSeed(seme)
        c.suppressOutput(True)
        kahypar.partition(h, c)
        blocco = [h.blockID(v) for v in range(nv)]
    d.secondi = time.time() - t1
    d.km1 = sum((len({blocco[v] for v in p}) - 1) * w for p, w in liste)
    for k, (t, i, _r) in enumerate(pozzi):
        b = blocco[vert[k]]
        if t == 'r':
            d.fpga_reg[i] = b
        elif t == 'm':
            d.fpga_mem[i] = b
    d.fpga_uscita = [blocco[vert[k]] for k, (t, _i, _r) in enumerate(pozzi) if t == 'o']
    d.ops = [set() for _ in range(F)]
    for j in range(N):
        if gid[j] >= 0:
            for v in pin[gid[j]]:
                d.ops[blocco[v]].add(lista[j])
        elif solo[j] >= 0:
            d.ops[blocco[solo[j]]].add(lista[j])
    d.letti = [set() for _ in range(F)]
    for v in range(nv):
        d.letti[blocco[v]] |= letti_v[v]
    d.blocco_pozzo = {chiave(g, t, i): blocco[vert[k]] for k, (t, i, _r) in enumerate(pozzi)}
    d.secondi_tutto = time.time() - t0
    return d
