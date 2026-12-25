"""Circuiti a caso con catene di riporto vere, e un piccolo compilatore verso l'ISA 5 (un Vcycle alla volta, con la corsia).

Serve solo a provare l'interprete: non è il compilatore della corsia (C2) e non dice niente sulla velocità dei chip veri. L'interprete RTL
(`Interprete`) e le letture anticipate (`anticipa`) sono quelli di `isa-v4/genera_v4.py`, usati da fuori.
"""
import os
import random
import sys
from collections import defaultdict

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import modello_v5 as V5  # noqa: E402
import genera_v4 as G4  # noqa: E402

K, ISA = V5.K, V5.ISA
Interprete, anticipa, NonSta = G4.Interprete, G4.anticipa, G4.NonSta
RIPORTO = {'GETC': 0, 'ADDC': 2, 'SUBB': 2}                     # argomento di cui si legge il riporto


class Circuito(G4.Circuito):
    """un circuito di `genera_v4` a cui si aggiungono catene ADD/ADDC e SUB/SUBB lunghe da 2 a 5 parole; qualcuna finisce in GETC"""

    def __init__(self, seme, memorie=True, catene=None):
        super().__init__(seme)
        r = self.rnd
        if not memorie:                                         # P4: un indirizzo rotto non c'entra con la corsia
            fuori = {i for i, x in enumerate(self.nodi) if x[0] == 'LLD'}
            self.nodi = [('OR', {}, [x[2][0]] * 2) if i in fuori else x for i, x in enumerate(self.nodi)]
            self.nmem, self.scritture = 0, []

        def arg():
            return r.choice([('r', r.randrange(self.nreg)), ('i', r.randrange(self.ninp)), ('n', r.randrange(len(self.nodi))),
                             ('k', r.choice([0xFFFF, 1, 0, r.getrandbits(16)]))])
        for _ in range((12 if seme % 4 == 3 else r.randint(1, 3)) if catene is None else catene):      # uno su quattro è fitto
            primo, poi, prima, esce = *r.choice([('ADD', 'ADDC'), ('SUB', 'SUBB')]), None, []
            for _q in range(r.randint(2, 5)):
                self.nodi.append((poi, {}, [arg(), arg(), prima]) if prima else (primo, {}, [arg(), arg()]))
                prima = ('n', len(self.nodi) - 1)
                esce.append(prima)
            if r.random() < 0.5:
                self.nodi.append(('GETC', {}, [prima]))
                esce.append(('n', len(self.nodi) - 1))
            for x in esce:                                      # ogni parola della catena si vede da qualche parte
                y = r.randrange(self.nreg)
                self.nodi.append(('XOR', {}, [self.next[y], x]))
                self.next[y] = ('n', len(self.nodi) - 1)


class Op:
    """un'istruzione da mettere. dove: (FPGA, core o 'V', posto della corsia o None)"""
    __slots__ = ('nome', 'v', 'dove', 'succ', 'pred', 'primo', 't', 'n')

    def __init__(self, nome, dove, v):
        self.nome, self.dove, self.v, self.succ, self.pred, self.primo, self.t = nome, dove, v, [], 0, 0, None


class Registri:
    """registri nuovi, mai riusati, presi a caso in tutto il banco: così si arriva anche al 4.095"""

    def __init__(self, r):
        self.r, self.liberi = r, {}

    def prendi(self, f, c, zona):
        """zona: numero di banco nella corsia; 'calcoli' o 'rete' in un core normale"""
        da, a = {'calcoli': (0, 1792), 'rete': (1792, 2048)}.get(zona) or (zona * 256, zona * 256 + 256)
        if (f, c, zona) not in self.liberi:
            self.liberi[(f, c, zona)] = self.r.sample(range(da, a), a - da)
        if not self.liberi[(f, c, zona)]:
            raise NonSta('registri finiti')
        return self.liberi[(f, c, zona)].pop()


