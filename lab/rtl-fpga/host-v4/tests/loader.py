"""Test 1: the loader in C against the Python one (`core-v4/modello/carica4.py`).

  good      every program of `programs.py`: the words written are those of `Caricatore.scritture`, each one once; same warnings
  sizes     the same on machines with one size changed at a time
  rules     the violations written by hand in the tests of the contract, with V = 1 and as they are
  edges     programs made for the limits that none of those above reaches
  storms    programs with many batches, on machines with each size as big as they need and one less
  images    programs with first contents for the memories (isa 104), which only ours loads: the words of the Python loader for the program without them,
            and then those of the images, each once and in its place
  pieces    the same for programs with memories cut in pieces (`pezzi`, ISA §6), also over several cores and FPGAs
  both      the two together
  machine   FPGAs that are not there, are different, or say that something went wrong; and each request of memory refused, one at a time
  broken    programs with one thing changed at random in the document or in the instructions: accepted and refused together, with the same
            kind of error (wrong, or right but not for this machine), and if accepted with the same image
At the end the checks of the two Python files (`esige`, `chiede`) that no program has made fire are listed.

Usage: python3 loader.py [--programs 60] [--broken 6000] [--storms 400] [--first 0] [--only KIND ...] [--processes 4]"""
import argparse
import collections
import concurrent.futures
import copy
import ctypes as C
import glob
import itertools
import json
import multiprocessing
import os
import random
import re
import resource
import sys
import tempfile
import time
import types

HERE = os.path.dirname(os.path.abspath(__file__))
os.environ.setdefault('FNXRT_LIB', os.path.join(HERE, '..', 'build', 'tests.so'))
sys.path[:0] = [HERE, os.path.join(HERE, '..', '..', 'runtime-host', 'tests')]
import programs  # noqa: E402
from programs import MV, carica4  # noqa: E402
import lib  # noqa: E402

u32, u64 = C.c_uint32, C.c_uint64


class Recorder(C.Structure):
    _fields_ = [('sizes', u64 * 3), ('no_memory', u64), ('errors', u64), ('odd_one', u32), ('n', C.c_size_t * 8), ('cap', C.c_size_t * 8),
                ('address', C.POINTER(u32) * 8), ('word', C.POINTER(u64) * 8), ('resets', u32), ('lane', u64)]


class Port(C.Structure):
    _fields_ = [('x', C.c_void_p), ('fpgas', u32), ('f', C.c_void_p * 12)]


L = lib.L
alloc, exhaust = C.c_long.in_dll(L, 'fnx_test_alloc'), C.c_long.in_dll(L, 'fnx_test_exhausted')
L.recorder_port.argtypes = [C.POINTER(Recorder), u32, C.POINTER(Port)]
L.recorder_free.argtypes = [C.POINTER(Recorder)]
L.fnx_v4_open.argtypes = [C.c_void_p] * 3
L.fnx_v4_backend.argtypes = [C.c_void_p] * 2
L.fnx_v4_close.argtypes = [C.c_void_p]
KIND = {lib.EPROGRAM: 'wrong', lib.EUNSUITABLE: 'unsuitable'}
NOT_HERE = ('nessun X evita le pause',                          # of `scambio_massimo`, which chooses X before the compiler: it is not the loader
            'il core {n} costruito non ha la memo')          # the Python loader has already refused, from the limits; ours has only this one
FIRED = collections.Counter()
NOW = os.path.join(programs.BUILD, f'loader-{os.getpid()}-')


# ---------------------------------------------------------------- the two loaders
def sizes_of(doc, lim, **other):
    """what the machine says of itself"""
    g = lambda k, d: doc[k] if type(doc.get(k)) is int and doc[k] >= 0 else d
    s = dict(L=g('L', 3), NX=g('NX', 1), NY=g('NY', 1), W=min(g('W', 1), 0xffff), DP=2, P=carica4.P, **dict(carica4.LIMITI, **lim))
    s.update(other)
    return s


def starts_equal(p):
    """masters, copies and mailboxes start from the same value: with the function of the model, on a machine that has only the values that are not 0"""
    m = MV.Macchina.__new__(MV.Macchina)
    m.p, m.in_corsa = p, False
    m.fpga = [types.SimpleNamespace(j=0, V=collections.defaultdict(lambda: collections.defaultdict(int)),
                                    K=collections.defaultdict(lambda: collections.defaultdict(lambda: [0, 0]))) for _ in range(p.F)]
    for (f, c), k in p.core.items():
        for r, v in k['init']:
            m.fpga[f].V[c][r] = v
        for q, v in k['cassetta']:
            m.fpga[f].K[c][q][0] = v
    for n in p.registri:
        m.leggi_registro(n)
    for n, x in p.uscite.items():                               # an output that is a constant fits in its width
        if not any(tuple(q) in p.scritti for q in x['parole']):
            m._valore(n, x['parole'], x['w'], 0)


