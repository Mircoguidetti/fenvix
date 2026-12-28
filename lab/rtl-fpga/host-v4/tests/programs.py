"""ISA v4 programs for the tests, from the generators that are already in the repository, and their files.

`sources()` gives (name, document, instructions, sizes of the machine); the instructions are {(fpga, core): [64-bit words]}."""
import hashlib
import json
import os
import random
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.environ.get('FNX_LAB', os.path.join(HERE, '..', '..'))
sys.path[:0] = [os.path.join(LAB, *x) for x in (('core-v4',), ('core-v4', 'modello'), ('core-v4', 'banco'), ('isa-v4',), ('core-v4-shell', 'banco'),
                                                ('cl-v4-exchange', 'bench'))]
BUILD = os.environ.get('HOST_V4_BUILD', '/tmp/host-v4')         # nothing is written in the folders of the others
os.environ.setdefault('XCL_BUILD', BUILD)
os.environ.setdefault('FNX4_CARTELLA', os.path.join(BUILD, 'model'))
import carica4  # noqa: E402
import denso4  # noqa: E402
import genera_v4 as G  # noqa: E402
import prove4  # noqa: E402
from carica4 import MV  # noqa: E402

CONF = prove4.CONF


class Captured(Exception):
    pass


def captured(f, *args):
    """the first program that a test of `prove4.py` gives to the circuit: the test stops there"""
    def stop(car, *_a, **_k):
        raise Captured(car)
    before = prove4.macchina, prove4.rtl4.Macchina
    prove4.macchina = lambda doc, istr, conf, *_a, **_k: stop(carica4.Caricatore(doc, istr, prove4.limiti(conf)))
    prove4.rtl4.Macchina = stop
    try:
        f(*args)
    except Captured as e:
        return e.args[0]
    finally:
        prove4.macchina, prove4.rtl4.Macchina = before
    return None


# ---- the form of `derivati` ----
def cone(d):
    """ISA §8 wants the cones with the operations of FNX-IR ([operation, width, arguments, integers]); the Python model has them with those of
    the ISA, on 16 bits and with a carry. From the second form to the first."""
    out, value, carry = [], [], []

    def node(op, w, args=(), ints=()):
        out.append([op, w, [list(a) for a in args], list(ints)])
        return ['n', len(out) - 1]
    const = lambda v, w: node('const', w, (), (v,))
    wide = lambda x, w, have=16: x if w == have else node('concat', w, (const(0, w - have), x))
    low = lambda x, w=16, at=0: node('extract', w, (x,), (at,))
    zero = lambda: const(0, 1)

    def arg(a):
        if a[0] == 'n':
            return value[a[1]], carry[a[1]]
        return (['r', a[1]] if a[0] == 'r' else const(a[1], 16)), None
    for op, cost, args in d['nodi']:
        x = [arg(a) for a in args]
        a, b, c = [y[0] for y in x] + [None] * (3 - len(x)) if len(x) < 4 else [y[0] for y in x[:3]]
        k = cost.get('k', 0)
        cc = lambda i: x[i][1] or zero()
        cr = None
        if op == 'SET':
            v = const(cost['v'], 16)
        elif op in ('ADD', 'ADDC'):
            s = node('add', 17, (wide(a, 17), wide(b, 17)))
            if op == 'ADDC':
                s = node('add', 17, (s, wide(cc(2), 17, 1)))
            v, cr = low(s), low(s, 1, 16)
        elif op in ('SUB', 'SUBB'):
            s = node('sub', 17, (wide(a, 17), wide(b, 17)))
            if op == 'SUBB':
                s = node('sub', 17, (s, wide(cc(2), 17, 1)))
            v, cr = low(s), low(s, 1, 16)
        elif op == 'GETC':
            v = wide(cc(0), 16, 1)
        elif op in ('MUL', 'MULH'):
            v = low(node('mul', 32, (wide(a, 32), wide(b, 32))), 16, 16 if op == 'MULH' else 0)
        elif op in ('AND', 'OR', 'XOR'):
            v = node(op.lower(), 16, (a, b))
        elif op in ('SHL', 'SHR', 'SRA'):
            v = node({'SHL': 'shl', 'SHR': 'shru', 'SRA': 'shrs'}[op], 16, (a, const(k, 16)))
        elif op == 'FSHR':
            v = low(node('concat', 32, (b, a)), 16, k)
        elif op == 'SLICE':
            v = wide(low(a, cost['w'], cost['lo']), 16, cost['w'])
        elif op in ('SEQ', 'SLTU', 'SLTS'):
            v = wide(node({'SEQ': 'eq', 'SLTU': 'ult', 'SLTS': 'slt'}[op], 1, (a, b)), 16, 1)
        elif op == 'MUX':
            v = node('mux', 16, (low(c, 1), a, b))
        elif op == 'LUT':
            t = const(d['tabella'][cost['f']], 16)
            bit = lambda i: low(node('shru', 16, (t, wide(node('concat', 4, [low(y[0], 1, i) for y in reversed(x)]), 16, 4))), 1)
            v = node('concat', 16, [bit(i) for i in range(15, -1, -1)])
        else:
            raise ValueError(op)
        value.append(v)
        carry.append(cr)
    return dict(registro=d['registro'], memoria=d['memoria'], nodi=out, indirizzo=arg(d['indirizzo'])[0])


