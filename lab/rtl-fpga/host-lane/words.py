"""Proof 1 of docs/rtl-fpga/host-lane/PIANO.md: the loader in C against the Python one (`lane-circuit/loader5.py`), programs with the lane.

  good      programs of `genera_v5`, `dense5` and of the compiler for several FPGAs, 1-8 FPGAs, a lane on all, some or none of them, and programs of isa 4 on
            a machine with the lane: the words written are the same, each one once; same warnings
  sizes     the same on machines with another register 21, and with one of the other sizes changed
  limits    the queue of XSENDs as short as the program allows, and half of it; X, the period and each deadline at the limit and one cycle over
  rules     programs with one of the rules K1-K13 of CORSIA-v4 §9 broken on purpose, by name
  broken    one or two things changed at random, in the document, in the instructions of a core or in those of the lane: accepted and refused together
  machine   programs one after the other with the same library (with the lane, without, with); the third file that is missing or short; FPGAs with
            different lanes; every request of memory refused, one at a time
Every rule K must have refused something, and both loaders say the same kind of thing (wrong, or right but not for this machine).

Usage: python3 words.py [--programs 800] [--compiled 160] [--broken 4000] [--first 0] [--only KIND ...] [--processes 4]"""
import argparse
import collections
import concurrent.futures
import copy
import ctypes as C
import json
import multiprocessing
import os
import random
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import programs5 as Q  # noqa: E402
from programs5 import K, V5, loader  # noqa: E402

lib, L = loader.lib, loader.L
OUTSIDE = [('Lf', 1), ('Lf', -1), ('Sc', 1), ('Pc', -1), ('Pc', 1), ('none', 0)]
OTHERS = [('XF', 8), ('XF', 2), ('NRAC', 9), ('CN', 1), ('CN', 8), ('DT', 12), ('P', 5), ('W', -1), ('L', 1), ('NX', 1), ('NLOT', 4), ('CP', 4), ('SENZA_MEM', 1)]


# ---------------------------------------------------------------------------------------------- breaking the lane
def listing(words):
    """[(name, fields)] of a slot"""
    return [K.decodifica(V5.TAB, w) for w in words]


def coded(some):
    return [K.codifica(V5.TAB, n, **v) for n, v in some]


def change_lane(some, r):
    """one thing in the words of the lanes, at random"""
    full = [p for c in some for p in c['posti'] if p]
    if not full:
        return
    w = r.choice(full)
    i, how = r.randrange(len(w)), r.random()
    if how < .15:
        w[i] ^= 1 << r.randrange(72)
    elif how < .2:
        w[i] ^= 1 << r.randrange(72, 128)
    elif how < .3:
        w.insert(i, w[r.randrange(len(w))])
    elif how < .4:
        del w[i]
    elif how < .5:
        k = r.randrange(len(w))
        w[i], w[k] = w[k], w[i]
    else:
        try:
            name, v = K.decodifica(V5.TAB, w[i])
            k = r.choice(sorted(v))
            v[k] = r.choice([v[k] + 1, v[k] - 1, v[k] ^ 1, v[k] ^ 256, 0, 1, 1791, 1792, 2047, 2048, 4095, r.randrange(4096)])
            w[i] = K.codifica(V5.TAB, name, **v)
        except K.Errore:
            w[i] ^= 1 << r.randrange(72)


def timed(words):
    """[(cycle, name, fields)] without the NOPs, and back"""
    return K.srotola(listing(words))[0]


def untimed(some, code=coded, u=dict(u=0)):
    out, t = [], 0
    for at, n, v in sorted(some, key=lambda x: x[0]):
        if at > t:
            out.append(('NOP', dict(n=at - t, **u)))
        out.append((n, v))
        t = at + 1
    return code(out)