def python(doc, istr, s):
    """('wrong' | 'unsuitable', text) or ('good', [{address: word}], [warnings])"""
    lim = {k: s[k] for k in carica4.LIMITI}
    try:
        p = MV.Programma(doc, istr)
        starts_equal(p)
    except MV.ErroreV4 as e:
        return 'wrong', str(e)
    real = MV.Programma
    MV.Programma = lambda *_a: p
    try:
        car = carica4.Caricatore(doc, istr, lim)
        fields = [(('L', 8), ('NX', 8), ('NY', 8), ('W', 16), ('CP', 16)), (('CN', 8), ('NLOT', 8), ('NAG', 16), ('XF', 16), ('NRIGHE', 16)),
                  (('NRAC', 16), ('NCON', 16), ('P', 16), ('DT', 8), ('DP', 8))]

        def reads(a):
            if a >> 31:
                v = at = 0
                for n, b in fields[(a & 31) - 18]:
                    v |= s[n] << at
                    at += b
                return v
            return 0 if s['SENZA_MEM'] >> (a >> 20) & 1 else s['W']
        car.controlla_misure(reads)
    except carica4.NonAdatto as e:
        return 'unsuitable', str(e)
    finally:
        MV.Programma = real
    out = []
    for f in range(p.F):
        w = car.scritture(f)
        out.append(dict(w))
        assert len(out[-1]) == len(w)
    return 'good', out, car.avvisi


def packed(s):
    return ((u64 * 3)(s['L'] | s['NX'] << 8 | s['NY'] << 16 | s['W'] << 24 | s['CP'] << 40,
                      s['CN'] | s['NLOT'] << 8 | s['NAG'] << 16 | s['XF'] << 32 | s['NRIGHE'] << 48,
                      s['NRAC'] | s['NCON'] << 16 | s['P'] << 32 | s['DT'] << 48 | s['DP'] << 56))


def ours(path, s, fpgas=8, odd_one=0, errors=0, raw=False, fail=0, exhausted=0, later=None, order=None):
    """like `python`; with `raw` the errors stay errors, and `fail` is the request of memory that is refused. `order`: a list that gets, for each FPGA, all that
    has been written, one word after the other; without it no word may be written twice"""
    before = lib.live.value
    r, port, v, b = Recorder(sizes=packed(s), no_memory=s['SENZA_MEM'], odd_one=odd_one, errors=errors, lane=s.get('lane', 0)), Port(), C.c_void_p(), lib.Backend()
    L.recorder_port(C.byref(r), fpgas, C.byref(port))
    assert L.fnx_v4_open(C.byref(v), C.byref(port), None) == 0
    L.fnx_v4_backend(v, C.byref(b))
    rt = None
    alloc.value, exhaust.value = fail, exhausted
    try:
        try:
            rt = lib.Rt(path, b)
        except lib.LibError as e:
            if raw:
                raise
            assert e.code in KIND, e
            assert not any(r.n), 'something has been written of a program that was refused'
            return KIND[e.code], e.text
        if later:
            r.sizes, r.lane = packed(later), later.get('lane', 0)
        try:
            rt.load()
        except lib.LibError as e:
            e.text += f' ({r.resets} resets)'
            raise
        assert r.resets == 1, f'{r.resets} resets to open and load, instead of one: nobody knows how the machine was left'
        warnings = L.fnxrt_warnings(rt.r).decode()
        out = []
        for f in range(8):
            w = dict(zip(r.address[f][:r.n[f]], r.word[f][:r.n[f]]))
            if order is not None:
                order.append(list(zip(r.address[f][:r.n[f]], r.word[f][:r.n[f]])))
            else:
                assert len(w) == r.n[f], f'FPGA {f}: a word written twice'
            if w:
                out.append(w)
        return 'good', out, [x for x in warnings.split('\n') if x]
    finally:
        alloc.value = exhaust.value = 0
        if rt:
            rt.close()
        L.fnx_v4_close(v)
        L.recorder_free(C.byref(r))
        assert lib.live.value == before, 'memory not given back'


def english(w):
    """a warning of the Python loader as ours says it"""
    for a, b in ((r'ingresso (.*), parola (\d+): nessun core la usa', r'input \1, word \2: no core uses it'),
                 (r'FPGA (\d+): (\d+) voci di agenda in un periodo di (\d+): pause di continuo', r'FPGA \1: \2 entries of agenda in a period of \3: it pauses all the time'),
                 (r'FPGA (\d+): (\d+) cicli di consegna in un periodo di (\d+): pause di continuo', r'FPGA \1: \2 cycles of delivery in a period of \3: it pauses all the time'),
                 (r'FPGA (\d+): fino a (\d+) cicli di consegna in un periodo di (\d+), con .*',
                  r'FPGA \1: up to \2 cycles of delivery in a period of \3, with streamed inputs or batches ahead of time: it may pause')):
        if re.fullmatch(a, w, re.S):
            return re.sub('[\x00-\x1f]', '?', re.sub(a, b, w, flags=re.S))
    raise AssertionError(f'a warning without its English text: {w}')


def malformed(doc):
    names = doc.get('condizioni', [])
    return type(names) is not list or any(type(x) is not str for x in names) or any(not 1 <= x['w'] <= 1 << 24 for x in doc['ingressi'].values())