def write(path, doc, istr, translate=True):
    """PATH.fnxp.json and PATH.fnxp.bin"""
    doc, w = dict(doc), []
    if translate and isinstance(doc.get('derivati'), list):
        try:
            doc['derivati'] = [cone(d) for d in doc['derivati']]
        except (KeyError, IndexError, ValueError, TypeError):
            pass                                                # malformed: it stays as it is
    if isinstance(doc.get('core'), list):
        doc['core'] = [dict(k) if isinstance(k, dict) else k for k in doc['core']]
        for k in doc['core']:
            if isinstance(k, dict):
                x = istr.get((k.get('fpga'), k.get('core')), []) if isinstance(k.get('fpga'), int) and isinstance(k.get('core'), int) else []
                k['inizio'], k['lunghezza'] = len(w), len(x)
                w += x
    b = struct.pack(f'<{len(w)}Q', *w)
    doc['bin_sha256'] = hashlib.sha256(b).hexdigest()
    with open(path + '.fnxp.bin', 'wb') as f:
        f.write(b)
    with open(path + '.fnxp.json', 'w') as f:
        json.dump(doc, f)


# ---- the programs ----
def circuit(seed, conf, ahead=False):
    """a circuit of `genera_v4.py`; `ahead`: with the memory reads computed a cycle before, that is with derived registers"""
    try:
        c = G.Circuito(seed)
        if ahead:
            c = G.anticipa(c)
        doc, istr = G.compila(c, seed, voli=1, NX=conf['NX'], NY=conf['NY'], L=conf['L'])
        return c, doc, prove4.nop_spezzati(doc, istr, random.Random(seed))
    except G.NonSta:
        return None


def dense(seed, conf, **par):
    r = random.Random(f'host-v4 dense {seed}')
    par.setdefault('F', r.choice([1, 2, 2, 3]))
    par.setdefault('Q', r.choice([1, 2, 3, 4]))
    par.setdefault('senza_mem', conf.get('SENZA_MEM', 0))
    doc, istr, _ = denso4.genera(f'h{seed}', NX=conf['NX'], NY=conf['NY'], L=conf['L'], fermata=r.random() < .8, densita=r.choice([1, 1, .9, .5]), **par)
    return doc, prove4.nop_spezzati(doc, istr, r)


def some_contents(r, w, depth):
    """`depth` entries of `w` bits: few of them different from 0, or almost all"""
    few = r.random() < .3
    return [0 if few and r.random() < .8 or r.random() < .05 else r.getrandbits(w) for _ in range(depth)]