def rules(doc, words, data, r):
    """(what, document, instructions, bytes): one rule broken in each. A program that has no place for a fault is left out"""
    some = Q.lanes(doc, data)
    base, end = doc['NX'] * doc['NY'], doc['vcpl']

    def fields(what, **k):
        return what, dict(doc, **k), words, data

    def lane(what, f):
        new = copy.deepcopy(some)
        c = r.choice([c for c in new if any(c['posti'])] or [None])
        if c is None:
            return None
        at = [timed(p) for p in c['posti']]
        try:
            if f(c, at) is False:
                return None
            c['posti'] = [untimed(x) for x in at]
        except (K.Errore, IndexError):                          # it cannot even be written in a word
            return None
        return (what, Q.with_lanes(doc, new)[0], words, Q.with_lanes(doc, new)[1])

    def raw(what, f):
        new = copy.deepcopy(some)
        full = [(c, s) for c in new for s in range(8) if c['posti'][s]]
        if not full:
            return None
        f(*r.choice(full))
        d, b = Q.with_lanes(doc, new)
        return what, d, words, b
    yield from (fields('K1 Lf = L', Lf=doc['L']), fields('K1 Lf = 1', Lf=1), fields('K1 Sc = 0', Sc=0), fields('K1 Sc = 256', Sc=256), fields('K1 Pc = 4097', Pc=4097),
                fields('K1 Pc = -1', Pc=-1), fields('K1 Rnd = 2', Rnd=2), fields('K1 voli = 2', voli=2), fields('K1 isa = 6', isa=6), fields('K1 isa = 106', isa=106),
                fields('K1 2,048 cores', NX=2048, NY=1), fields('K1 Lf is missing', Lf=None),
                fields('K1 Rd = 2', core=[dict(k, Rd=2 * (i == 0)) for i, k in enumerate(doc['core'])]))
    for n in ('Lf', 'Sc', 'Pc', 'corsie', 'corsia_sha256'):
        yield f'K13 no {n}', {k: x for k, x in doc.items() if k != n}, words, data
    yield fields('K13 a number that is not an integer', altro=dict(a=[1, 7.5]))
    yield fields('K13 a logical value', altro=[True])
    yield fields('K13 another logical value', altro=[False])
    yield fields('K13 another file', corsia_sha256='0' * 64)
    yield 'K13 a file of another length', dict(doc, corsia_sha256=Q.hashlib.sha256(data + b'\0' * 8).hexdigest()), words, data + b'\0' * 8
    yield 'K13 a word too many', dict(doc, corsia_sha256=Q.hashlib.sha256(data + b'\0' * 16).hexdigest()), words, data + b'\0' * 16
    if some:
        c = doc['corsie'][0]

        def other(what, **k):
            return fields(what, corsie=[dict(c, **k), *doc['corsie'][1:]])
        yield fields('K13 two lanes on an FPGA', corsie=[*doc['corsie'], dict(c, posti=[[len(data) // 16, 0]] * 8)])
        yield other('K13 an FPGA that is not there', fpga=doc['F'])
        yield other('K13 a value twice', init=[*c['init'], [2048, 1], [2048, 1]])
        yield other('K13 a register over', init=[*c['init'], [4096, 1]])
        yield other('K13 a value over', init=[*c['init'], [4095, 65536]])
        yield other('K13 a short table', tabella=c['tabella'][:31])
        yield other('K13 a value of the table over', tabella=[65536, *c['tabella'][1:]])
        yield other('K13 seven slots', posti=c['posti'][:7])
        yield other('K13 nine slots', posti=[*c['posti'], [sum(c['posti'][7]), 0]])
        yield other('K13 slots in another order', posti=[[1, 1], *c['posti'][1:]])
        empty = [s for s in range(8) if not c['posti'][s][1]]
        if empty:                                               # its place in the file says nothing, and must be right all the same
            yield other('K13 an empty slot in another place', posti=[[a + (s == empty[0]), n] for s, (a, n) in enumerate(c['posti'])])
        yield raw('K13 a bit over the 72', lambda c, s: c['posti'][s].__setitem__(0, c['posti'][s][0] | 1 << 72 + r.randrange(56)))
        yield raw('K2 a code that is not there', lambda c, s: c['posti'][s].__setitem__(0, r.choice([21, 22, 25, 29, 31]) << 67))
        nop = K.codifica(V5.TAB, 'NOP', n=1, u=0)
        yield raw('K2 a NOP with another code', lambda c, s: c['posti'][s].__setitem__(0, nop | 21 << 67))
        yield raw('K2 a bit outside the fields, over the 64', lambda c, s: c['posti'][s].__setitem__(0, nop | 1 << r.randrange(64, 67)))
        yield raw('K2 u = 1', lambda c, s: c['posti'][s].__setitem__(0, c['posti'][s][0] | 1))
        yield raw('K2 a bit outside the fields', lambda c, s: c['posti'][s].__setitem__(0, 2 << 67 | (2048 + 256 * s) << 55 | 1 << r.randrange(1, 31)))
        yield raw('K2 SLICE over bit 15', lambda c, s: c['posti'][s].__setitem__(0, K.codifica(V5.TAB, 'SLICE', rd=2048 + 256 * s, a=0, lo=0, w=16) | 1 << 31))
        yield raw('K3 more words than Pc', lambda c, s: c['posti'][s].__setitem__(slice(None), coded([('NOP', dict(n=1, u=0))]) * (doc['Pc'] + 1)))
        yield fields('K3 a Pc shorter than a program', Pc=max(n for c in some for n in map(len, c['posti'])) - 1)
        yield raw('K3 a slot longer than the period', lambda c, s: c['posti'][s].append(coded([('NOP', dict(n=min(65535, end), u=0))])[0]))

        def writer(at, names=None):
            x = [(s, i) for s in range(8) for i, (_t, n, _v) in enumerate(at[s]) if (n not in K.SENZA_RD if names is None else n in names)]
            return r.choice(x)

        def busy(at, s, t):
            return any(x[0] == t for x in at[s])

        def bank(_c, at):
            s, i = writer(at)
            at[s][i][2]['rd'] ^= 256
        yield lane('K4 the bank of another slot', bank)

        def ports(c, at):
            t = r.randrange(end)
            a, b = r.sample(range(8), 2)
            if busy(at, a, t) or busy(at, b, t):
                return False
            free = [x[0] for x in c['init']]
            v = [x for x in free if any(x != y and x // 256 == y // 256 for y in free)]
            x = r.choice(v)
            y = r.choice([y for y in free if y != x and y // 256 == x // 256])
            here = [k['core'] for k in doc['core'] if k['fpga'] == c['fpga']]
            for s, q, k in ((a, x, here[0]), (b, y, here[1])):      # two cores, or K8 would refuse them too
                at[s].append((t, 'SEND', dict(core=k, rd=1792, a=q, u=0)))
        yield lane('K5 two registers of a bank', ports)

        def late(_c, at):
            s, i = writer(at, {n for n in V5.TAB if n != 'NOP'})
            _t, n, v = at[s].pop(i)
            at[s].append((end - r.randint(1, doc['Lf'] - 1), n, v))
        yield lane('K6 an effect after the end', late)

        def to(core, rd):
            def f(_c, at):
                s, i = writer(at, {'SEND'})
                at[s][i][2].update(core=core, rd=rd if rd is not None else at[s][i][2]['rd'])
            return f
        yield lane('K7 the lane to itself', to(base, 0))
        yield lane('K7 to a core that is not there', to(base + 1, None))
        yield lane('K7 outside the part of the network', to(0, 1791))

        def twice(names, change):
            def f(_c, at):
                s, i = writer(at, names)
                t, n, v = at[s][i]
                z = [q for q in range(8) if not busy(at, q, t)]
                change(v := dict(v))
                at[r.choice(z)].append((t, n, v))
            return f
        yield lane('K8 two messages together', twice({'SEND'}, lambda v: v.update(rd=v['rd'] ^ 1)))
        yield lane('K9 the same arrival twice', twice({'SEND'}, lambda v: None))
        yield lane('K12 two XSENDs together', twice({'XSEND'}, lambda v: v.update(slot=v['slot'] ^ 0x8000)))
        yield lane('K12 a slot twice', twice({'XSEND'}, lambda v: None))

        def soon(_c, at):
            s, i = writer(at)
            t, n, v = at[s][i]
            q = t + r.randint(1, doc['Lf'] - 1)
            if busy(at, s, q):
                return False
            at[s].append((q, 'SEND', dict(core=0, rd=1792, a=v['rd'], u=0)))
        yield lane('K9 a read too early', soon)

        def carry(c, at):
            s = r.randrange(8)
            t = r.randrange(end - doc['Lf'])
            if busy(at, s, t):
                return False
            at[s].append((t, 'GETC', dict(rd=2048 + 256 * s + 255, a=r.choice(c['init'])[0], u=0)))
        yield lane('K10 a carry that nobody left', carry)

        def constant(c, at):
            named = {tuple(q) for x in doc['registri'].values() for p in (x['padrone'], *x['copie']) for q in p}
            s, i = writer(at)
            x = [a for a, _v in c['init'] if a // 256 == 8 + s and (c['fpga'], base, a) not in named]
            at[s][i][2]['rd'] = r.choice(x)
        yield lane('K11 a constant written', constant)
        for n, x in doc['registri'].items():
            f, c, _a = x['padrone'][0]
            if c == base:
                for what, place in (('a register of the lane that is not there', [f, base, 4096]), ('a core after the lane', [f, base + 1, 0])):
                    yield fields(what, registri=dict(doc['registri'], **{n: dict(x, padrone=[place])}))
                yield fields('a memory in the lane', memorie=dict(m=dict(fpga=f, core=base, base=0, w=16, parole_per_voce=1, profondita=1)))
                break
        yield fields('a mailbox in the lane', lotti=[dict(z, voci=[dict(y, posti=[[base, 0]]) if 'posti' in y else y for y in z['voci']]) for z in doc['lotti']])
    if some:
        yield from rules_of_cores(doc, words, data, some, r)
    without = sorted(set(range(doc['F'])) - {c['fpga'] for c in some})
    if without and doc['registri']:
        n, x = sorted(doc['registri'].items())[0]
        yield fields('a place in a lane that is not there', registri=dict(doc['registri'], **{n: dict(x, padrone=[[without[0], base, 5]])}))


def rules_of_cores(doc, words, data, some, r):
    """the same, for what the cores and the lane do together; each one breaks that rule and, if it can, no other"""
    base, L, Lf, Sc, NX, NY = doc['NX'] * doc['NY'], doc['L'], doc['Lf'], doc['Sc'], doc['NX'], doc['NY']
    ISA = Q.MV.ISA
    named = {tuple(q) for x in doc['registri'].values() for p in (x['padrone'], *x['copie']) for q in p} | {tuple(q) for x in doc['uscite'].values() for q in x['parole']}
    lanes = {c['fpga']: c for c in some}

    def change(what, f, where=None):
        """f(FPGA, {core: its instructions}, those of the slots) changes them; False or an exception: this program has no place for it"""
        some_f = r.choice(sorted(lanes) if where is None else where)
        cores = {c: K.srotola([ISA.decodifica(V5.TAB4, w) for w in ws])[0] for (g, c), ws in words.items() if g == some_f}
        slots = [timed(p) for p in lanes[some_f]['posti']] if some_f in lanes else [[] for _ in range(8)]
        try:
            if f(some_f, cores, slots) is False:
                return None
            new = [dict(c, posti=[untimed(x) for x in slots]) if c['fpga'] == some_f else c for c in some]
            code = {**words, **{(some_f, c): untimed(x, lambda y: [ISA.codifica(V5.TAB4, n, **v) for n, v in y], {}) for c, x in cores.items()}}
        except (K.Errore, ISA.ErroreISA, AssertionError, IndexError, ValueError):       # no place for it
            return None
        d, b = Q.with_lanes(doc, new)
        return what, d, code, b

    def free(x, t):
        return t >= 0 and all(y[0] != t for y in x)

    def unused(f, cores, slots, bank):
        """a register of the lane that nobody uses"""
        used = {q for x in slots for _t, _n, v in x for k, q in v.items() if k in ('rd', 'a', 'b', 'c', 'd')} | {v['rd'] for x in cores.values() for _t, n, v in x if n == 'SEND' and v['core'] == base}
        used |= {a for a, _v in lanes[f]['init']} | {q for g, c, q in named if (g, c) == (f, base)} if f in lanes else set()
        return r.choice([x for x in range(256 * bank, 256 * bank + 256) if x not in used])

    def network(f, cores, slots, c):
        """the same for the part of the network of a core"""
        used = {q for _t, _n, v in cores[c] for k, q in v.items() if k in ('rd', 'a', 'b', 'c', 'd')} | {v['rd'] for x in [*cores.values(), *slots] for _t, n, v in x if n == 'SEND' and v['core'] == c}
        used |= {a for k in doc['core'] if (k['fpga'], k['core']) == (f, c) for a, _v in k['init']} | {q for g, h, q in named if (g, h) == (f, c)}
        return r.choice([x for x in range(1792, 2048) if x not in used])

    def nobody(_f, cores, _slots):
        c = r.choice(sorted(cores))
        t = r.randrange(doc['vcpl'] - L - Sc - 1)
        if not free(cores[c], t):
            return False
        cores[c].append((t, 'SEND', dict(core=base, rd=r.randrange(2048), a=0, u=0)))
    without = sorted({f for f, _c in words} - set(lanes))
    if without:
        yield change('K7 to a lane that is not there', nobody, without)

    def port(f, cores, slots):
        x = [(t, v['rd'] // 256) for y in cores.values() for t, n, v in y if n == 'SEND' and v['core'] == base]
        t, b = r.choice(x)
        c = r.choice([c for c in sorted(cores) if free(cores[c], t)])
        cores[c].append((t, 'SEND', dict(core=base, rd=unused(f, cores, slots, b), a=0, u=0)))
    yield change('K8 two messages at a port of the lane', port)

    def both(f, cores, slots):
        t, b = r.choice([(t, v['core']) for y in slots for t, n, v in y if n == 'SEND'])
        c = r.choice(sorted(cores))
        t += Lf + Sc - L - ((b % NX - c % NX) % NX + (b // NX - c // NX) % NY)      # it arrives with the one of the lane
        if not free(cores[c], t):
            return False
        cores[c].append((t, 'SEND', dict(core=b, rd=network(f, cores, slots, b), a=0, u=0)))
    yield change('K8 the network and the lane together', both)

    def again(f, cores, slots):
        q = r.randrange(8)
        x = unused(f, cores, slots, 8 + q)
        t = r.choice([t for t in range(doc['vcpl'] - Lf - 1) if free(slots[q], t) and free(slots[q], t + 1)])
        slots[q] += [(t, 'SET', dict(rd=x, v=1, u=0)), (t + 1, 'SET', dict(rd=x, v=2, u=0))]
    yield change('K9 written again too early', again)

    def early(f, cores, slots):
        x = [(t + L + Sc, v['rd']) for y in cores.values() for t, n, v in y if n == 'SEND' and v['core'] == base]
        t, a = r.choice(x)
        q = r.choice([q for q in range(8) if free(slots[q], t)])
        slots[q].append((t, 'ADD', dict(rd=unused(f, cores, slots, 8 + q), a=a, b=a, u=0)))
    yield change('K9 an arrival read a cycle too early', early)

    def later(_f, _cores, slots):
        x = [(q, y) for q in range(8) for y in slots[q] if y[1] == 'XSEND']
        q, (t, n, v) = r.choice(x)
        slots[q].append((r.choice([u for u in range(t + 1, doc['vcpl'] - Lf) if free(slots[q], u) and all(free([y for y in z if y[1] == 'XSEND'], u) for z in slots)]), n, v))

    def together(_f, _cores, slots):
        x = [(q, i) for q in range(8) for i, y in enumerate(slots[q]) if y[1] == 'XSEND']
        (q, i), (p, k) = r.sample(x, 2)
        t = slots[p][k][0]
        if q == p or not free(slots[q], t):
            return False
        slots[q][i] = (t, *slots[q][i][1:])
    yield change('K12 a slot written again later', later)
    yield change('K12 an XSEND moved to the cycle of another', together)


def limits(doc, words, data, lim):
    """(what, document, instructions, bytes, sizes, outcome or None)"""
    p = V5.Programma(doc, words, data)
    car = Q.loader5.lane(p)
    XF = 2
    while XF < max(car.picco.values(), default=0):
        XF *= 2
    yield 'the shortest queue', doc, words, data, dict(lim, XF=XF), 'good'
    if XF > 2:
        yield 'half of it', doc, words, data, dict(lim, XF=XF // 2), 'unsuitable'
    yield 'X one more', dict(doc, X=doc['X'] + 1), words, data, lim, None
    yield 'the period one less', dict(doc, vcpl=doc['vcpl'] - 1), words, data, lim, None
    sent = {(f, q['slot']): t for (f, _c), ii in p.prog.items() for t, x in ii.items() for n, q in (x if isinstance(x, list) else [x]) if n == 'XSEND'}
    for i, z in enumerate(doc['lotti']):
        if z['tipo'] == 'stato':
            last = max(sent[z['da'], y['casella']] for y in z['voci']) + doc['L']
            for more in (0, -1):                                # the last cycle in which it can be here, and the one before
                at = last + doc['X'] - doc['vcpl'] + more
                if 0 <= at < doc['vcpl']:
                    yield f'batch {i} at {"" if more else "the earliest "}{at}', dict(doc, lotti=[dict(y, scadenza=at) if y is z else y for y in doc['lotti']]), words, data, lim, None


# ---------------------------------------------------------------------------------------------- the jobs
def job(x):
    """(kind, program, seed or change) -> (counts, what goes wrong)"""
    kind, (name, doc, words, data, lim), how = x
    out, bad = collections.Counter(), []
    with open(f'{loader.NOW}{os.getpid()}', 'w') as f:          # if the library kills the process, this says with what
        f.write(f'{kind} {name} {how}')

    def one(what, d, w, b, s, want=None):
        why = []
        try:
            got = Q.compare(f'{kind} {name}, {what}', d, w, b, s, why)
            assert got == (want or got), f'{kind} {name}, {what}: both say {got}'
            out[kind, got] += 1
            for k in why:
                out['refused by', k] += 1
            return got
        except AssertionError as e:
            bad.append(str(e)[:600])
        except Exception as e:                                  # noqa: BLE001  (the name of the program is needed)
            bad.append(f'{kind} {name}, {what}: {type(e).__name__} {e}'[:600])
        return None
    if kind == 'good':
        one('', doc, words, data, Q.sizes(doc, lim), 'good')
        some = [c['fpga'] for c in doc['corsie']] if data is not None else []
        out[f'{doc["F"]} FPGAs'] += 1
        out['without the lane, isa 4' if data is None else 'a lane on ' + ('no FPGA' if not some else 'every FPGA' if len(some) == doc['F'] else 'some FPGAs')] += 1
        out['by ' + name.split()[0]] += 1
    elif kind == 'sizes':
        for what, v in OUTSIDE:
            a = [doc.get('Lf', 4), doc.get('Sc', 4), doc.get('Pc', 4096)]
            if what != 'none':
                a[('Lf', 'Sc', 'Pc').index(what)] += v
            one(f'{what} {v:+}', doc, words, data, Q.sizes(doc, lim, 0 if what == 'none' else a[0] | a[1] << 8 | a[2] << 16)) if data is not None or what != 'none' else None
        for k, v in OTHERS:
            s = Q.sizes(doc, lim)
            s[k] = s[k] + v if k in ('W', 'L', 'NX') else v
            one(f'{k} = {s[k]}', doc, words, data, s)
    elif kind == 'limits':
        for what, d, w, b, s, want in limits(doc, words, data, lim):
            one(what, d, w, b, Q.sizes(d, s), want)
    elif kind == 'rules':
        for y in rules(doc, words, data, random.Random(f'{name} {how}')):
            if y:
                what, d, w, b = y
                got = one(what, d, w, b, Q.sizes(doc, lim))
                out['rule', what, got] += 1
    elif kind == 'broken':
        r = random.Random(f'{name} {how}')
        s, doc, words = Q.sizes(doc, lim), json.loads(json.dumps(doc)), dict(words)
        for _ in range(r.choice([1, 1, 1, 2])):
            which = r.random()
            if which < .5:
                some = Q.lanes(doc, data)
                change_lane(some, r)
                doc, data = Q.with_lanes(doc, some)
            elif which < .7:
                words = loader.change_code(words, r)
        if r.random() < .35:
            loader.change(doc, r)
        one(f'change {how}', doc, words, data, s)
    return out, bad


def machine(first):
    """[error]: what is not about one program"""
    some, bad, cases = [], [], 0
    for s in range(first, first + 400):
        x = Q.from_circuit(s, F=2, NX=2, NY=1, L=5, Lf=4, Sc=4, corsie=[0, 1] if s % 2 else [])
        if x and x[1]['Rn'] == 256 and sum(len(b[2]) for b in some) < 1 << 20:
            some.append(x)
        if len(some) == 12:
            break
    lanes = [x for x in some if x[1]['corsie']]
    old = [('isa 4', *programs_dense) for programs_dense in (Q.programs.dense(s, dict(NX=2, NY=1, L=5), F=2) for s in range(3))]

    def fail(text):
        bad.append(f'machine: {text}')

    def session(steps, s, **k):
        """each step (path, wanted outcome, words): one after the other with one fnx_v4"""
        r, port, v, b = loader.Recorder(sizes=loader.packed(s), lane=s['lane'], no_memory=0), loader.Port(), C.c_void_p(), lib.Backend()
        L.recorder_port(C.byref(r), 8, C.byref(port))
        assert L.fnx_v4_open(C.byref(v), C.byref(port), None) == 0
        L.fnx_v4_backend(v, C.byref(b))
        try:
            for path, want, there in steps:
                L.recorder_free(C.byref(r))                     # it empties the notes and the sizes
                r.sizes, r.lane = loader.packed(s), s['lane']
                try:
                    rt = lib.Rt(path, b)
                    rt.load()
                    rt.close()
                    got = 'good'
                except lib.LibError as e:
                    got = loader.KIND.get(e.code, e.code)
                if got != want:
                    fail(f'{os.path.basename(path)} after another program: {got}, not {want}')
                elif there is not None:
                    for f, w in enumerate(there):
                        d = dict(zip(r.address[f][:r.n[f]], r.word[f][:r.n[f]]))
                        if any(d.get(a) != x for a, x in w.items()):
                            fail(f'{os.path.basename(path)} after another program: other words')
        finally:
            L.fnx_v4_close(v)
            L.recorder_free(C.byref(r))
    with tempfile.TemporaryDirectory(prefix='host-lane-') as d:
        s = Q.sizes(dict(lanes[0][1], W=2048), {})
        a, b, c, broken, short, gone = (os.path.join(d, x) for x in ('with', 'without', 'again', 'broken', 'short', 'gone'))
        doc5 = dict(lanes[0][1], W=2048)
        Q.write(a, doc5, *lanes[0][2:4])
        doc4 = dict(old[0][1], W=min(old[0][1]['W'], 2048))
        Q.write(b, old[0][1], old[0][2], None)
        Q.write(c, dict(lanes[1][1], W=2048), *lanes[1][2:4])
        Q.write(broken, dict(doc5, vcpl=doc5['L']), *lanes[0][2:4])
        there = {p: Q.python(x, y, s, z) for p, x, y, z in ((a, doc5, *lanes[0][2:4]), (b, doc4, old[0][2], None), (c, dict(lanes[1][1], W=2048), *lanes[1][2:4]))}
        for p, x in there.items():
            assert x[0] == 'good', f'{p}: {x[:2]}'
        steps = [(p, 'good', there[p][1]) for p in (a, b, c, b, a)]
        steps[2:2] = [(broken, 'wrong', None), (b, 'good', there[b][1])]
        session(steps, s)
        cases += len(steps)
        for path, cut in ((short, 8), (gone, None)):
            Q.write(path, doc5, *lanes[0][2:4])
            if cut:
                with open(path + '.fnxc.bin', 'r+b') as f:
                    f.truncate(len(lanes[0][3]) - cut)
            else:
                os.remove(path + '.fnxc.bin')
            session([(path, 'wrong' if cut else lib.EFILE, None)], s)
            cases += 1

        def says(name, code, text, path=a, **k):
            nonlocal cases
            cases += 1
            try:
                got = loader.ours(path, k.pop('s', s), raw=True, **k)
            except lib.LibError as e:
                got = e.code, e.text
            if got[0] != code or text not in str(got[1]):
                fail(f'{name}: {got[:2]!r:.300}')
        for f in range(2):
            says(f'the lane of FPGA {f} is different', lib.EUNSUITABLE, 'different sizes', odd_one=17 + f)
        says('the lane of FPGA 3 is different, but nobody uses it', 'good', '', odd_one=19)
        says('another lane after opening', lib.EBACKEND, 'the core is not the one of when the program was opened', later=dict(s, lane=s['lane'] + 256))
        more = dict(immagini=dict(m0=dict(path=None, words=[[1, '5a5a']])), loadable=[], derivati=[], memorie=dict(m0=dict(fpga=0, core=0, base=8, w=16, parole_per_voce=1, profondita=2)))
        for isa, code, text in ((6, lib.EPROGRAM, 'isa 6'), (106, lib.EPROGRAM, 'isa 106'), (105, 'good', ''), (104, 'good', '')):      # those two in full: `host-v4/tests/filled.py`
            x, order = os.path.join(d, f'isa{isa}'), []
            if isa == 104:
                Q.write(x, dict(old[0][1], isa=isa, W=2048, **more), old[0][2], None)
            else:
                Q.write(x, dict(doc5, isa=isa, **(more if isa == 105 else {})), *lanes[0][2:4])
            says(f'isa {isa}', code, text, path=x, order=order)
            if code == 'good' and (not order or order[0][-2:] != [(1 << 18 | 8, 0), (1 << 18 | 9, 0x5a5a)]):
                fail(f'isa {isa}: the last words are not those of the image: {order and order[0][-2:]}')
        # a backend from before: without the function for the lane
        r, port, v, z = loader.Recorder(sizes=loader.packed(s), lane=s['lane']), loader.Port(), C.c_void_p(), lib.Backend()
        L.recorder_port(C.byref(r), 8, C.byref(port))
        L.fnx_v4_open(C.byref(v), C.byref(port), None)
        L.fnx_v4_backend(v, C.byref(z))
        z.lane = lib.FUNCTIONS['lane']()
        for path, want in ((a, lib.EUNSUITABLE), (b, 'good')):
            try:
                lib.Rt(path, z).close()
                got = 'good'
            except lib.LibError as e:
                got = e.code
            if got != want or r.n[0]:
                fail(f'a backend without the function for the lane, {os.path.basename(path)}: {got}')
            cases += 1
        L.fnx_v4_close(v)
        n = 0
        while True:                                             # one request of memory refused at a time, then all those after it too
            n, done = n + 1, []
            for exhausted in (0, 1):
                try:
                    loader.ours(a, s, raw=True, fail=n, exhausted=exhausted)
                    done.append(True)
                except lib.LibError as e:
                    done.append(False)
                    if e.code != lib.EMEMORY:
                        fail(f'request {n} of memory refused: {e.code} {e.text}')
                        return bad                              # with a library that refuses the program it would never end
                cases += 1
            if all(done):
                break
        if n < 40:
            fail(f'only {n} requests of memory')
    print(f'machine: {cases} cases, {n - 1} requests of memory refused one at a time')
    return bad


def many(some):
    out, bad = collections.Counter(), []
    for x in some:
        o, b = job(x)
        out += o
        bad += b
    return out, bad


def jobs(a, compiled):
    small = []
    for x in [*Q.sources(a.programs, a.first), *compiled]:
        yield 'good', x, None
        if len(small) < 150 and sum(map(len, x[2].values())) < 1500:
            yield 'sizes', x, None
            if x[3] is not None:
                small.append(x)
                yield 'limits', x, None
                yield 'rules', x, a.first
    small = [x for x in small if x[1]['corsie']]
    for i in range(a.first, a.first + a.broken):
        yield 'broken', small[i % len(small)], i


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--programs', type=int, default=800)
    a.add_argument('--compiled', type=int, default=160)
    a.add_argument('--broken', type=int, default=4000)
    a.add_argument('--first', type=int, default=0, help='another number, other programs and other changes')
    a.add_argument('--only', nargs='*', default=[])
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    t0, tally = time.time(), collections.Counter()
    os.makedirs(Q.programs.BUILD, exist_ok=True)
    bad = []
    if not a.only or 'machine' in a.only:
        try:
            bad += machine(a.first)
        except AssertionError as e:                                 # of the machine that takes the words: one written twice, or out of place
            bad.append(f'machine: {e}')
    with concurrent.futures.ProcessPoolExecutor(a.processes, multiprocessing.get_context('fork')) as pool:
        n = max(1, a.compiled // a.processes)
        some = [y for x in pool.map(compiled, [(n, a.first + i * n) for i in range(a.processes)]) for y in x] if a.compiled else []
        waiting = [pool.submit(many, x) for x in loader.batched((x for x in jobs(a, some) if not a.only or x[0] in a.only), 8)]
        try:
            for w in concurrent.futures.as_completed(waiting):
                o, b = w.result()
                tally += o
                bad += b
        except concurrent.futures.process.BrokenProcessPool:
            bad.append('a process has died; they were at: ' + '; '.join(open(x).read() for x in loader.glob.glob(loader.NOW + '*')))
    for x in loader.glob.glob(loader.NOW + '*'):
        os.remove(x)
    for k in sorted((k for k in tally if k[0] != 'rule'), key=str):
        print(f'{tally[k]:7} {k if isinstance(k, str) else ": ".join(map(str, k))}')
    by_name = collections.defaultdict(dict)
    for k in tally:
        if k[0] == 'rule':
            by_name[k[1]][k[2]] = tally[k]
    print('faults put by name (what both loaders say):')
    for k in sorted(by_name):
        print(f'        {k}: ' + ', '.join(f'{x} {n}' for x, n in by_name[k].items()))
        if not a.only and not set(by_name[k]) - {'good', None}:
            bad.append(f'{k}: never refused')
    if not a.only:
        bad += [f'no program refused by K{k}' for k in range(1, 14) if not tally['refused by', k]]
    print(f'{time.time() - t0:.0f} s')
    for e in bad[:12]:
        print('DIFFERENT:', e)
    print('RIGHT' if not bad else f'WRONG: {len(bad)}')
    return bool(bad)


def compiled(x):
    return Q.compiled(*x)


if __name__ == '__main__':
    sys.exit(main())