def compare(name, doc, istr, s, reference=python, write=programs.write, **k):
    """the outcome of both; raises if they differ. What differs on purpose:
    - with two Vcycles in flight (voli = 2) our loader looks no further: it says at once that it only handles one
    - the names of the conditions must be a list of texts, and an input at least 1 bit wide and at most 2^24: the Python loader takes anything
    - the steps of the collection and of the delivery have 4 words each and may use fewer: ours writes them all, the others at 0"""
    try:
        big = max(x['w'] for x in doc['ingressi'].values()) > 1 << 24
    except (TypeError, KeyError, AttributeError, ValueError):
        big = False
    a = ('too big for Python',) if big else reference(doc, istr, s)     # it makes the list of the words of an input
    with tempfile.TemporaryDirectory(prefix='host-v4-') as d:
        path = os.path.join(d, 'p')
        write(path, doc, istr)
        b = ours(path, s, **k)
    if doc.get('voli') == 2 and b == ('unsuitable', 'voli = 2: this library only handles 1'):
        return 'two in flight'
    if a[0] == 'too big for Python' and b[0] in ('wrong', 'unsuitable'):
        return a[0]
    if a[0] in ('good', 'unsuitable') and b[0] == 'wrong' and malformed(doc):
        return 'malformed'
    assert a[0] == b[0], f'{name}: the Python loader says {a[:2] if a[0] != "good" else "good"}, ours {b[:2] if b[0] != "good" else "good"}'
    if a[0] != 'good':
        return a[0]
    assert len(a[1]) == len(b[1]), f'{name}: {len(b[1])} FPGAs written instead of {len(a[1])}'
    for f, (x, y) in enumerate(zip(a[1], b[1])):
        if x == y:
            continue
        for w in set(y) - set(x):
            used = {8 + carica4.Z_RACCOLTA: 33 + 18 * s['CN'], 8 + carica4.Z_CONSEGNA: 10 + 28 * s['CN']}.get(w >> 28, 256)
            assert (w & 3) * 64 >= used and w & ~3 in x and y[w] == 0, f'{name}, FPGA {f}: {w:08x} = {y[w]:x} is extra'
        for w in x:
            assert w in y and x[w] == y[w], f'{name}, FPGA {f}: {w:08x} should be {x[w]:x}, it is {y.get(w, -1):x}'
    assert sorted(map(english, a[2])) == sorted(b[2]), f'{name}: warnings {a[2]} {b[2]}'
    return 'good'


# ---------------------------------------------------------------- changing one thing at random
def paths(x, at=()):
    """all the values of a document, with the way to reach them"""
    out = [at]
    for k, y in x.items() if isinstance(x, dict) else enumerate(x) if isinstance(x, list) else ():
        out += paths(y, at + (k,))
    return out


def change(doc, r):
    """one thing, chosen first by its kind (so that a rare field is as likely as those of a long list)"""
    kinds = collections.defaultdict(list)
    for p in paths(doc):
        if p and p[0] not in ('derivati', 'statistiche', 'pacchi') and 'fine' not in p and 'fine_invio' not in p:
            kinds[tuple('*' if isinstance(k, int) or i == 1 and p[0] in ('registri', 'uscite', 'ingressi', 'memorie') else k for i, k in enumerate(p))].append(p)
    p = r.choice(kinds[r.choice(sorted(kinds))])
    x = doc
    for k in p[:-1]:
        x = x[k]
    k, v = p[-1], x[p[-1]]
    how = r.random()
    if isinstance(x, list) and how < .15:
        x.insert(k, copy.deepcopy(v))
    elif how < .3:
        del x[k]
    elif isinstance(v, int) and how < .9:
        other = [q for q in kinds[tuple('*' if isinstance(q, int) or i == 1 and p[0] in ('registri', 'uscite', 'ingressi', 'memorie') else q for i, q in enumerate(p))]]
        y = doc
        for q in r.choice(other):
            y = y[q]
        x[k] = r.choice([v + 1, v - 1, v + 2, v ^ 1, v * 2, 0, 1, -1, y, y, y, 255, 256, 2047, 2048, 4095, 65535, 65536, 1 << 31, 1 << 40, r.randrange(4096)])
    elif isinstance(v, str) and how < .9:
        x[k] = r.choice(['host', 'stato', 'ingresso', 'uscita', 'fermata', 'zzz', *list(doc.get('registri', {}))[:3], *list(doc.get('uscite', {}))[:3], 0, 1])
    elif isinstance(v, (list, dict)) and v and how < .6:
        if isinstance(v, list):
            r.shuffle(v)
        else:
            v.pop(r.choice(sorted(v)))
    else:
        x[k] = r.choice([None, 0, 1, [], [0], [[0, 0]]] if isinstance(v, list) else [None, 0, 1, 'x', {}] if isinstance(v, dict) else [None, 'x', [], {}, [0]])


