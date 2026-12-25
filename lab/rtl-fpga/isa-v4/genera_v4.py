"""Circuiti RTL a caso, il loro interprete e un piccolo compilatore verso l'ISA v4 (schedule modulare a lista).

Serve solo a provare il contratto: circuiti piccoli, parole da 16 bit. Non è il generatore della fase 2 e non dice
niente sulla velocità dei chip veri.
"""
import copy
import random
from collections import defaultdict

import modello_v4 as MV
from modello_v4 import ISA, M16, alu

BIN = ['ADD', 'SUB', 'MUL', 'MULH', 'AND', 'OR', 'XOR', 'SEQ', 'SLTU', 'SLTS']
UNA = ['SHL', 'SHR', 'SRA', 'SLICE', 'GETC']


class Circuito:
    """nodi: lista di (op, costanti, [argomenti]); argomento = ('r', i) | ('i', i) | ('k', valore) | ('n', nodo).
    Un nodo LLD legge la memoria m all'indirizzo arg & (prof - 1) (il nodo AND è esplicito)."""

    def __init__(self, seme):
        r = self.rnd = random.Random(seme)
        self.nreg, self.ninp = r.randint(2, 8), r.randint(1, 3)
        self.nmem = r.choice([0, 1, 1, 2])
        self.prof = 8
        self.iniziali = [r.getrandbits(16) for _ in range(self.nreg)]
        self.tab = [r.getrandbits(16) for _ in range(32)]
        self.nodi = []

        def arg():
            x = r.random()
            if self.nodi and x < 0.5:
                return ('n', r.randrange(max(0, len(self.nodi) - 6), len(self.nodi)))
            if x < 0.8 or not self.nodi:
                return ('r', r.randrange(self.nreg))
            return ('i', r.randrange(self.ninp)) if x < 0.93 else ('k', r.getrandbits(16))

        def nodo(op, cost, args):
            self.nodi.append((op, cost, args))
            return ('n', len(self.nodi) - 1)

        def indirizzo():
            return nodo('AND', {}, [arg(), ('k', self.prof - 1)])
        for _ in range(r.randint(5, 26)):
            x = r.random()
            if self.nmem and x < 0.15:
                nodo('LLD', {'mem': r.randrange(self.nmem)}, [indirizzo()])
            elif x < 0.35:
                nodo('LUT', {'f': r.randrange(32)}, [arg() for _ in range(4)])
            elif x < 0.45:
                nodo('MUX', {}, [arg(), arg(), arg()])                          # a, b, c
            elif x < 0.6:
                op = r.choice(UNA)
                lo = r.randrange(16)
                c = {'SLICE': {'lo': lo, 'w': r.randint(1, 16 - lo)}, 'GETC': {}}.get(op, {'k': r.randrange(16)})
                nodo(op, c, [arg()])
            elif x < 0.65:
                nodo(r.choice(['ADDC', 'SUBB']), {}, [arg(), arg(), arg()])
            else:
                nodo(r.choice(BIN), {}, [arg(), arg()])
        self.scritture = [(m, indirizzo(), arg(), arg()) for m in range(self.nmem) for _ in range(r.randint(1, 2))]
        self.next = [arg() if r.random() < 0.85 else ('r', r.randrange(self.nreg)) for _ in range(self.nreg)]
        self.usc = [arg() for _ in range(r.randint(1, 3))]
        # fermata: vera di rado (un nodo su 16 bit con maschera di pochi bit)
        self.ferma = nodo('SEQ', {}, [nodo('AND', {}, [arg(), ('k', 7)]), ('k', r.randrange(8))])