def with_images(doc, r):
    """(the same program with first contents for some of its memories: isa + 100, ISA §8; {memory: all its entries}). `loadable` is as it was. The first
    values of the derived registers stay those of empty memories, on purpose: only who computes them again after the images makes them right"""
    read = sorted({d['memoria'] for d in doc.get('derivati', [])})
    some = set(r.sample(sorted(doc['memorie']), r.randint(1, len(doc['memorie'])))) | {n for n in read if r.random() < .8}
    contents = {n: some_contents(r, doc['memorie'][n]['w'], doc['memorie'][n]['profondita']) for n in sorted(some)}
    images = {n: MV.IMMAGINI.to_document(MV.IMMAGINI.Image({i: x for i, x in enumerate(v) if x}, n in doc.get('loadable', []))) for n, v in contents.items()}
    return dict(doc, isa=doc['isa'] + 100, derivati=doc.get('derivati', []), loadable=doc.get('loadable', []), immagini=images), contents


def cut_in_place(doc, r):
    """the same program with some memories cut in banks (ISA §6, `pezzi`) that stay where their words were: every entry is where it was. None: nothing to cut"""
    some = [n for n, x in sorted(doc['memorie'].items()) if x['parole_per_voce'] == 1 < x['profondita']]
    memories = dict(doc['memorie'])
    for n in r.sample(some, r.randint(1, len(some))) if some else ():
        x = memories[n]
        bank = 1 << r.randrange(max(1, (x['profondita'] - 1).bit_length() - 4), (x['profondita'] - 1).bit_length()) if x['profondita'] > 2 else 1
        memories[n] = dict(w=x['w'], parole_per_voce=1, profondita=x['profondita'], banco=bank,
                           pezzi=[dict(fpga=x['fpga'], core=x['core'], base=x['base'] + first) for first in range(0, x['profondita'], bank)])
    return dict(doc, memorie=memories) if some else None