def change_code(istr, r, tab=programs.denso4.TAB):
    istr = {k: list(w) for k, w in istr.items()}
    full = [k for k in istr if istr[k]]
    if not full:
        return istr
    w = istr[r.choice(full)]
    i, how = r.randrange(len(w)), r.random()
    try:
        name, v = MV.ISA.decodifica(tab, w[i])
    except MV.ISA.ErroreISA:                                    # the change before this one
        return istr
    if how < .2:
        w[i] ^= 1 << r.randrange(64)
    elif how < .3:
        w.insert(i, w[r.randrange(len(w))])
    elif how < .4:
        del w[i]
    elif how < .5:
        k = r.randrange(len(w))
        w[i], w[k] = w[k], w[i]
    else:
        k = r.choice(sorted(v))
        v[k] = r.choice([v[k] + 1, v[k] - 1, v[k] ^ 1, 0, 1, 1791, 1792, 2047, r.randrange(2048), r.randrange(65536)])
        try:
            w[i] = MV.ISA.codifica(tab, name, **v)
        except MV.ISA.ErroreISA:
            w[i] ^= 1 << r.randrange(64)
    return istr


# ---------------------------------------------------------------- the jobs
CHANGES = [('CN', 1), ('CN', 2), ('CN', 5), ('CN', 9), ('CN', 0), ('NLOT', 4), ('NLOT', 65), ('NAG', 8), ('XF', 2), ('XF', 8), ('XF', 3), ('NRIGHE', 6), ('NRAC', 9),
           ('NCON', 9), ('DT', 3), ('DT', 0), ('DT', 12), ('DP', 9), ('CP', 4), ('CP', 512), ('P', 5), ('W', -1), ('W', 1), ('L', 1), ('NX', 1), ('NY', 1),
           ('SENZA_MEM', 1), ('SENZA_MEM', 0xffff)]


def job(x):
    """(kind, name, document, instructions, limits, seed or change) -> (kind, outcome or None, error)"""
    kind, name, doc, istr, lim, how = x
    with open(f'{NOW}{os.getpid()}', 'w') as f:                 # if the library kills the process, this says with what
        f.write(f'{kind} {name} {how}')
    try:
        if kind == 'good':
            out = compare(name, doc, istr, sizes_of(doc, lim))
            assert out == 'good' or name.startswith('circuit') and istr and doc['Rn'] != carica4.RN, f'{name}: a good program, both say {out}'
        elif kind == 'sizes':
            s = sizes_of(doc, lim)
            k, v = how
            s[k] = s[k] + v if k in ('W', 'L', 'NX', 'NY') else v
            out = compare(f'{name}, {k} = {s[k]}', doc, istr, s)
        elif kind == 'edges':
            out = compare(name, doc, istr, sizes_of(doc, lim))
            assert out == how, f'{name}: both say {out}'
        elif kind == 'storms':
            out = None
            for doc, istr, lim, wanted in storm(how):
                got = compare(f'{name}, {lim}', doc, istr, sizes_of(doc, lim))
                assert got == (wanted or got), f'{name}, {lim}: both say {got}'
                out = out or got
            if not out:
                return kind, 'no program', None, dict(FIRED)
        elif kind in ('images', 'pieces', 'both'):
            out = filled(name, doc, istr, lim, random.Random(f'{kind} {name}'), kind)
        elif kind == 'rules':
            out = compare(name, doc, istr, sizes_of(doc, lim))
        elif kind == 'broken':
            r = random.Random(f'{name} {how}')
            doc, grid = json.loads(json.dumps(doc)), (doc['NX'], doc['NY'])
            for _ in range(r.choice([1, 1, 1, 2])):
                if r.random() < .3:
                    istr = change_code(istr, r)
                elif all(type(doc.get(k)) is dict for k in ('registri', 'uscite', 'ingressi', 'memorie')):       # the change before may have broken them
                    change(doc, r)
            out = compare(f'{name}, change {how}', doc, istr, sizes_of(doc, lim, NX=grid[0], NY=grid[1]))      # the machine has the cores of before
        return kind, out, None, dict(FIRED)
    except AssertionError as e:
        return kind, None, f'{kind} {name} {how}: {e}', dict(FIRED)
    except Exception as e:                                      # noqa: BLE001  (the name of the program is needed)
        return kind, None, f'{kind} {name} {how}: {type(e).__name__} {e}', dict(FIRED)


