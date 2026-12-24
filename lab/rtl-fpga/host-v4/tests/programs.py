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