def compila(cir, seme, voli=1, F=None, NX=None, NY=None, L=None, Lf=None, Sc=None, X=None, quota=None, corsie=None, compatto=False):
    """(doc, (istruzioni, byte di fnxc.bin)). `quota`: parte delle operazioni che va nella corsia; `corsie`: le FPGA che l'hanno"""
    assert voli == 1
    r = random.Random(seme)
    F, NX, NY = F or r.choice([1, 2, 2, 3]), NX or r.randint(1, 4), NY or r.randint(1, 3)
    L = L or r.choice([3, 5, 8, 14])
    Lf, Sc, X = Lf or r.randint(2, min(6, L - 1)), Sc or r.randint(1, 6), X or r.randint(1, 30)
    quota = r.choice([0.2, 0.5, 0.8]) if quota is None else quota
    ncore, base = NX * NY, NX * NY
    corsie = {f for f in range(F) if r.random() < 0.85} if corsie is None else set(corsie) & set(range(F))
    reg, ops, init, caselle = Registri(r), [], defaultdict(list), defaultdict(int)
    letti = defaultdict(list)                                   # posto di stato -> [chi legge S(k)]
    quando = lambda o: L if o.dove[1] != 'V' else Lf            # latenza
    ritardo = {}                                                # SEND -> cicli dall'emissione alla prima lettura

    def salti(a, b):
        return (b % NX - a % NX) % NX + (b // NX - a // NX) % NY

    def metti(nome, dove, legge=(), rd=None, **cost):
        """legge: {campo: (registro, chi lo scrive o None, posto di stato o None)}"""
        o = Op(nome, dove, dict(cost, **{x: y[0] for x, y in dict(legge).items()}))
        if rd is not None:
            o.v['rd'] = rd
        o.n = len(ops)
        ops.append(o)
        for _r, chi, stato in dict(legge).values():
            if chi:
                chi.succ.append((o, ritardo.get(chi, quando(chi))))
                o.pred += 1
            if stato:
                letti[stato].append(o)
        return o

    def luogo(f, corsia):
        """dove si esegue: la corsia (un posto a caso) o un core normale a caso"""
        return (f, 'V', r.randrange(8)) if corsia and f in corsie else (f, r.randrange(ncore), None)

    def nuovo(dove):
        f, c, s = dove
        return reg.prendi(f, c, 'calcoli' if c != 'V' else 8 + s)

    def manda(da, a, legge, rd=None):
        """SEND dal core `da` al core `a` della stessa FPGA; rende il registro di arrivo e l'istruzione"""
        f = da[0]
        if rd is None:
            rd = reg.prendi(f, a, r.randrange(8) if a == 'V' else 'rete')
        o = metti('SEND', da, {'a': legge}, rd, core=base if a == 'V' else a)
        ritardo[o] = quando(o) + (Sc if 'V' in (da[1], a) else salti(da[1], a)) + 1
        return rd, o
    # ---- dove nasce ogni cosa
    con_mem = [False] * len(cir.nodi)
    for q, (op, _c, args) in enumerate(cir.nodi):
        con_mem[q] = op == 'LLD' or any(x[0] == 'n' and con_mem[x[1]] for x in args)
    fm, core_mem = r.randrange(F), [r.randrange(ncore) for _ in range(cir.nmem)]
    base_mem = [3 + m * cir.prof for m in range(cir.nmem)]
    casa = lambda x: fm if x[0] == 'n' and con_mem[x[1]] else r.randrange(F)       # chi legge le memorie sta nella loro FPGA
    casa_reg = [casa(x) for x in cir.next]
    padrone = [luogo(f, r.random() < quota) for f in casa_reg]
    posto_reg = {}                                              # (registro RTL, FPGA, core o 'V') -> registro
    for i, d in enumerate(padrone):
        posto_reg[(i, *d[:2])] = nuovo(d)
    valori, gruppi, catena = {}, {}, {}

    def somma(x):
        return x[0] == 'n' and cir.nodi[x[1]][0] in V5.SOMME

    def dove_nodo(f, q):
        """una catena di riporto sta tutta insieme (K10): decide il suo primo nodo"""
        op, cost, args = cir.nodi[q]
        if op in RIPORTO and somma(args[RIPORTO[op]]):
            d = dove_nodo(f, args[RIPORTO[op]][1])
            return (f, 'V', r.randrange(8)) if d[1] == 'V' else d
        if (f, q) not in gruppi:
            gruppi[(f, q)] = (f, core_mem[cost['mem']], None) if op == 'LLD' else luogo(f, r.random() < quota)
        return gruppi[(f, q)]

    def nodo(f, q):
        if (f, 'n', q) not in valori:
            op, cost, args = cir.nodi[q]
            if op in RIPORTO and not somma(args[RIPORTO[op]]):  # il riporto di chi non è una somma vale 0, e K10 vieta di leggerlo
                op, cost, args = {'GETC': ('SET', {'v': 0}, []), 'ADDC': ('ADD', {}, args[:2]), 'SUBB': ('SUB', {}, args[:2])}[op]
            d = dove_nodo(f, q)
            legge = {x: prendi(d, y, riporto=op in RIPORTO and RIPORTO[op] == i) for i, (x, y) in enumerate(zip('abcd', args))}
            cost = {'base': base_mem[cost['mem']]} if op == 'LLD' else cost
            rd = nuovo(d)
            valori[(f, 'n', q)] = (d, rd, metti(op, d, legge, rd, **cost))
            if op == 'LLD':
                lld[q_mem(q)].append(valori[(f, 'n', q)][2])
        return valori[(f, 'n', q)]
    lld, q_mem, cassetta, voci_ing, voci_stato = defaultdict(list), (lambda q: cir.nodi[q][1]['mem']), defaultdict(int), {}, {}

    def prendi(d, x, riporto=False):
        """l'argomento x come lo legge chi sta in `d`: (registro, chi lo scrive, posto di stato)"""
        f, c, _s = d
        if x[0] == 'k':
            if (f, c, x) not in valori:
                rd = reg.prendi(f, c, r.randrange(16) if c == 'V' else 'calcoli')
                init[(f, c)].append([rd, x[1]])
                valori[(f, c, x)] = (rd, None, None)
            return valori[(f, c, x)]
        if x[0] == 'r' and casa_reg[x[1]] == f:
            if (x[1], f, c) not in posto_reg:                   # una copia: la scrive chi scrive il padrone
                posto_reg[(x[1], f, c)] = reg.prendi(f, c, r.randrange(8) if c == 'V' else 'rete')
            return posto_reg[(x[1], f, c)], None, (x[1], f, c)
        if x[0] == 'n':
            da, rd, o = nodo(f, x[1])
        else:                                                   # ingresso o stato di un'altra FPGA: XRCV in un core normale
            if (f, x) not in valori:
                e = (f, r.randrange(ncore), None)
                posto = cassetta[e]
                cassetta[e] += 1
                rd = nuovo(e)
                valori[(f, x)] = (e, rd, metti('XRCV', e, rd=rd, posto=posto))
                (voci_ing if x[0] == 'i' else voci_stato)[(f, x[1])] = (e[1], posto, valori[(f, x)][2])
            da, rd, o = valori[(f, x)]
        if da[1] == c:
            return rd, o, None
        assert not riporto
        if (f, c, x) not in valori:
            valori[(f, c, x)] = (*manda(da, c, (rd, o, None)), None)
        return valori[(f, c, x)]

    def fermo(d, x):
        """x in un registro di `d` che non è uno stato: chi riscrive lo stato non lo aspetta in cerchio"""
        y = prendi(d, x)
        if y[2]:
            rd = nuovo(d)
            y = (rd, metti('OR', d, {'a': y, 'b': y}, rd), None)
        return y

    def invia(d, y):
        o = metti('XSEND', d, {'a': y}, slot=5 + 3 * caselle[d[0]])
        caselle[d[0]] += 1
        return o
    # ---- pozzi
    usc, inv_usc, stato_da = [], [], {}
    for x in cir.usc:
        d = luogo(casa(x), r.random() < quota)
        y = fermo(d, x)
        rd = nuovo(d)
        metti('OR', d, {'a': y, 'b': y}, rd)
        usc.append((d, rd))
        inv_usc.append(invia(d, y))
    d = luogo(casa(cir.ferma), r.random() < quota)
    ferma = invia(d, prendi(d, cir.ferma))
    lst = defaultdict(list)
    for m, ind, dato, en in cir.scritture:
        d = (fm, core_mem[m], None)
        lst[m].append(metti('LST', d, {x: prendi(d, y) for x, y in zip('abc', (ind, dato, en))}, base=base_mem[m]))
    for i, d in enumerate(padrone):
        stato_da[i] = fermo(d, cir.next[i])
    for i in sorted({i for _f, i in voci_stato}):               # stato che serve ad altre FPGA
        stato_da[(i, 'x')] = invia(padrone[i], stato_da[i])
    scrive = {}
    for (i, f, c), rd in sorted(posto_reg.items(), key=str):
        scrive[(i, f, c)] = metti('OR', padrone[i], {'a': stato_da[i], 'b': stato_da[i]}, rd) if c == padrone[i][1] else \
            manda(padrone[i], c, stato_da[i], rd)[1]

    def prima(a, b, w):
        a.succ.append((b, w))
        b.pred += 1
    for posto, chi in letti.items():
        for o in chi:
            prima(o, scrive[posto], 0)                          # S(k) si legge al più tardi nel ciclo in cui parte chi lo riscrive
    for m, ws in lst.items():
        for a, b in zip(ws, ws[1:]):
            prima(a, b, 1)
        for o in lld[m]:
            prima(o, ws[0], 1)
    _calendario(ops, r, NX, NY, L, Lf, Sc, base, 0 if compatto else 0.1)
    riusati = 0
    if seme % 2:                                                # metà dei circuiti riscrive i registri appena si liberano, come farà il compilatore
        riusati = _riusa(ops, lambda o: o.t + ritardo.get(o, quando(o)), base, {(f, c, rd) for (_i, f, c), rd in posto_reg.items()} |
                         {(*k, rd) for k, x in init.items() for rd, _v in x} | {(*d[:2], rd) for d, rd in usc})
    # ---- istruzioni
    normali, veloci = defaultdict(dict), defaultdict(dict)
    for o in ops:
        f, c, s = o.dove
        if o.nome not in V5.MV.SENZA_U or o.nome == 'LUT' and c == 'V':
            o.v['u'] = 0
        if c == 'V':
            veloci[(f, s)][o.t] = K.codifica(V5.TAB, o.nome, **o.v)
        else:
            normali[(f, c)][o.t] = ISA.codifica(V5.TAB4, o.nome, **o.v)

    def fila(per_ciclo, nop):
        out, t = [], 0
        for q in sorted(per_ciclo):
            out += [nop(q - t)] if q > t else []
            out.append(per_ciclo[q])
            t = q + 1
        return out
    attivi = sorted(set(normali) | {k for k in init if k[1] != 'V'} | {(f, c) for _i, f, c in posto_reg if c != 'V'}
                    | {(o.dove[0], o.v['core']) for o in ops if o.nome == 'SEND' and o.v['core'] != base})
    istruzioni = {k: fila(normali[k], lambda n: ISA.codifica(V5.TAB4, 'NOP', n=n)) for k in attivi}
    for (i, f, c), rd in posto_reg.items():
        init[(f, c)].append([rd, cir.iniziali[i]])
    voci, dati, impronta = K.scrivi_corsie([dict(fpga=f, init=init[(f, 'V')], tabella=cir.tab, posti=[
        fila(veloci[(f, s)], lambda n: K.codifica(V5.TAB, 'NOP', n=n)) for s in range(8)]) for f in sorted(corsie)])
    # ---- documento: VCPL è il più corto che regge effetti, lotti e fermata
    n = lambda c: base if c == 'V' else c
    lotti = []

    def taglia(voci):
        r.shuffle(voci)
        k = r.randint(1, 3)
        return [z for z in (voci[q::k] for q in range(k)) if z]
    vcpl = max([o.t + ritardo.get(o, quando(o)) for o in ops] + [ferma.t + L + X, L, 1])
    for g in range(F):
        for ll in taglia([(dict(ingresso=[f'i{i}', 0], posti=[[c, q]]), o.t) for (f, i), (c, q, o) in voci_ing.items() if f == g]):
            lotti.append(dict(tipo='ingresso', da='host', a=g, scadenza=min(t for _z, t in ll), voci=[z for z, _t in ll]))
        for f in range(F):
            for ll in taglia([(dict(casella=stato_da[(i, 'x')].v['slot'], stato=[f'r{i}', 0], posti=[[c, q]]), o.t, stato_da[(i, 'x')].t)
                              for (h, i), (c, q, o) in voci_stato.items() if h == g and casa_reg[i] == f]):
                scad = min(x[1] for x in ll)
                vcpl = max(vcpl, max(x[2] for x in ll) + L + X - scad)
                lotti.append(dict(tipo='stato', da=f, a=g, scadenza=scad, voci=[x[0] for x in ll]))
    for g in [*range(F), 'host']:
        lotti.append(dict(tipo='fermata', da=ferma.dove[0], a=g, voci=[dict(casella=ferma.v['slot'])]))
    for i, o in enumerate(inv_usc):
        lotti.append(dict(tipo='uscita', da=o.dove[0], a='host', voci=[dict(casella=o.v['slot'], uscita=[f'u{i}', 0])]))
    doc = dict(isa=5, voli=1, F=F, NX=NX, NY=NY, R=2048, Rn=256, Rnd=0, W=64, P=4096, L=L, Lf=Lf, Sc=Sc, Pc=4096, Cp=64, X=X, Q=r.choice([1, 1, 2, 4]),
               vcpl=vcpl + r.choice([0, 0, 1, 7]), corsie=voci, corsia_sha256=impronta, lotti=lotti, condizioni=['ferma'],
               core=[dict(fpga=f, core=c, Rd=0, init=init[(f, c)], tabella=cir.tab,
                          cassetta=[[q, cir.iniziali[i]] for (h, i), (e, q, _o) in voci_stato.items() if (h, e) == (f, c)]) for f, c in attivi],
               registri={f'r{i}': dict(w=16, padrone=[[f, n(c), posto_reg[(i, f, c)]]],
                                       copie=[[[g, n(e), rd]] for (j, g, e), rd in posto_reg.items() if j == i and (g, e) != (f, c)])
                         for i, (f, c, _s) in enumerate(padrone)},
               uscite={f'u{i}': dict(w=16, parole=[[d[0], n(d[1]), rd]]) for i, (d, rd) in enumerate(usc)},
               memorie={f'm{m}': dict(fpga=fm, core=core_mem[m], base=base_mem[m], w=16, parole_per_voce=1, profondita=cir.prof)
                        for m in range(cir.nmem)},
               ingressi={f'i{i}': dict(w=16) for i in range(cir.ninp)},
               derivati=[dict(registro=f'r{i}', memoria=f'm{m}', tabella=cir.tab, **G4._cono(cir, ind)) for i, m, ind in getattr(cir, 'derivati', ())])
    doc['loadable'] = list(doc['memorie'])                      # come in `genera_v4.py`
    in_corsia = [o for o in ops if o.dove[1] == 'V']
    doc['statistiche'] = dict(
        istruzioni=len(ops), due_lati=1, doppi=0, corsia=len(in_corsia), corsie=len(corsie), riusati=riusati,
        riporti_corsia=sum(o.nome in RIPORTO for o in in_corsia), riporti_core=sum(o.nome in RIPORTO for o in ops) - sum(o.nome in RIPORTO for o in in_corsia),
        xsend_corsia=sum(o.nome == 'XSEND' for o in in_corsia), stato_corsia=sum(c == 'V' for _i, _f, c in posto_reg),
        verso=sum(o.nome == 'SEND' and o.v['core'] == base for o in ops), dalla=sum(o.nome == 'SEND' for o in in_corsia))
    return doc, (istruzioni, dati)


def _riusa(ops, visibile, base, fissi):
    """cambia nome ai temporanei perché un registro si riscriva appena si può: nel ciclo dell'ultima lettura, o quando l'ultima scrittura è arrivata.
    Restano nel loro banco (porte e copie di lettura non cambiano). `fissi`: stato, costanti e uscite. Rende quanti sono riusati"""
    letture, zone, riusati = defaultdict(list), defaultdict(list), 0
    for o in ops:
        for x in 'abcd':
            if x in o.v:
                letture[(*o.dove[:2], o.v[x])].append((o, x))
    for o in ops:
        if 'rd' in o.v:
            c = o.dove[1] if o.nome != 'SEND' else 'V' if o.v['core'] == base else o.v['core']
            y = (o.dove[0], c, o.v['rd'])
            if y not in fissi:
                zone[(*y[:2], y[2] // 256 if c == 'V' else y[2] >= 1792)].append((o.t, max([visibile(o)] + [a.t for a, _x in letture[y]]), o.n, y))
    for lista in zone.values():
        liberi = []                                             # (da quando, registro)
        for t, fine, n, y in sorted(lista):
            rd = y[2]
            if liberi and min(liberi)[0] <= t:
                libero = min(liberi)
                liberi.remove(libero)
                rd, riusati = libero[1], riusati + 1
            ops[n].v['rd'] = rd
            for a, x in letture[y]:
                a.v[x] = rd
            liberi.append((fine, rd))
    return riusati


def _calendario(ops, r, NX, NY, L, Lf, Sc, base, sparge):
    """a lista: ogni istruzione nel primo ciclo che va bene per posti, banchi, porte, fili e arrivi"""
    import heapq
    emette, campi, xsend, fili = set(), {}, set(), set()
    pronti, fatti = [(0, o.n) for o in ops if o.pred == 0], 0
    heapq.heapify(pronti)
    while pronti:
        t, n = heapq.heappop(pronti)
        o = ops[n]
        f, c, s = o.dove
        t += r.randrange(12) if r.random() < sparge else 0
        while True:
            usa, banchi = set(), {}
            if c == 'V':
                banchi = {(f, t, o.v[x] // 256, x): o.v[x] for x in 'abcd' if x in o.v}
            if o.nome == 'SEND':
                d = o.v['core']
                if d == base:
                    usa = {(f, 'porta', o.v['rd'] // 256, t + L + Sc)}
                elif c == 'V':
                    usa = {(f, 'arrivo', d, t + Lf + Sc)}
                else:
                    x, y, q = c % NX, c // NX, t + L
                    while x != d % NX:
                        usa.add((f, 'x', x, y, q))
                        x, q = (x + 1) % NX, q + 1
                    while y != d // NX:
                        usa.add((f, 'y', x, y, q))
                        y, q = (y + 1) % NY, q + 1
                    usa.add((f, 'arrivo', d, q))
            if ((o.dove, t) not in emette and not usa & fili and all(campi.get(k, z) == z for k, z in banchi.items())
                    and not (o.nome == 'XSEND' and c == 'V' and (f, t) in xsend)):
                break
            t += 1
        o.t = t
        emette.add((o.dove, t))
        fili |= usa
        campi.update(banchi)
        if o.nome == 'XSEND' and c == 'V':
            xsend.add((f, t))
        fatti += 1
        for b, w in o.succ:
            b.primo = max(b.primo, t + w)
            b.pred -= 1
            if not b.pred:
                heapq.heappush(pronti, (b.primo, b.n))
    if fatti < len(ops):
        raise NonSta('ciclo di dipendenze')