def anticipa(c):
    """Come `fase2/compilatore/anticipa.py`: ogni lettura di memoria con l'indirizzo che dipende solo da registri diventa
    un registro nuovo, calcolato un ciclo prima. Torna il circuito nuovo; `derivati` dice come rifarli dopo un deposito."""
    g = copy.copy(c)
    g.nodi, g.iniziali, g.next, g.derivati = [], list(c.iniziali), [], []
    buono, nuovo = {}, {}                                       # nodo -> dipende solo da registri; lettura -> registro
    for q, (op, _cost, args) in enumerate(c.nodi):
        buono[q] = all(x[0] in 'rk' or x[0] == 'n' and buono[x[1]] for x in args)
        if op == 'LLD' and buono[q]:
            nuovo[q] = len(g.iniziali)
            g.iniziali.append(0)                                # al ciclo 0 le memorie valgono 0
    g.nreg = len(g.iniziali)
    usa = lambda x: ('r', nuovo[x[1]]) if x[0] == 'n' and x[1] in nuovo else x
    for op, cost, args in c.nodi:
        g.nodi.append((op, cost, [usa(x) for x in args]))
    g.next, g.usc, g.ferma = [usa(x) for x in c.next], [usa(x) for x in c.usc], usa(c.ferma)
    g.scritture = [(m, usa(i), usa(d), usa(e)) for m, i, d, e in c.scritture]
    copia = {}

    def agg(op, cost, args):
        g.nodi.append((op, cost, args))
        return ('n', len(g.nodi) - 1)

    def dopo(x):
        """x con i valori del ciclo dopo."""
        if x[0] == 'k':
            return x
        if x[0] == 'r':
            return g.next[x[1]]
        if x[1] not in copia:
            op, cost, args = g.nodi[x[1]]
            q = {'GETC': 0, 'ADDC': 2, 'SUBB': 2}.get(op)       # il riporto di un registro è 0, quello del suo next no
            copia[x[1]] = agg(op, cost, [('k', 0) if i == q and y[0] == 'r' else dopo(y) for i, y in enumerate(args)])
        return copia[x[1]]
    for q in nuovo:                                             # nell'ordine: una catena trova pronto il next di prima
        m, ind = c.nodi[q][1]['mem'], g.nodi[q][2][0]
        a = dopo(ind)
        v = agg('LLD', {'mem': m}, [a])
        for _m, i, d, e in (x for x in g.scritture if x[0] == m):
            v = agg('MUX', {}, [d, v, agg('AND', {}, [e, agg('SEQ', {}, [i, a])])])
        g.next.append(v)
        g.derivati.append((nuovo[q], m, ind))
    return g


class Interprete:
    """Il circuito eseguito direttamente, un ciclo RTL alla volta: è il riferimento."""

    def __init__(self, c):
        self.c, self.R = c, list(c.iniziali)
        self.M = [[0] * c.prof for _ in range(c.nmem)]

    def ciclo(self, inp):
        c, V = self.c, []
        val = lambda x: {'r': lambda: (self.R[x[1]], 0), 'i': lambda: (inp[x[1]], 0), 'k': lambda: (x[1], 0),
                         'n': lambda: V[x[1]]}[x[0]]()
        for op, cost, args in c.nodi:
            a = [val(x) for x in args] + [(0, 0)] * 4
            if op == 'LLD':
                V.append((self.M[cost['mem']][a[0][0]], 0))
            else:
                V.append(alu(op, cost, a[0][0], a[1][0], a[2][0], a[3][0], a[2][1], a[0][1], c.tab))
        out, ferma = [val(x)[0] for x in c.usc], val(c.ferma)[0]
        nuovi = [val(x)[0] for x in c.next]
        for m, ind, dato, en in [(m, val(i)[0], val(d)[0], val(e)[0]) for m, i, d, e in c.scritture]:
            if en & 1:
                self.M[m][ind] = dato
        self.R = nuovi
        return out, ferma


class NonSta(Exception):
    pass