def edges():
    """(name, document, instructions, limits, outcome): the limits one by one, on both sides"""
    import prove_v4
    I, Z = prove_v4.I, (0, 0)
    par = dict(voli=1, Rnd=0, L=3, NX=1, NY=1)

    def one(name, out, core, istr=None, lim=None, **k):
        doc, w = prove_v4.doc_a_mano(core, **dict(par, **k))
        return name, doc, istr or w, lim or {}, out
    S = lambda t, slot: (t, I('XSEND', a=600, slot=slot))
    memory = dict(memorie=dict(m=dict(fpga=0, core=0, base=0, w=16, parole_per_voce=1, profondita=4)))
    yield one('a memory that nobody uses, in a core without', 'unsuitable', {Z: []}, lim=dict(SENZA_MEM=1), **memory)
    yield one('no memory, in a core without', 'good', {Z: []}, lim=dict(SENZA_MEM=1), memorie={})
    for n, out in ((4096, 'good'), (4097, 'unsuitable')):
        yield one(f'{n} instructions', out, {Z: []}, {Z: [I('SET', rd=600, v=1)] * n}, vcpl=5000, P=8192)
    for v, out in ((3, 'good'), (2, 'unsuitable')):
        yield one(f'L = {v}', out, {Z: []}, L=v)
    for v, out in ((65535, 'good'), (65536, 'unsuitable')):
        yield one(f'VCPL {v}', out, {Z: []}, vcpl=v)

    def outputs(n, **k):                                        # n outputs, one word and one batch each, all from the same slot
        return dict(uscite={f'o{i}': dict(w=16, parole=[[0, 0, 600]]) for i in range(n)},
                    lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=1, uscita=[f'o{i}', 0])]) for i in range(n)], **k)
    for v, out in ((40, 'good'), (39, 'unsuitable')):
        yield one(f'40 steps of collection in {v} cycles', out, {Z: [(0, I('SET', rd=600, v=7)), S(3, 1)]}, vcpl=v, **outputs(40))
    for n, out in ((64, 'good'), (65, 'unsuitable')):
        yield one(f'{n} batches', out, {Z: [(0, I('SET', rd=600, v=7)), S(3, 1)]}, vcpl=200, **outputs(n))

    # what the end of a period leaves behind delays the next one: at most 5 values in a queue in the first period, 12 from then on
    late = {(0, 0): [S(t, t) for t in range(12)], **{(0, c): [S(52 + t, 7 + 5 * c + t) for t in range(5)] for c in (1, 2, 3)}}
    for n, out in ((16, 'good'), (8, 'unsuitable')):
        yield one(f'a queue that fills after the first period, room for {n}', out, late, lim=dict(CN=1, XF=n), NX=2, NY=2, vcpl=60, memorie={},
                  core_extra={Z: dict(init=[[700 + i, 0] for i in range(27)])}, uscite=dict(o=dict(w=16 * 27, parole=[[0, 0, 700 + i] for i in range(27)])),
                  lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=i, uscita=['o', i]) for i in range(27)])])

    def inputs(n, cores, one_batch=True, **k):                  # n words of input, each to its place
        z = [dict(ingresso=['i', q], posti=[[q % cores, q // cores]]) for q in range(n)]
        return dict(ingressi=dict(i=dict(w=16 * n)), lotti=[dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=x) for x in ([z] if one_batch else [[y] for y in z])], **k)
    many = {(0, c): [] for c in range(36)}
    LLD, LST = I('LLD', rd=601, a=600, base=0), I('LST', a=600, b=600, c=600, base=0)
    for what in (LLD, LST):
        code = {Z: [(0, I('SET', rd=600, v=0)), (3, what)]}
        yield one('an instruction on a memory that is not there', 'unsuitable', code, lim=dict(SENZA_MEM=1), memorie={})
        yield one('the same with the memory', 'good', code, memorie={})
    for v, out in ((199, 'good'), (200, 'wrong')):
        x = inputs(1, 1, vcpl=200)
        x['lotti'][0]['scadenza'] = v
        yield one(f'deadline {v} of 200', out, {Z: []}, **x)
    for to, out in (([0, 1, 2, 'host'], 'good'), ([0, 1, 0, 'host'], 'wrong')):
        yield one(f'conditions to {to}', out, {Z: [(0, I('SET', rd=600, v=0)), S(3, 1)], (1, 0): [], (2, 0): []}, F=3,
                  lotti=[dict(tipo='fermata', da=0, a=a, voci=[dict(casella=1)]) for a in to])
    # 24 cores that send to the core after them for 100 cycles: 4,800 places of the network; then two of them meet
    row = {(0, c): [(t, I('SEND', a=600, rd=1792 + t, core=(c + 1) % 24)) for t in range(100)] for c in range(24)}
    yield one('a crowded network', 'good', row, NX=24, vcpl=300)
    for t, out in ((100, 'good'), (5, 'wrong')):                # with one of the first messages: the places that were there before the set grew
        yield one(f'a message that meets another one at {t}', out, row | {(0, 25): [(t, I('SEND', a=600, rd=1792 + 200, core=1))]}, NX=24, NY=2, vcpl=300)
    for v in (39, 40):                                          # a word that goes to 36 places of a core: 36 steps + 4 cycles, one over the period and equal
        yield one(f'40 cycles of delivery in a period of {v}', 'good', {Z: [], (1, 0): [(0, I('SET', rd=600, v=0)), S(3, 1)]}, F=2, Cp=64, vcpl=v,
                  registri=dict(r=dict(w=16, padrone=[[1, 0, 700]], copie=[])),
                  lotti=[dict(tipo='stato', da=1, a=0, scadenza=30, voci=[dict(casella=1, stato=['r', 0], posti=[[0, i] for i in range(36)])])])
    yield one('a name with a new line', 'good', {Z: []}, ingressi={'a\nb': dict(w=16)}, Cp=16)
    for v, out in ((15, 'good'), (16, 'wrong')):
        yield one(f'a constant output, {v}', out, {Z: []}, uscite=dict(o=dict(w=4, parole=[[0, 0, 700]])), core_extra={Z: dict(init=[[700, v]])})
    for n, out in ((8160, 'good'), (8161, 'unsuitable')):
        yield one(f'a batch of {n} words', out, many, NX=6, NY=6, Cp=256, vcpl=3000, **inputs(n, 36))
    for n, out in ((256, 'good'), (257, 'unsuitable')):
        yield one(f'{n} places of a mailbox', out, {Z: []}, Cp=300, vcpl=600, **inputs(n, 1))
    for n, out in ((9, 'good'), (8, 'unsuitable')):
        yield one(f'9 steps of delivery, room for {n}', out, {Z: []}, lim=dict(NCON=n), Cp=16, **inputs(9, 1))
        yield one(f'9 rows, room for {n}', out, {Z: []}, lim=dict(NRIGHE=n), Cp=16, **inputs(9, 1, False))
        yield one(f'9 entries of agenda, room for {n}', out, {Z: []}, lim=dict(NAG=n), Cp=16, **inputs(9, 1, False))
        yield one(f'9 steps of collection, room for {n}', out, {Z: [(0, I('SET', rd=600, v=7)), S(3, 1)]}, lim=dict(NRAC=n), vcpl=60, **outputs(9))


def storm(seed):
    """[(sizes, outcome)] of a program: every size at what is needed, and one step under"""
    r = random.Random(f'storm {seed}')
    try:
        doc, istr = programs.storm(r)
    except programs.denso4.NonSta:
        return
    lim = dict(CN=r.randint(1, 8), DT=r.choice([1, 2, 3, 5, 12]), NRIGHE=4096, NLOT=64, XF=32768)
    try:
        c = carica4.Caricatore(doc, istr, dict(carica4.LIMITI, **lim))
    except (MV.ErroreV4, carica4.NonAdatto):                    # too many batches for any machine, or a period too short
        yield doc, istr, lim, None
        return
    longest = lambda x: max(map(len, x.values()), default=0)
    rows = lambda x: max(sum(y.righe * c.p.Q for y in z) for z in x.values())
    need = dict(NAG=longest(c.agenda), NRAC=longest(c.raccolta), NCON=longest(c.consegna), NRIGHE=max(rows(c.arrivi), rows(c.partenze)),
                NLOT=max(longest(c.arrivi), longest(c.partenze)), CP=1 + max((x for *_y, x in c._posti()), default=-1), XF=2)
    while need['XF'] < max(c.picco.values()):
        need['XF'] *= 2
    yield doc, istr, dict(lim, **need), 'good'
    for k, v in need.items():
        less = v // 2 if k == 'XF' else v - 1
        if less >= (2 if k == 'XF' else 0):
            yield doc, istr, dict(lim, **need) | {k: less}, 'unsuitable'


def filled_words(name, new, contents, words, s, write):
    """`new`: a program with images (`contents`, as `programs.with_images` gives them), or with memories cut in pieces; `words`: for each FPGA those that the Python
    loader writes for the same program without images and with its memories whole. Ours writes them, each once, and then the images over the zeros of the memories:
    each word once, where `split_memories.place` says, and nothing else"""
    order = []
    with tempfile.TemporaryDirectory(prefix='host-v4-') as d:
        write(os.path.join(d, 'p'), new)
        got = ours(os.path.join(d, 'p'), s, order=order)
    assert got[0] == 'good', f'{name}: ours says {got[:2]!r:.300}'
    assert len(got[1]) == len(words), f'{name}: {len(got[1])} FPGAs written instead of {len(words)}'
    want = [{} for _ in words]
    for n, entries in contents.items():
        for i, v in enumerate(entries):
            for q in range(new['memorie'][n]['parole_per_voce']):
                x, a = MV.split_memories.place(new['memorie'][n], i, q)
                a |= x['core'] << 20 | 1 << 18
                assert words[x['fpga']][a] == 0 and a not in want[x['fpga']], f'{name}: the test itself is wrong at {a:08x}'
                want[x['fpga']][a] = v >> 16 * q & 0xffff
    for f, (plain, image) in enumerate(zip(words, want)):
        first = order[f][:len(order[f]) - len(image)]
        there = dict(first)
        assert len(there) == len(first) and all(there.get(k) == v for k, v in plain.items()), f'{name}, FPGA {f}: the words before the images are not those of the Python loader'
        assert not any(v for k, v in first if k not in plain), f'{name}, FPGA {f}: a word that the Python loader does not know, and it is not 0'
        last = order[f][len(first):]
        assert len(dict(last)) == len(last) and dict(last) == image, f'{name}, FPGA {f}: the images: {len(last)} words, {len(image)} wanted; different ' \
            f'{[(hex(k), v, image.get(k)) for k, v in last if image.get(k) != v][:3]}'
    return got


def filled(name, doc, istr, lim, r, kind):
    """a program that both load, then the same with images, with memories cut in pieces, or both. The Python loader still refuses those"""
    s = sizes_of(doc, lim)
    plain = python(doc, istr, s)
    assert plain[0] == 'good' and compare(name, doc, istr, s) == 'good', f'{name}: as it was, both say {plain[:2]}'
    new, contents = doc, {}
    if kind != 'images':
        new = programs.cut_in_place(new, r) if r.random() < .3 else programs.cut_and_mixed(new, r, s['SENZA_MEM'])
        if new is None:
            return 'nothing to cut'
        MV.Programma(new, istr)                                 # it is a right program
        refused(name, new, istr, lim, MV.split_memories.SplitError, 'here it is not supported')
    if kind != 'pieces':
        new = narrow(new, r)
        new, contents = programs.with_images(new, r)
        p = MV.Programma(new, istr, images=True)
        refused(name, new, istr, lim, MV.ErroreV4, 'immagin')
        good = carica4.Caricatore(doc, istr, dict(carica4.LIMITI, **lim))
        opened = copy.copy(good)
        opened.p = p                                            # opened by somebody who knows of images
        for what, f in (('the memories', lambda: p.memorie), ('the words', lambda: opened.scritture(0)), ('the block for the C++ model', lambda: opened.blocco()),
                        ('another image in a program without', lambda: good.p.load_image(min(doc['memorie']), 'none'))):
            try:
                f()
            except (MV.ErroreV4, carica4.NonAdatto) as e:
                assert 'immagin' in str(e), f'{name}, {what}: {e}'
            else:
                raise AssertionError(f'{name}, with images: Python goes on, {what}')
    filled_words(name, new, contents, plain[1], s, lambda path, d: programs.write(path, d, istr))
    cores = lambda memories: {y['core'] for x in memories.values() for y in x.get('pezzi', [x])}
    without = max(cores(new['memorie']) - cores(doc['memorie']) or cores(new['memorie']))       # better one that only the host uses
    if without < 64:                                            # a core built without its memory
        try:
            with tempfile.TemporaryDirectory(prefix='host-v4-') as d:
                programs.write(os.path.join(d, 'p'), new, istr)
                got = ours(os.path.join(d, 'p'), dict(s, SENZA_MEM=s['SENZA_MEM'] | 1 << without))
        except lib.LibError as e:
            got = e.code, e.text
        assert got[0] == 'unsuitable', f'{name}: core {without} has no memory, and ours says {got[:2]!r:.300}'
    return 'loaded, ' + ('across FPGAs' if any(len({y['fpga'] for y in x.get('pezzi', ())}) > 1 for x in new['memorie'].values()) else 'in one FPGA')


def narrow(doc, r):
    """the widths of some memories are not a multiple of 16: no word written by the loader depends on them, and the last slice of an image is shorter"""
    return dict(doc, memorie={n: dict(x, w=x['w'] - r.choice([0, 1, 4, 15])) for n, x in doc['memorie'].items()})


def refused(name, new, istr, lim, error, text):
    try:
        carica4.Caricatore(new, istr, dict(carica4.LIMITI, **lim))
    except error as e:
        assert text in str(e), f'{name}: {e}'
    else:
        raise AssertionError(f'{name}: Python goes on')


def machine():
    """(name, error or None)"""
    from lib import EBACKEND, EMACHINE, EMEMORY, EUNSUITABLE
    doc, istr, lim = next((d, i, m) for n, d, i, m in programs.sources(4) if d['F'] == 3 and d['Rn'] == carica4.RN)
    s, out = sizes_of(doc, lim), []

    def says(name, code, text, **k):
        with tempfile.TemporaryDirectory(prefix='host-v4-') as d:
            programs.write(os.path.join(d, 'p'), doc, istr)
            try:
                got = ours(os.path.join(d, 'p'), s, raw=True, **k)
            except lib.LibError as e:
                got = e.code, e.text
            out.append((name, None if got[0] == code and text in str(got[1]) else f'{name}: {got[:2]!r:.300}'))
    says('three FPGAs', 'good', '')
    says('two FPGAs', EUNSUITABLE, 'the program wants 3 FPGAs, 2 are open', fpgas=2)
    for f in (1, 2, 3):
        says(f'FPGA {f - 1} is different', EUNSUITABLE, 'different sizes', odd_one=f)
    says('FPGA 3 is different, but nobody uses it', 'good', '', odd_one=4)
    says('an error that does not go away: one reset to open and three attempts to load', EMACHINE, '(4 resets)', errors=1)
    says('an error after the load', EMACHINE, 'a command while it was running', errors=1)
    says('another core after opening', EBACKEND, 'the core is not the one of when the program was opened', later=dict(s, DP=s['DP'] + 1))
    n = 0
    while True:                                                 # one request of memory refused at a time, then all those after it too
        n += 1
        done = []
        for exhausted in (0, 1):
            with tempfile.TemporaryDirectory(prefix='host-v4-') as d:
                path = os.path.join(d, 'p')
                programs.write(path, doc, istr)
                try:
                    ours(path, s, raw=True, fail=n, exhausted=exhausted)
                    done.append(True)
                except lib.LibError as e:
                    done.append(False)
                    if e.code != EMEMORY:
                        out.append((f'request {n}', f'request {n} of memory refused: {e.code} {e.text}'))
        if all(done):
            break
    out.append(('requests of memory refused one at a time', None if n > 30 else f'only {n} requests of memory'))
    print(f'machine: {len(out)} cases, {n - 1} requests of memory refused one at a time')
    return [e for _n, e in out if e]


def many(x):
    return [job(y) for y in x]


def batched(x, n):
    x = iter(x)
    while y := list(itertools.islice(x, n)):
        yield y


def spy():
    """counts, for each `esige` and `chiede` of the two files, how many times it has refused something"""
    def around(module, f):
        real = getattr(module, f)

        def g(cond, text):
            if not cond:
                FIRED[f'{os.path.basename(module.__file__)}:{sys._getframe(1).f_lineno}'] += 1
            real(cond, text)
        setattr(module, f, g)
    around(MV, 'esige')
    around(carica4, 'chiede')


def all_checks():
    import ast
    out = {}
    for m, f, classes in ((MV, 'esige', ('Programma',)), (carica4, 'chiede', ('Caricatore',))):
        for c in ast.walk(ast.parse(open(m.__file__).read())):
            if isinstance(c, ast.ClassDef) and c.name in classes:
                for x in ast.walk(c):
                    if isinstance(x, ast.Call) and getattr(x.func, 'id', '') == f:
                        out[f'{os.path.basename(m.__file__)}:{x.lineno}'] = ast.unparse(x)[:110]
    return out


def jobs(a):
    return (x for x in all_jobs(a) if not a.only or x[0] in a.only)


def all_jobs(a):
    small = []
    for name, doc, istr, lim in programs.sources(a.programs) if not a.only or {'good', 'sizes', 'images', 'pieces', 'both', 'broken'} & set(a.only) else ():
        yield 'good', name, doc, istr, lim, None
        n = sum(map(len, istr.values())) + 40 * len(doc['lotti'])
        if n < 1500 and doc['NX'] * doc['NY'] * doc['F'] <= 24 and doc['W'] <= 2048:
            small.append((name, doc, istr, lim))
            if len(small) <= a.programs:
                for c in CHANGES:
                    yield 'sizes', name, doc, istr, lim, c
                if doc['memorie'] and not doc.get('derivati') and doc['Rn'] == carica4.RN:
                    yield 'images', name, doc, istr, lim, None
                    yield 'both', name, doc, istr, lim, None
                if doc['memorie'] and doc['Rn'] == carica4.RN:
                    yield 'pieces', name, doc, istr, lim, None
    for i in range(a.first, a.first + a.storms):
        yield 'storms', f'storm {i}', None, None, None, i
    for name, doc, istr, lim, out in edges():
        yield 'edges', name, doc, istr, lim, out
    for i, (doc, istr) in enumerate(programs.broken_by_hand()):
        for v in (1, 2):
            yield 'rules', f'rule {i} with V = {v}', dict(doc, voli=v) if doc.get('voli') in (1, 2) else doc, istr, {}, None
    for i in range(a.first, a.first + a.broken) if small else ():
        yield ('broken', *small[i % len(small)], i)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--programs', type=int, default=60)
    a.add_argument('--broken', type=int, default=6000)
    a.add_argument('--only', nargs='*', default=[], help='the kinds above')
    a.add_argument('--storms', type=int, default=400)
    a.add_argument('--first', type=int, default=0, help='number of the first broken program and of the first storm: other numbers, other changes')
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    t0, count, bad, fired = time.time(), collections.Counter(), machine() if not a.only or 'machine' in a.only else [], {}
    spy()
    os.makedirs(programs.BUILD, exist_ok=True)
    if 'asan' not in os.environ['FNXRT_LIB']:
        resource.setrlimit(resource.RLIMIT_AS, (3 << 30, 3 << 30))      # a job that wants too much says so instead of taking the others with it
    with concurrent.futures.ProcessPoolExecutor(a.processes, multiprocessing.get_context('fork')) as pool:
        waiting = [pool.submit(many, x) for x in batched(jobs(a), 16)]
        try:
            for w in concurrent.futures.as_completed(waiting):
                for kind, out, error, f in w.result():
                    count[kind, out] += 1
                    fired.update(dict.fromkeys(f, 1))
                    if error:
                        bad.append(error)
        except concurrent.futures.process.BrokenProcessPool:
            bad.append('a process has died; they were at: ' + '; '.join(open(x).read() for x in glob.glob(NOW + '*')))
    for x in glob.glob(NOW + '*'):
        os.remove(x)
    for k in sorted(count, key=str):
        print(f'{k[0]:8} {k[1]}: {count[k]}')
    checks = {k: x for k, x in all_checks().items() if not any(y in x for y in NOT_HERE)}
    never = sorted(set(checks) - set(fired), key=lambda k: (k.split(':')[0], int(k.split(':')[1])))
    print(f'checks of the Python loader that have fired at least once: {len(checks) - len(never)} of {len(checks)}')
    for k in never:
        print(f'  never: {k} {checks[k]}')
    print(f'{time.time() - t0:.0f} s')
    for e in bad[:12]:
        print('DIFFERENT:', e[:500])
    if a.programs >= 60 and not a.first and not a.only:
        bad += [f'never seen: {k}' for k in never]
    print('RIGHT' if not bad else f'WRONG: {len(bad)} differences')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