def cut_and_mixed(doc, r, without=0):
    """the same program with the words of several memories, also of other cores and other FPGAs, in one memory `cut` of some slices and some banks, in any
    order; what is left over has names of its own, because every word that a program writes must have one. The memories that a derived register reads stay as
    they are. Some pieces are in cores where the program has no memory: only the host writes them. `without`: bit c, core c is built without memory. None: there
    are not two pieces to put together"""
    read = {d['memoria'] for d in doc.get('derivati', [])}
    pool = [n for n, x in sorted(doc['memorie'].items()) if x['parole_per_voce'] == 1 and x['w'] == 16 and n not in read]
    if not pool:
        return None
    pool = r.sample(pool, r.randint(min(2, len(pool)), min(12, len(pool))))
    least = min(doc['memorie'][n]['profondita'] for n in pool)
    bank = 1 << r.randrange(least.bit_length())
    memories, chunks, left = {n: x for n, x in doc['memorie'].items() if n not in pool}, [], []
    for n in pool:
        x = doc['memorie'][n]
        where = lambda at, n, x=x: (dict(fpga=x['fpga'], core=x['core'], base=x['base'] + at), n)
        whole = min(x['profondita'] // bank, 64)
        chunks += [where(i * bank, bank) for i in range(whole)]
        left += [where(whole * bank, x['profondita'] - whole * bank)] * (x['profondita'] > whole * bank)
    used = {(x['fpga'], x['core']) for x in doc['memorie'].values()}
    free = [k for k in doc['core'] if (k['fpga'], k['core']) not in used and not without >> k['core'] & 1]
    chunks += [(dict(fpga=k['fpga'], core=k['core'], base=r.randrange(doc['W'] // bank) * bank), bank) for k in r.sample(free, min(len(free), r.choice([0, 1, 3])))]
    r.shuffle(chunks)
    slices = r.choice([k for k in (1, 2, 3, 5) if k <= len(chunks)])
    banks = r.randint(1, len(chunks) // slices)
    if slices * banks < 2:
        return None
    pieces, last = chunks[:slices * banks], r.randint(1, bank)
    left += chunks[slices * banks:] + [(dict(p, base=p['base'] + last), bank - last) for p, _n in pieces[-slices:] if last < bank]
    memories['cut'] = dict(w=16 * slices, parole_per_voce=slices, profondita=(banks - 1) * bank + last, banco=bank, pezzi=[p for p, _n in pieces])
    memories.update({f'left{i}': dict(p, w=16, parole_per_voce=1, profondita=n) for i, (p, n) in enumerate(left)})
    names = list(memories)
    r.shuffle(names)
    loadable = [n for n in names if (n in doc.get('loadable', []) if n in doc['memorie'] else r.random() < .8)]
    return dict(doc, memorie={n: memories[n] for n in names}, loadable=loadable)


def storm(r):
    """many XSENDs one after the other, slots in several batches, words that go to several places: for the tables (from an idea of a reviewer)"""
    import prove_v4
    F, NX, NY, L, V, Cp = r.choice([1, 1, 2, 3]), r.randint(1, 4), r.randint(1, 3), r.choice([3, 5, 14]), r.choice([20, 40, 60, 80, 200]), r.choice([4, 16, 64])
    cores = sorted({(f, 0) for f in range(F)} | {(f, c) for f in range(F) for c in range(NX * NY) if r.random() < .8})
    code, slots, init, mail = {}, {f: [] for f in range(F)}, {fc: {} for fc in cores}, {fc: {} for fc in cores}
    free = {fc: r.sample(range(Cp), Cp) for fc in cores}
    for fc in cores:
        n = r.choice([0, 1, 3, (V - L) // 2, V - L])
        first = r.randint(0, V - L - n)
        code[fc] = []
        for t in range(first, first + n) if r.random() < .6 else sorted(r.sample(range(V - L), n)):
            slots[fc[0]].append(s := len(slots[fc[0]]) * 97 % 65521)
            code[fc].append((t, prove_v4.I('XSEND', a=600, slot=s)))
    regs, outs, ins, batches = {}, {}, {}, []

    def places(f, n):
        out, val = [], []
        for _ in range(n):
            fc = r.choice([q for q in cores if q[0] == f])
            if 700 + len(init[fc]) > 1790:
                raise denso4.NonSta('registers')
            out.append([*fc, 700 + len(init[fc])])
            val.append(r.getrandbits(16))
            init[fc][out[-1][2]] = val[-1]
        return out, val

    def mailboxes(f, how_many, value):
        out = []
        for _ in range(how_many):
            fc = r.choice([q for q in cores if q[0] == f])
            if free[fc]:
                out.append([fc[1], q := free[fc].pop()])
                mail[fc][q] = value
        return out
    for f in range(F):
        left = r.sample(slots[f], len(slots[f]))
        while left:
            n = r.choice([1, 5, 31, 32, 33, 64, 100])
            g, left = left[:n], left[n:]
            g += [s for s in r.sample(slots[f], min(len(slots[f]), r.choice([0, 0, 3, 10]))) if s not in g]
            r.shuffle(g)
            to, name = r.choice(['host', *(x for x in range(F) if x != f)]), f'n{len(batches)}'
            where, val = places(f, len(g))
            if to == 'host':
                outs[name] = dict(w=16 * len(g), parole=where)
                batches.append(dict(tipo='uscita', da=f, a='host', voci=[dict(casella=s, uscita=[name, i]) for i, s in enumerate(g)]))
            else:
                regs[name] = dict(w=16 * len(g), padrone=where, copie=[])
                batches.append(dict(tipo='stato', da=f, a=to, scadenza=r.randrange(V // 2, V), voci=[
                    dict(casella=s, stato=[name, i], posti=mailboxes(to, r.choice([0, 1, 1, 2, 5]), val[i])) for i, s in enumerate(g)]))
    for i in range(r.choice([0, 1, 2, 6])):
        n, to = r.choice([1, 2, 33, 70]), r.randrange(F)
        ins[f'i{i}'] = dict(w=16 * n - r.randrange(16))
        batches.append(dict(tipo='ingresso', da='host', a=to, scadenza=r.randrange(V),
                            voci=[dict(ingresso=[f'i{i}', q], posti=mailboxes(to, r.choice([0, 1, 2]), 0)) for q in range(n)]))
    r.shuffle(batches)
    extra = {fc: dict(init=[list(x) for x in init[fc].items()], cassetta=[list(x) for x in mail[fc].items()], Rd=2 * r.randrange(300)) for fc in cores}
    return prove_v4.doc_a_mano(code, vcpl=V, voli=1, F=F, NX=NX, NY=NY, L=L, Cp=Cp, Q=r.randint(1, 4), Rnd=r.choice([0, 128, 256]), lotti=batches, registri=regs,
                               uscite=outs, ingressi=ins, memorie={}, core_extra=extra)


def broken_by_hand():
    """[(document, instructions)]: the violations, one for each rule, of the tests of the contract (`isa-v4/prove_v4.py`)"""
    import prove_v4
    before, out = prove_v4.ferma_con, []
    prove_v4.ferma_con = lambda _text, core, N=3, **k: out.append(prove_v4.doc_a_mano(core, **k))
    try:
        prove_v4.prova_regole()
    finally:
        prove_v4.ferma_con = before
    return out


def by_hand():
    """[(name, function)]: the special cases of `prove4.py`, the mirror programs and the full exchange"""
    def one(f, *a):
        return lambda: (lambda car: car and (car.p.doc, car.istr, car.lim))(captured(f, *a))
    P, C, out = prove4, CONF, []
    for s in range(3):
        for i, c in enumerate(C):
            out += [(f'{f.__name__} {s} {i}', one(f, s, c, *a)) for f, a in (
                (P.caso_ingressi, (True,)), (P.caso_ingressi, (False,)), (P.caso_uscite, ()), (P.caso_corto, (1 + s,)), (P.caso_partenza_piena, ()),
                (P.caso_anticipo, ()), (P.caso_attimo_j, ()), (P.caso_attimo_ingresso, ()), (P.caso_attimo_avvio, ()), (P.caso_senza_pause, ()))]
    out += [(f'caso_scambio {i}', one(P.caso_scambio, *a)) for i, a in enumerate(P.SCAMBIO)]
    out += [(f'caso_consegna_piena {i}', one(P.caso_consegna_piena, C[i])) for i in (0, 1, 3)]
    out += [(f'{f.__name__} {a}', one(f, *a)) for f, a in P.LIMITE]
    import cl_cores
    import specchio
    for i, c in enumerate(C):
        if c['NX'] * c['NY'] > 1:
            out += [(f'full_program {i} {F} {k}', lambda c=dict(c, CN=max(4, c.get('CN', 8))), F=F, k=k: (*cl_cores.full_program(c, F, k), prove4.limiti(c))) for F, k in ((1, False), (3, True))]
        out.append((f'mirror {i}', lambda c=c, i=i: (*specchio.a_specchio(i, uscite=40, NX=c['NX'], NY=c['NY'], L=c['L'])[:2], prove4.limiti(c))))
    return out


def sources(n):
    """n circuits, n of them with derived registers, n dense ones, and those by hand"""
    for s in range(n):
        c = CONF[s % len(CONF)]
        for ahead in (False, True):
            x = circuit(s, c, ahead)
            if x:
                yield f'circuit {s} {ahead}', x[1], x[2], prove4.limiti(c)
        c = [*CONF, prove4.LONTANI, prove4.LENTI, prove4.SENZA][s % (len(CONF) + 3)]
        try:
            yield (f'dense {s}', *dense(s, c), prove4.limiti(c))
        except denso4.NonSta:
            pass
    for name, f in by_hand():
        x = f()
        if x:
            yield (name, *x)