class N:
    """un'istruzione da mettere: s = ciclo nominale dentro la sua iterazione (0 .. voli * II - 1)."""
    __slots__ = ('nome', 'v', 'core', 'legge', 'dove', 'min', 'max', 'succ', 'pred', 's', 'h', 'dest', 'n', 'ultimo')

    def __init__(self, nome, core, legge=(), v=None, dove=None, dest=None):
        self.nome, self.core, self.legge, self.v, self.dove, self.dest = nome, core, dict(legge), v or {}, dove, dest
        self.min, self.max, self.succ, self.pred, self.s, self.h, self.ultimo = 0, None, [], 0, None, 0, False


def compila(cir, seme, voli=2, F=None, NX=None, NY=None, L=None, X=None, tutti_singoli=False, sfasa=True):
    """(doc, istruzioni) dell'ISA v4. Prova II crescenti finché lo schedule modulare entra."""
    r = random.Random(seme)
    F = F or r.choice([1, 2, 2, 3])
    NX, NY = NX or r.randint(1, 3), NY or r.randint(1, 2)
    L, X = L or r.randint(1, 5), X or r.randint(1, 30)
    # --- pozzi e FPGA: chi legge una memoria sta nella FPGA della memoria
    coni = {}

    def cono(x, visti):
        if x[0] == 'n' and x[1] not in visti:
            visti.add(x[1])
            for y in cir.nodi[x[1]][2]:
                cono(y, visti)
        return visti
    pozzi = [('reg', i, [x]) for i, x in enumerate(cir.next)] + [('usc', i, [x]) for i, x in enumerate(cir.usc)] + \
            [('mem', m, [x for q, i, d, e in cir.scritture if q == m for x in (i, d, e)]) for m in range(cir.nmem)] + \
            [('ferma', 0, [cir.ferma])]
    gruppo = {}

    def radice(m):
        while gruppo.setdefault(m, m) != m:
            m = gruppo[m]
        return m
    for t, i, args in pozzi:
        s = coni[(t, i)] = set()
        for x in args:
            cono(x, s)
        mm = {cir.nodi[q][1]['mem'] for q in s if cir.nodi[q][0] == 'LLD'} | ({i} if t == 'mem' else set())
        coni[(t, i, 'm')] = mm
        for m in mm:
            gruppo[radice(m)] = radice(min(mm))
    casa_mem = {m: r.randrange(F) for m in range(cir.nmem)}
    casa = {}
    for t, i, _a in pozzi:
        mm = coni[(t, i, 'm')]
        casa[(t, i)] = casa_mem[radice(min(mm))] if mm else r.randrange(F)
    ncore = NX * NY
    core_mem = {m: r.randrange(ncore) for m in range(cir.nmem)}
    base_mem = {m: 3 + m * cir.prof for m in range(cir.nmem)}
    doppi_stato = {}
    II = 8
    for _giro in range(60):
        try:
            return _prova(cir, r, dict(voli=voli, F=F, NX=NX, NY=NY, L=L, X=X), II, pozzi, coni, casa, ncore,
                          core_mem, base_mem, doppi_stato, tutti_singoli, sfasa)
        except NonSta:
            II = II + max(2, II // 6)
    raise NonSta('nessun II')


def _prova(cir, r, par, II, pozzi, coni, casa, ncore, core_mem, base_mem, doppi, tutti_singoli, sfasa):
    voli, F, NX, NY, L, X = (par[k] for k in ('voli', 'F', 'NX', 'NY', 'L', 'X'))
    Rn = r.choice([256, 512])
    R, Rnd = 2048, r.choice([64, 96, 128, Rn - 128])
    Rd = defaultdict(lambda: r.choice([128, 256, 512, 1024]))   # per core
    nodi, archi = [], []                                # archi (a, b, w, d): s_b + d * II >= s_a + w

    def metti(*a, **k):
        x = N(*a, **k)
        x.n = len(nodi)
        nodi.append(x)
        return x
    kcost = defaultdict(dict)                           # (f, c) -> {costante: registro}
    lett_stato = defaultdict(list)                      # (reg, f, c) -> [N che legge]
    cassetta, voci_ing, voci_stato = defaultdict(int), {}, {}
    valore = {}                                         # (f, 'n', nodo) -> N che lo fa; (f, c, chiave) -> N che lo porta
    vita = defaultdict(list)                            # N produttore -> [N che leggono dal suo registro]

    def ricevi(f, c, chiave):
        """un XRCV per (core, valore): ingresso o stato di un'altra FPGA."""
        if (f, c, chiave) not in valore:
            posto = cassetta[(f, c)]
            cassetta[(f, c)] += 1
            x = metti('XRCV', (f, c), v={'posto': posto}, dove='tmp')
            x.max = II - 1
            valore[(f, c, chiave)] = x
            (voci_ing if chiave[0] == 'i' else voci_stato)[(f, c, chiave[1])] = (posto, x)
        return valore[(f, c, chiave)]

    def lega(chi, campo, f, c, x):
        """il lettore `chi` nel core (f, c) legge l'argomento x nel campo dato."""
        if x[0] == 'k':
            chi.legge[campo] = ('k', x[1])
            kcost[(f, c)].setdefault(x[1], None)
        elif x[0] == 'r' and casa[('reg', x[1])] == f:
            chi.legge[campo] = ('s', x[1])
            lett_stato[(x[1], f, c)].append(chi)
        else:
            if x[0] == 'n':
                p = fai(f, x[1])
                if p.core != (f, c):
                    if (f, c, x) not in valore:
                        s = metti('SEND', p.core, v={}, dove='rete', dest=c)
                        s.legge['a'] = ('t', p)
                        vita[p].append(s)
                        s.h = (c % NX - p.core[1] % NX) % NX + (c // NX - p.core[1] // NX) % NY
                        archi.append((p, s, L, 0))
                        valore[(f, c, x)] = s
                    p = valore[(f, c, x)]
            else:
                p = ricevi(f, c, x)
            chi.legge[campo] = ('t', p)
            vita[p].append(chi)
            archi.append((p, chi, L + (p.h + 1 if p.nome == 'SEND' else 0), 0))

    def fai(f, q):
        if (f, 'n', q) in valore:
            return valore[(f, 'n', q)]
        op, cost, args = cir.nodi[q]
        c = core_mem[cost['mem']] if op == 'LLD' else r.randrange(ncore)
        riporto = {'GETC': 0, 'ADDC': 2, 'SUBB': 2}.get(op)     # il riporto non viaggia con i SEND: stesso core
        if riporto is not None and args[riporto][0] == 'n':
            c = fai(f, args[riporto][1]).core[1]
        if riporto is not None and args[riporto][0] == 'r':     # §2.5: il C di un posto di stato non si legge; vale 0
            args = [('k', 0) if q == riporto else y for q, y in enumerate(args)]
        v = {'base': base_mem[cost['mem']]} if op == 'LLD' else dict(cost)
        x = metti(op, (f, c), v=v, dove='tmp')
        valore[(f, 'n', q)] = x
        for campo, y in zip('abcd', args):
            lega(x, campo, f, c, y)
        if op == 'LLD':
            lld[cost['mem']].append(x)
        return x
    lld, invii = defaultdict(list), {}
    caselle = defaultdict(int)

    def invia(f, c, x, chiave):
        s = metti('XSEND', (f, c), v={'slot': 5 + 3 * caselle[f]}, dove='x')
        caselle[f] += 1
        lega(s, 'a', f, c, x)
        invii[chiave] = s
        return s

    def scrivi(f, c, x, dove):
        o = metti('OR', (f, c), dove=dove)
        lega(o, 'a', f, c, x)
        lega(o, 'b', f, c, x)
        return o
    core_pozzo = {}
    scr_stato, scr_usc, lst = {}, {}, defaultdict(list)
    for t, i, args in pozzi:
        f, c = casa[(t, i)], r.randrange(ncore)
        core_pozzo[(t, i)] = c
        if t == 'reg':
            scr_stato[(i, f, c)] = scrivi(f, c, args[0], ('stato', i))
        elif t == 'usc':
            scr_usc[i] = scrivi(f, c, args[0], ('uscita', i))
            invia(f, c, args[0], ('uscita', i))
        elif t == 'ferma':
            invia(f, c, args[0], ('ferma',))
        else:
            for m, ind, dato, en in cir.scritture:
                if m == i:
                    x = metti('LST', (f, core_mem[m]), v={'base': base_mem[m]}, dove='m')
                    for campo, y in zip('abc', (ind, dato, en)):
                        lega(x, campo, f, core_mem[m], y)
                    lst[m].append(x)
    # copie dello stato dentro la FPGA, e invii alle altre
    for (i, f, c) in list(lett_stato):
        o = core_pozzo[('reg', i)]
        if c != o:
            s = metti('SEND', (f, o), v={}, dove=('stato', i), dest=c)
            s.h = (c % NX - o % NX) % NX + (c // NX - o // NX) % NY
            lega(s, 'a', f, o, cir.next[i])
            scr_stato[(i, f, c)] = s
    for i in sorted({i for (_f, _c, i) in voci_stato}):
        invia(casa[('reg', i)], core_pozzo[('reg', i)], cir.next[i], ('stato', i))
    # `invia` e le copie possono leggere altro stato: qui le letture sono complete
    for (i, f, c) in lett_stato:
        if (i, f, c) not in scr_stato:
            raise NonSta('copia nata tardi')
    # --- vincoli fra Vcycle diversi
    for chiave, w in scr_stato.items():
        d = doppi.setdefault(('s',) + chiave, (not tutti_singoli) and r.random() < 0.5)
        lat = L + (w.h + 1 if w.nome == 'SEND' else 0)
        w.ultimo = not d
        for q in lett_stato.get(chiave, ()):
            archi.append((w, q, lat, 1))                # si legge dopo che il Vcycle prima l'ha scritto
            if q is not w:                              # chi tiene il suo valore legge e riscrive insieme (v2 §2)
                archi.append((q, w, 0, 1 if d else 0))  # si legge prima di riscrivere la stessa copia
    for i, w in scr_usc.items():
        w.ultimo = not doppi.setdefault(('u', i), (not tutti_singoli) and r.random() < 0.5)
    for m, ws in lst.items():
        for a, b in zip(ws, ws[1:]):
            archi.append((a, b, 1, 0))
        for w in ws:
            w.ultimo = True
            for q in lld[m]:
                archi.append((w, q, L, 1))
                archi.append((q, w, 0, 0))
    for (f, c, i), (_posto, x) in voci_stato.items():
        archi.append((invii[('stato', i)], x, L + X, 1))
    invii[('ferma',)].max = voli * II - L - X
    durata = lambda x: L + (x.h + 1 if x.nome == 'SEND' else 0)
    for x in nodi:
        if x.ultimo:
            x.min = (voli - 1) * II
        m = voli * II - durata(x)
        x.max = m if x.max is None else min(m, x.max)
    if sfasa and voli == 2:                             # sparge lo schedule: più istruzioni a cavallo dei due stadi
        for x in nodi:
            if r.random() < 0.15:
                x.min = max(x.min, r.randrange(0, II))
    _schedula(nodi, archi, II, NX, NY, L)
    # --- registri
    alloc = Registri(II, voli, R, Rn, Rnd, Rd)
    nomi_stato, nomi_usc = {}, {}
    for chiave, w in scr_stato.items():
        nomi_stato[chiave] = alloc.fisso(chiave[1:], w.nome == 'SEND', doppi[('s',) + chiave])
    for i, w in scr_usc.items():
        nomi_usc[i] = alloc.fisso(w.core, False, doppi[('u', i)])
    for fc, ks in kcost.items():
        for v in ks:
            ks[v] = alloc.fisso(fc, r.random() < 0.3, False)
    tmp = {}
    for x in sorted(nodi, key=lambda x: x.s):
        if x.dove in ('tmp', 'rete'):
            fc = (x.core[0], x.dest) if x.nome == 'SEND' else x.core
            fine = max([q.s for q in vita[x]] + [x.s + durata(x)])
            tmp[x] = alloc.temporaneo(fc, x.nome == 'SEND', x.s, fine)
    # --- istruzioni
    tab = ISA.leggi_tabella(MV.TABELLA)
    per_core = defaultdict(dict)

    def nome_letto(q, z):
        st = q.s // II
        if z[0] == 'k':
            return kcost[q.core][z[1]][0]
        if z[0] == 's':
            b, d = nomi_stato[(z[1],) + q.core]
            return b | st if d else b
        b, d = tmp[z[1]]
        return b | st if d else b
    for x in nodi:
        st, v = x.s // II, dict(x.v)
        for campo, z in x.legge.items():
            v[campo] = nome_letto(x, z)
        if x.dove in ('tmp', 'rete'):
            b, d = tmp[x]
            v['rd'] = b | st if d else b
        elif isinstance(x.dove, tuple):
            if x.dove[0] == 'stato':
                b, d = nomi_stato[(x.dove[1], x.core[0], x.dest if x.nome == 'SEND' else x.core[1])]
                v['rd'] = b | (1 - st) if d else b
            else:
                b, d = nomi_usc[x.dove[1]]
                v['rd'] = b | st if d else b
        if x.nome == 'SEND':
            v['core'] = x.dest
        if x.nome not in MV.SENZA_U:
            v['u'] = st if voli == 2 else 0
        per_core[x.core][x.s % II] = ISA.codifica(tab, x.nome, **v)
    # --- documento
    attivi = sorted(set(per_core) | {(f, c) for (_i, f, c) in nomi_stato} | set(kcost)
                    | {(x.core[0], x.dest) for x in nodi if x.nome == 'SEND'})
    doc = dict(isa=4, voli=voli, F=F, NX=NX, NY=NY, R=R, Rn=Rn, Rnd=Rnd, W=64, P=4096, L=L, Cp=64, X=X,
               Q=r.choice([1, 1, 2, 4]), vcpl=II, core=[], lotti=[], registri={}, uscite={}, memorie={}, ingressi={})
    init, cas0 = defaultdict(list), defaultdict(list)
    for (i, f, c), (b, _d) in nomi_stato.items():
        init[(f, c)].append([b, cir.iniziali[i]])
    for fc, ks in kcost.items():
        init[fc] += [[b[0], v] for v, b in ks.items()]
    for (f, c, i), (posto, _x) in voci_stato.items():
        cas0[(f, c)].append([posto, cir.iniziali[i]])
    istr = {}
    for fc in attivi:
        doc['core'].append(dict(fpga=fc[0], core=fc[1], Rd=Rd[fc], init=init[fc], tabella=cir.tab, cassetta=cas0[fc]))
        parole, t = [], 0
        for q in sorted(per_core[fc]):
            if q > t:
                parole.append(ISA.codifica(tab, 'NOP', n=q - t))
            parole.append(per_core[fc][q])
            t = q + 1
        istr[fc] = parole
    for i in range(cir.nreg):
        f, c = casa[('reg', i)], core_pozzo[('reg', i)]
        doc['registri'][f'r{i}'] = dict(
            w=16, padrone=[[f, c, nomi_stato[(i, f, c)][0]]],
            copie=[[[g, d, b]] for (q, g, d), (b, _z) in nomi_stato.items() if q == i and (g, d) != (f, c)])
    for i in range(len(cir.usc)):
        doc['uscite'][f'u{i}'] = dict(w=16, parole=[list(scr_usc[i].core) + [nomi_usc[i][0]]])
    for m in range(cir.nmem):
        doc['memorie'][f'm{m}'] = dict(fpga=casa[('mem', m)], core=core_mem[m], base=base_mem[m], w=16,
                                       parole_per_voce=1, profondita=cir.prof)
    doc['ingressi'] = {f'i{i}': dict(w=16) for i in range(cir.ninp)}
    doc['condizioni'] = ['ferma']
    doc['derivati'] = [dict(registro=f'r{i}', memoria=f'm{m}', tabella=cir.tab, **_cono(cir, ind))
                       for i, m, ind in getattr(cir, 'derivati', ())]
    doc['loadable'] = list(doc['memorie'])              # ogni lettura anticipata è in `derivati`: le memorie si possono riscrivere

    def taglia(voci):                                   # più lotti fra le stesse due FPGA: valori pronti presto
        r.shuffle(voci)
        n = r.randint(1, 3)
        return [z for z in (voci[k::n] for k in range(n)) if z]
    for g in range(F):
        per = defaultdict(lambda: ([], []))
        for (f, c, i), (posto, x) in voci_ing.items():
            if f == g:
                per[i][0].append([c, posto])
                per[i][1].append(x.s)
        for voci in taglia([(dict(ingresso=[f'i{i}', 0], posti=a), min(b)) for i, (a, b) in per.items()]):
            doc['lotti'].append(dict(tipo='ingresso', da='host', a=g, scadenza=min(b for _a, b in voci),
                                     voci=[a for a, _b in voci]))
        for f in range(F):
            per = defaultdict(lambda: ([], []))
            for (h, c, i), (posto, x) in voci_stato.items():
                if h == g and casa[('reg', i)] == f:
                    per[i][0].append([c, posto])
                    per[i][1].append(x.s)
            for voci in taglia([(dict(casella=invii[('stato', i)].v['slot'], stato=[f'r{i}', 0], posti=a), min(b))
                                for i, (a, b) in per.items()]):
                sl = {z['casella'] for z, _b in voci}
                fine = max(x.s for x in invii.values() if x.core[0] == f and x.v['slot'] in sl) + L + X
                sc = min(b for _a, b in voci)
                if fine > II + sc:
                    raise NonSta('lotto più tardi della sua scadenza')
                doc['lotti'].append(dict(tipo='stato', da=f, a=g, scadenza=sc, voci=[z for z, _b in voci]))
    for g in [*range(F), 'host']:
        doc['lotti'].append(dict(tipo='fermata', da=invii[('ferma',)].core[0], a=g,
                                 voci=[dict(casella=invii[('ferma',)].v['slot'])]))
    for i in range(len(cir.usc)):
        x = invii[('uscita', i)]
        doc['lotti'].append(dict(tipo='uscita', da=x.core[0], a='host',
                                 voci=[dict(casella=x.v['slot'], uscita=[f'u{i}', 0])]))
    doc['statistiche'] = dict(istruzioni=len(nodi), stadio1=sum(x.s >= II for x in nodi), II=II,
                              durata=max(x.s + durata(x) for x in nodi),
                              doppi=sum(d for _b, d in tmp.values()), lotti=len(doc['lotti']),
                              due_lati=len({x.s // II for x in nodi}))
    return doc, istr


def _cono(cir, x):
    """l'espressione di x da sola, con i registri per nome: quello che serve all'host per rifare un derivato."""
    nodi, posto = [], {}

    def va(y):
        if y[0] != 'n':
            return ('r', f'r{y[1]}') if y[0] == 'r' else y
        if y[1] not in posto:
            op, cost, args = cir.nodi[y[1]]
            nodi.append((op, cost, [va(z) for z in args]))
            posto[y[1]] = len(nodi) - 1
        return ('n', posto[y[1]])
    return dict(indirizzo=va(x), nodi=nodi)


def _schedula(nodi, archi, II, NX, NY, L):
    """a lista, con le risorse modulo II; se un vincolo fra Vcycle non torna, sposta avanti chi legge e rifà."""
    dentro = [(a, b, w) for a, b, w, d in archi if d == 0]
    indietro = [(a, b, w) for a, b, w, d in archi if d == 1]
    for x in nodi:
        x.succ, x.pred = [], 0
    for a, b, w in dentro:
        a.succ.append((b, w))
        b.pred += 1
    minimo = {x.n: x.min for x in nodi}
    for _ in range(40):
        manca = {x.n: x.pred for x in nodi}
        primo = dict(minimo)
        pronti = [x for x in nodi if x.pred == 0]
        core, coll, arr, fatti = set(), set(), set(), 0
        while pronti:
            x = min(pronti, key=lambda x: (primo[x.n], x.n))
            pronti.remove(x)
            for s in range(primo[x.n], primo[x.n] + II):
                if s > x.max:
                    raise NonSta('oltre il massimo')
                if (x.core, s % II) in core:
                    continue
                if x.nome == 'SEND':
                    f, c = x.core
                    a, b, q, usa = c % NX, c // NX, s + L, []
                    while a != x.dest % NX:
                        usa.append((f, 'x', a, b, q % II))
                        a, q = (a + 1) % NX, q + 1
                    while b != x.dest // NX:
                        usa.append((f, 'y', a, b, q % II))
                        b, q = (b + 1) % NY, q + 1
                    if len(set(usa)) < len(usa) or coll & set(usa) or (f, x.dest, q % II) in arr:
                        continue
                    coll |= set(usa)
                    arr.add((f, x.dest, q % II))
                x.s = s
                core.add((x.core, s % II))
                break
            else:
                raise NonSta('nessun ciclo libero')
            fatti += 1
            for b, w in x.succ:
                primo[b.n] = max(primo[b.n], x.s + w)
                manca[b.n] -= 1
                if manca[b.n] == 0:
                    pronti.append(b)
        if fatti < len(nodi):
            raise NonSta('ciclo di dipendenze')
        rotti = [(b, a.s + w - II) for a, b, w in indietro if b.s < a.s + w - II]
        if not rotti:
            return
        for b, s in rotti:
            minimo[b.n] = max(minimo[b.n], s)
    raise NonSta('vincoli fra Vcycle')


class Registri:
    """Posti fissi (stato, uscite, costanti) e temporanei. Un temporaneo che vive più di II cicli vuole la zona doppia
    (§2.3); gli altri si dividono un registro singolo finché le loro vite, modulo II, non si toccano."""

    def __init__(self, II, voli, R, Rn, Rnd, Rd):
        self.II, self.rete, self.R, self.Rnd, self.Rd = II, R - Rn, R, Rnd, Rd
        self.pros = defaultdict(int)
        self.usati = defaultdict(list)                  # (fc, parte, doppio) -> [(registro, cicli occupati)]

    def fisso(self, fc, rete, doppio):
        z = ('n' if rete else 'p', bool(doppio))
        meta = self.rete + self.Rnd if rete else self.Rd[fc]    # dove finisce la zona doppia
        da, a = ((self.rete if rete else 0), meta) if doppio else (meta, self.R if rete else self.rete)
        b = da + self.pros[(fc, z)] * (2 if doppio else 1)
        self.pros[(fc, z)] += 1
        if b >= a:
            raise NonSta('registri finiti')
        return b, bool(doppio)

    def temporaneo(self, fc, rete, s, fine):
        # occupato dal ciclo dopo l'emissione all'ultima lettura (o all'arrivo), estremi compresi
        doppio = fine - s > self.II
        giro = self.II * (2 if doppio else 1)
        if fine - s > giro:
            raise NonSta('vita più lunga di due Vcycle')
        cicli = {q % giro for q in range(s, fine)}
        z = ('n' if rete else 'p', doppio)
        for b, occ in self.usati[(fc, z)]:
            if not occ & cicli:
                occ |= cicli
                return b, doppio
        b, _d = self.fisso(fc, rete, doppio)
        self.usati[(fc, z)].append((b, set(cicli)))
        return b, doppio
