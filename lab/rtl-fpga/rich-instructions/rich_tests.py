#!/usr/bin/env python3
"""Proofs of the model and of the compiler (docs/rtl-fpga/rich-instructions/PIANO-LAVORO.md §3). Proof 2, against the circuits, is `rich_circuits.py`; proof 5 is lr10.

    rich_tests.py words|chips|aims|faults|today|files|all [--count N] [--from SEED] [--processes 2]          rc 1 when a proof does not pass

words    1: every instruction with every form of the step, written and read; any other word is refused, or is written back the same
chips    3: random circuits on 1-8 FPGAs, with and without the lane, against the FNX-IR interpreter: `random` of `../multi-fpga/tests.py`, with the new instructions
aims     3 again, with `--more-aims`: never longer than without, and the length is the one of the schedule with those deadlines
faults   4: one thing wrong in a step of a finished program, in `rich.fused`, in the reference machine, in the fast one: seen
today    6: with the steps off, the words and the document of the compiler of today, which runs in a process of its own that knows nothing of this folder
files    the command line and its files, then `rich_model.py`; a file that is not the one written is refused
"""
import argparse
import collections
import concurrent.futures as cf
import contextlib
import hashlib
import io
import json
import multiprocessing
import os
import random
import sys
import tempfile
import time
import types

HERE = os.path.dirname(os.path.abspath(__file__))
MULTI = os.path.join(os.path.dirname(HERE), 'multi-fpga')


class Failed(AssertionError):
    pass


def need(good, *what):
    if not good:
        raise Failed(' '.join(map(str, what))[:400])


def modules():
    """the new compiler and model, and the proofs of today made to use them"""
    sys.path.insert(0, HERE)
    import rich_compile
    import rich_isa
    import rich_model
    from lane import modello_v5
    T = sys.modules.get('multi_tests') or modello_v5.copia_privata(os.path.join(MULTI, 'tests.py'), 'multi_tests')
    sys.modules['multi_tests'] = T
    T.fast_multi = types.SimpleNamespace(Machine=rich_model.Fast)
    return types.SimpleNamespace(C=rich_compile, I=rich_isa, M=rich_model, T=T, CM=rich_compile.CM)


# ------------------------------------------------------------------------------------------------------------------------------------------- 1
def random_fields(r, names, registers):
    v = {}
    for f in names:
        v[f] = r.randrange(registers) if f in ('rd', 'a', 'b', 'c', 'd') else dict(
            k=r.randrange(16), u=0, n=r.randint(1, 65535), v=r.randrange(65536), f=r.randrange(32), slot=r.randrange(65536), base=r.randrange(1 << 15), core=r.randrange(2048),
            posto=r.randrange(256), lo=0, w=1)[f]
    if 'lo' in v:
        v['lo'] = r.randrange(16)
        v['w'] = r.randint(1, 16 - v['lo'])
    return v


def random_step(r, m, name, v):
    w = r.choice([1, 16, r.randint(1, 16)])
    v['fld'] = r.choice(m.I.FIELD_OK[name]), (r.randint(0, 16 - w), w, r.randint(0, 16 - w))
    if name == 'LUT':
        del v['d']


def words_case(seed):
    m, r, seen = modules(), random.Random(f'words {seed}'), collections.Counter()
    I = m.I
    for where, table, write, read, refused, old in ('core', I.paths.TABLE4, I.core_word, I.core_read, I.ISA.ErroreISA, I.TODAY[:2]), ('lane', I.paths.LANE_TABLE, I.lane_word, I.lane_read, I.K.Errore, I.TODAY[2:]):
        for name, x in table.items():
            names, some = list(x.campi) if where == 'core' else list(x[1]), []
            for step in (False, True) if name in I.FIELD_OK else (False,):
                for bit in (False, True) if name == 'MUX' else (False,):
                    for _ in range(12):
                        v = random_fields(r, names, 2048 if where == 'core' else 4096)
                        if step:
                            random_step(r, m, name, v)
                        if bit:
                            v['bit'] = r.randint(1, 15)
                        w = write(table, name, **v)
                        need(read(table, w) == (name, v), where, name, v, read(table, w))
                        if not step and not bit:
                            need(w == old[0](table, name, **v) and old[1](table, w) == (name, v), where, name, 'not the word of today')
                        seen[f'{where}: written and read'] += 1
                        some.append((w, v))
            for w, v in some:
                for x in [w ^ 1 << b for b in range(72)] + [r.getrandbits(72)]:
                    try:
                        n, u = read(table, x)
                    except refused:
                        seen[f'{where}: refused words'] += 1
                        continue
                    need(write(table, n, **u) == x, where, f'{x:018x} is read as {n} {u}, which has another word')
                    seen[f'{where}: other words that are read'] += 1
                wrong = [dict(v, bit=0), dict(v, bit=16), dict(v, fld=('d', (0, 1, 0))), dict(v, fld=None)] + ([dict(v, bit=1)] if name != 'MUX' else [])
                wrong += [dict(v, fld=('a', f)) for f in ((0, 1, 0), (3, 4, 5))] if name not in I.FIELD_OK else \
                         [{**{k: q for k, q in v.items() if k != 'd'}, 'fld': (I.FIELD_OK[name][0], f)} for f in ((-1, 2, 0), (0, 0, 0), (0, 17, 0), (1, 16, 0), (0, 16, 1), (0, 1, 16), (True, 1, 0))]
                wrong += [{**v, 'fld': ('a', (0, 1, 0)), 'd': 1}] if name == 'LUT' else []
                for u in wrong:
                    try:
                        write(table, name, **u)
                    except refused:
                        seen[f'{where}: refused fields'] += 1
                        continue
                    raise Failed(f'{where}: {name} {u} has a word')
    return seen


# ------------------------------------------------------------------------------------------------------------------------------------------- 3
def decoded(m, doc, words, data):
    """[[(cell of `words` or of the lane, place), name, fields]]"""
    I = m.I
    out = [[(at, i), *I.ISA.decodifica(I.paths.TABLE4, w)] for at, ws in words.items() for i, w in enumerate(ws)]
    return out + [[(None, i // 16), *I.K.decodifica(I.paths.LANE_TABLE, int.from_bytes(data[i:i + 16], 'little'))] for i in range(0, len(data), 16)]


def chips_case(seed):
    m, seen = modules(), collections.Counter()
    compile_chip = m.CM.compile_chip

    def counted(*a, **k):
        p = compile_chip(*a, **k)
        for (at, _i), name, v in decoded(m, p.doc, p.words, p.data):
            where = 'lane' if at is None else 'core'
            seen[f'{where}: instructions'] += name != 'NOP'
            if 'fld' in v:
                seen[f'{where}: {name} with a step on {v["fld"][0]}'] += 1
            seen[f'{where}: MUX with a bit'] += 'bit' in v
        return p
    m.CM.compile_chip = counted
    try:
        seen.update(m.T.random_case(seed))
    finally:
        m.CM.compile_chip = compile_chip
    return seen


def aims_case(seed):
    m, seen = modules(), collections.Counter()
    C, CM = m.C, m.CM

    def checked(team, o, placed, count):
        deadline, cycles, tried = C.more_aims(team, o, placed, count)
        short, before = C.CHOOSE(team, o, placed, count)[1:]
        again = list(team.run(CM.length, [(p, (o, placed[p], deadline)) for p in sorted(placed)]))
        need(cycles == max(again) == min(t['cycles'] for t in tried if t['cycles'] is not None) <= short, 'aims:', cycles, again, short)
        need(tried[:len(before)] == before and len({(t.get('aim'), t['part']) for t in tried}) == len(tried), 'aims: tried', tried)
        seen['schedules: ' + ('shorter' if cycles < short else 'the same length, more aims tried' if len(tried) > len(before) else 'nothing more to try')] += 1
        return deadline, cycles, tried
    CM.choose_deadlines = checked
    try:
        seen.update(chips_case(seed))
    finally:
        CM.choose_deadlines = C.CHOOSE
    return seen


# ------------------------------------------------------------------------------------------------------------------------------------------- 4
def compiled(m, seed, lane=None):
    """a small program with steps, and its chip"""
    r = random.Random(f'faults {seed}')
    f, F = m.T.circuits.circuit(seed), r.choice([1, 2, 3])
    o = m.CM.Options(*r.choice([(2, 1), (2, 2), (3, 2)]), 1, [1], r.choice([1, 20]), r.choice([5, 6]), lane=seed % 2 == 1 if lane is None else lane, search=m.T.SHORT)
    try:
        return f, m.CM.compile_chip(f, F, o, keep_dead_state=True)
    except m.CM.CompileError:
        return None


def put(m, p, at, i, name, v):
    """-> (document, words, lane file) with another instruction in that place"""
    I = m.I
    if at is None:
        data = bytearray(p.data)
        data[16 * i:16 * i + 16] = I.K.codifica(I.paths.LANE_TABLE, name, **v).to_bytes(16, 'little')
        return dict(p.doc, corsia_sha256=hashlib.sha256(data).hexdigest()), p.words, bytes(data)
    words = dict(p.words)
    words[at] = [I.ISA.codifica(I.paths.TABLE4, name, **v) if j == i else w for j, w in enumerate(words[at])]
    return p.doc, words, p.data


def other_steps(r, name, v):
    """{what: the instruction with that thing wrong}"""
    out = {}
    if 'fld' in v:
        c, (lo, w, pos) = v['fld']
        for what, f in dict(lo=(lo - 1 if lo + w == 16 and lo else lo + 1, w, pos), w=(lo, w - 1 or 2, pos), pos=(lo, w, pos - 1 if pos + w == 16 and pos else pos + 1)).items():
            if f[0] + f[1] <= 16 and f[1] + f[2] <= 16:
                out[what] = dict(v, fld=(c, f))
        out['no step'] = {k: x for k, x in v.items() if k != 'fld'} | (dict(d=v['a']) if name == 'LUT' else {})
        for other in 'abc' if name == 'LUT' else 'ab' if name != 'SHR' else '':
            if other != c and v[other] != v[c]:             # the same register: another program, but it can be the same value
                out['LUT: the step of another source' if name == 'LUT' else 'the step of another source'] = dict(v, fld=(other, (lo, w, pos)))
    if name == 'MUX':
        out['bit'] = dict(v, bit=v.get('bit', 0) % 15 + 1)
    return out


def equal(m, f, p, seed):
    """does the program still give the values of the chip in the reference machine?"""
    try:
        m.T.compare(f, p, seed, m.T.machine_of(p, seed, ritardo=(p.doc['X'], p.doc['X'])), (3, 2))
    except (m.T.Different, m.T.V5.ErroreV4, m.T.lane.MODEL4.ErroreV4, m.T.V5.Errore):
        return False
    return True


def fast_equal(m, f, p, seed):
    try:
        m.T.fast(f, p, seed, random.Random(seed))
    except (m.T.Different, AssertionError):
        return False
    return True


def faults_case(seed):
    m, r, seen = modules(), random.Random(f'spoil {seed}'), collections.Counter()
    made = compiled(m, seed)
    if made is None:
        return {'refused': 1}
    f, p = made
    if p.doc['isa'] > 100:
        return {'memories with a first content': 1}
    check = lambda doc, words, data: m.CM.verify_multi.check(doc, words, data, p.front.parts, p.first, p.every)[0]
    need(not check(p.doc, p.words, p.data) and equal(m, f, p, seed) and fast_equal(m, f, p, seed), 'the right program is refused')
    new = [x for x in decoded(m, p.doc, p.words, p.data) if 'fld' in x[2] or 'bit' in x[2]]
    if not new:
        return {'programs without a step': 1}
    # in the finished program: always a wrong name
    for (at, i), name, v in r.sample(new, min(6, len(new))):
        for what, u in other_steps(r, name, v).items():
            doc, words, data = put(m, p, at, i, name, u)
            if not check(doc, words, data):                 # two bits that are both 0, for example: x << 6 has six of them
                q = types.SimpleNamespace(doc=doc, words=words, data=data, machine=m.M.load(doc, words, data)[0])
                need(what in ('lo', 'w', 'pos', 'bit') and all(equal(m, f, q, k) for k in range(5)), 'not seen:', what, name, v, u)
                seen['a finished program: another step with the same value'] += 1
                continue
            seen[f'a finished program, {"lane" if at is None else "core"}, {what}: seen'] += 1
    # in the fusion: seen by the values, `fuse.same`; and without it by the names, which are those of the instructions before
    fused, same = m.C.rich.fused, m.C.rich.F.same
    for eyes, function, says in ('values', same, 'does not compute the same'), ('names', lambda *_: True, 'does not compute the chip'):
        q, did = random.Random(f'fusion {seed}'), []

        def spoiled(W):
            W, n = fused(W)
            all_ = [(k, what, x) for k, d in enumerate(W.istr) if m.C.rich.rich(d) for what, x in other_steps(q, 'SHR' if d['nome'] == 'FLD' else d['nome'], d).items()
                    if what != 'no step' or d['nome'] != 'FLD']
            if all_ and not did:
                what = q.choice(sorted({x[1] for x in all_}))
                k, _what, x = q.choice([x for x in all_ if x[1] == what])
                W.istr[k] = x
                did.append(what)
            return W, n
        m.C.rich.fused, m.C.rich.F.same = spoiled, function
        try:
            out = compiled(m, seed)
        except m.M.CheckFailed as e:
            need(did and (says in str(e) or eyes == 'values' and 'does not compute the chip' in str(e)), e)       # hidden on some random values: then the names see it
            seen[f'a wrong fusion, {did[0]}: seen by the ' + (eyes if says in str(e) else 'names, not by the values')] += 1
        else:
            need(not did or all(equal(m, *out, k) for k in range(5)), 'a wrong fusion is not seen', did)
            seen['a fusion with another step with the same value'] += bool(did)
        finally:
            m.C.rich.fused, m.C.rich.F.same = fused, same
    # in the machines: the values are wrong, when somebody looks at them
    right, packed, taken = m.I.stepped, m.I.packed, m.I.taken
    wrong = dict(lo=lambda x, f: right(x, (f[0] ^ 1, *f[1:])), w=lambda x, f: right(x, (f[0], f[1] - 1, f[2])), pos=lambda x, f: right(x, (f[0], f[1], f[2] ^ 1)) & 0xFFFF, none=lambda x, f: x)
    for what, g in wrong.items():
        m.I.stepped = g
        seen[f'reference machine, {what}: ' + ('hidden' if equal(m, f, p, seed) else 'seen')] += 1
    m.I.stepped = right
    other = lambda v: dict(v, fld=(m.I.SOURCES[m.I.SOURCES.index(v['fld'][0]) - 1], v['fld'][1])) if 'fld' in v else v
    for what, g in dict(source=lambda v, *x: taken(other(v), *x), bit=lambda v, a, b, c: taken(v, a, b, c ^ (c << 1 | c >> 1) if v.get('bit') else c)).items():
        m.I.taken = g
        seen[f'reference machine, {what}: ' + ('hidden' if equal(m, f, p, seed) else 'seen')] += 1
    m.I.taken = taken
    for what, bits in dict(source=1 << 16, lo=1 << 12, w=1 << 8, pos=1 << 4, bit=1).items() if not p.doc['memorie'] else ():     # it does not look at addresses: a wrong one is anywhere
        m.I.packed = lambda v, bits=bits: packed(v) ^ (bits if 'fld' in v or bits == 1 else 0)
        seen[f'fast machine, {what}: ' + ('hidden' if fast_equal(m, f, p, seed) else 'seen')] += 1
    m.I.packed = packed
    # a LUT with a step and a function that looks at source d
    luts = [x for x in new if x[1] == 'LUT']
    if luts:
        (at, i), _n, v = r.choice(luts)
        doc = json.loads(json.dumps(p.doc))
        k = next(k for k in (doc['corsie'] if at is None else doc['core']) if (any(a <= i < a + n for a, n in k['posti']) if at is None else (k['fpga'], k['core']) == at))
        k['tabella'][v['f']] ^= 1
        need(check(doc, p.words, p.data), 'a LUT with a step that looks at d: the names do not see it')
        try:
            m.M.load(doc, p.words, p.data)
        except m.M.CheckFailed:
            seen['a LUT with a step that looks at d: refused'] += 1
        else:
            raise Failed('a LUT with a step that looks at d is loaded')
    return seen


# ------------------------------------------------------------------------------------------------------------------------------------------- 6
def program_of(seed, new):
    """hash of document and words; `new`: with this folder and its switch off"""
    if new:
        m = modules()
        CM, T = m.CM, m.T
        m.C.steps(False)
    else:
        need('rich' not in sys.modules, 'this process should not know the new compiler')
        sys.path.insert(0, MULTI)
        import compile_multi as CM
        T = CM.modello_v5.copia_privata(os.path.join(MULTI, 'tests.py'), 'multi_tests')
        CM.compile_lane.modello_v5.CARICA.LIMITI['XF'] = CM.paths.LOADER4.LIMITI['XF'] = 256
    r = random.Random(f'today {seed}')
    f, o = T.circuits.circuit(seed), T.options(r, seed % 2 == 1)
    try:
        p = CM.compile_chip(f, r.choice([1, 2, 3, 4]), o, keep_dead_state=seed % 3 > 0)
    except CM.CompileError as e:
        return 'refused: ' + str(e)[:200]
    return hashlib.sha256(repr((json.dumps(p.doc, sort_keys=True), sorted(p.words.items()), p.data)).encode()).hexdigest()


def today_case(seed):
    got = []
    for new in (False, True):                               # each one in a process that has seen only its own side
        with cf.ProcessPoolExecutor(1, mp_context=multiprocessing.get_context('spawn')) as pool:
            got.append(list(pool.map(program_of, range(20 * seed, 20 * seed + 20), [new] * 20)))
    need(got[0] == got[1], 'programs different from those of today:', [20 * seed + i for i, (a, b) in enumerate(zip(*got)) if a != b])
    return {'the program of today': sum(not x.startswith('refused') for x in got[0]), 'refused, both': sum(x.startswith('refused') for x in got[0])}


# ------------------------------------------------------------------------------------------------------------------------------------------- files
def damaged(m, name, seen):
    """the document, or the words with a right hash, with one thing wrong: refused by `read_files`"""
    with open(name + '.fnxp.json', encoding='utf-8') as h:
        text = h.read()
    with open(name + '.fnxr.bin', 'rb') as h:
        binary = h.read()

    def core(d, **x):
        d['core'][0].update(x)
    more = binary + bytes(16)
    for what, spoil in {'isa of today': lambda d: d.update(isa=5), 'isa_today of nobody': lambda d: d.update(isa_today=6), 'no isa_today': lambda d: d.pop('isa_today'), 'no core': lambda d: d.pop('core'),
                        'no first word': lambda d: d['core'][0].pop('inizio'), 'no number of words': lambda d: d['core'][0].pop('lunghezza'), 'another first word': lambda d: core(d, inizio=1),
                        'fewer words than none': lambda d: core(d, lunghezza=-1), 'too many words': lambda d: core(d, lunghezza=len(binary)), 'a word is text': lambda d: core(d, lunghezza='1'),
                        'words of nobody': lambda d: d.update(bin_sha256=hashlib.sha256(more).hexdigest()), 'no hash': lambda d: d.pop('bin_sha256'), 'three stages': lambda d: d.update(L=3),
                        'no stages': lambda d: d.pop('L')}.items():
        d = json.loads(text)
        spoil(d)
        for end, content in ('.fnxp.json', json.dumps(d).encode()), ('.fnxr.bin', more if what == 'words of nobody' else binary):
            with open(name + '.bad' + end, 'wb') as h:
                h.write(content)
        if not os.path.exists(name + '.bad.fnxc.bin'):
            with open(name + '.bad.fnxc.bin', 'wb'):
                pass
        try:
            m.M.read_files(name + '.bad')
        except m.M.CheckFailed:
            seen['a wrong document: refused'] += 1
        else:
            raise Failed(f'a document with {what} is read')


def files_case(seed):
    m, seen, r = modules(), collections.Counter(), random.Random(f'files {seed}')
    f = m.T.circuits.circuit(seed)
    if seed % 3 == 2:                                       # first contents, as in `random_case`
        f = f.with_images({d['nome']: m.T.images.Image({i: r.getrandbits(d['larghezza']) for i in range(d['profondita'])}, r.random() < .5) for d in f.mems.values()})
    with tempfile.TemporaryDirectory() as d:
        chip, name = os.path.join(d, 'chip.fnx'), os.path.join(d, 'out')
        with open(chip, 'w', encoding='utf-8') as h:
            h.write(f.testo())
        args = [chip, '--fpgas', '2', '--torus', '2x2', '--memories-every', '1', '--seeds', '1', '--exchange', '30', '--L', '5', '--processes', '2', '--work', os.path.join(d, 'work'),
                '--out', name, *(['--lane'] if seed % 2 else [])]
        said = io.StringIO()
        with contextlib.redirect_stdout(said), contextlib.redirect_stderr(said):
            code = m.C.main(args)
        if code:
            return {'refused': 1}
        doc, words, data = m.M.read_files(name)
        p, loader = m.M.load(doc, words, data)
        steps = lambda words, data: sum('fld' in x[2] or 'bit' in x[2] for x in decoded(m, doc, words, data))
        for today in ['--today'], []:                       # the switch is for one compilation only
            with contextlib.redirect_stdout(io.StringIO()):
                need(m.C.main([*args[:-1 - (seed % 2)], os.path.join(d, 'again'), *args[len(args) - seed % 2:], *today]) == 0, 'not compiled again')
            _doc, *got = m.M.read_files(os.path.join(d, 'again'))
            need(steps(*got) == 0 if today else got == [words, data], 'compiled again', today, steps(*got))
            seen['--today, then without it' if not today and steps(words, data) else 'other compilations'] += 1
        try:
            m.M.load(dict(doc, L=3), words, data)
        except m.M.CheckFailed as e:
            need('stages' in str(e), e)
        else:
            raise Failed('three stages are loaded')
        limits = m.T.V5.CARICA.LIMITI, m.T.lane.LOADER4.LIMITI
        need([x['XF'] for x in limits] == [256, 256], 'places of the queue', limits)
        if max(loader.picco.values(), default=0) > 2:
            for x in limits:
                x['XF'] = 2
            try:
                m.M.load(doc, words, data)
            except m.M.CompileError:
                seen['a queue that is too full: refused'] += 1
                seen['a queue that is too full, memories with a first content: refused'] += doc['isa'] > 100
            else:
                raise Failed('a queue that is too full is loaded')
            finally:
                for x in limits:
                    x['XF'] = 256
        damaged(m, name, seen)
        q = m.CM.compile_chip(f, 2, m.CM.Options(2, 2, 1, (1,), 30, 5, lane=bool(seed % 2)))
        need((json.loads(json.dumps(q.doc)), q.words, q.data) == (doc, words, data), 'the files and the program made in memory are different')
        seen['programs written and read'] += 1
        removed = set(q.removed)
        said = io.StringIO()
        try:
            with contextlib.redirect_stdout(said):
                if doc['isa'] < 100:
                    m.M.against_the_chip(chip, name, 12, seed, 5, removed)
                    seen['programs equal to the chip'] += 1
        except m.M.CheckFailed:
            need(any(n.startswith('anticipa/') for n in doc['registri']), 'it does not run')
            seen['programs with early reads: not compared'] += 1
        except m.M.esegui.Diverso as e:
            need('non cambia niente' in str(e), e)
            seen['programs that change nothing: not compared'] += 1
        end = r.choice(['.fnxr.bin', *(['.fnxc.bin'] if seed % 2 and doc['isa'] % 100 == 5 else [])])
        with open(name + end, 'r+b') as h:
            b = h.read(1)
            h.seek(0)
            h.write(bytes([b[0] ^ 1]))
        try:
            m.M.load(*m.M.read_files(name))
        except m.M.CheckFailed:
            seen['a file with a wrong bit: refused'] += 1
        else:
            raise Failed(f'{end} with a wrong bit is read')
        P, wrong, more = (m.T.V5.Programma, (m.T.V5.ErroreV4, m.T.V5.Errore), (data,)) if doc['isa'] % 100 == 5 else (m.T.lane.MODEL4.Programma, m.T.lane.MODEL4.ErroreV4, ())
        try:
            P(dict(doc, isa=m.M.RICH), words, *more)
        except wrong as e:
            need('isa' in str(e), 'refused for something else:', e)
            seen['a reader of today refuses isa 6'] += 1
        else:
            raise Failed('a reader of today takes a program with steps')
    return seen


CASES = {'words': (words_case, 20), 'chips': (chips_case, 1000), 'aims': (aims_case, 300), 'faults': (faults_case, 200), 'today': (today_case, 10), 'files': (files_case, 18)}
NEEDS = {'words': [f'{w}: {x}' for w in ('core', 'lane') for x in ('written and read', 'refused words', 'refused fields', 'other words that are read')],
         'chips': ['programs with the lane', 'programs without the lane', '8 FPGAs', 'memories with a first content, the lane and early reads', *(f'{w}: {x}' for w in ('core', 'lane') for x in (
             'MUX with a bit', 'SHR with a step on a', 'LUT with a step on a', 'LUT with a step on b', 'LUT with a step on c', 'OR with a step on a', 'MUX with a step on a', 'MUX with a step on b'))],
         'aims': ['schedules: shorter', 'schedules: the same length, more aims tried', 'schedules: nothing more to try', 'programs with the lane', 'programs without the lane'],
         'faults': [*(f'a finished program, {w}, {x}: seen' for w in ('core', 'lane') for x in ('lo', 'w', 'pos', 'bit', 'no step', 'the step of another source', 'LUT: the step of another source')),
                    *(f'a wrong fusion, {x}: seen by the {y}' for y in ('values', 'names') for x in ('lo', 'w', 'pos', 'bit', 'no step', 'the step of another source', 'LUT: the step of another source')),
                    'a LUT with a step that looks at d: refused', *(f'reference machine, {x}: seen' for x in ('lo', 'w', 'pos', 'none', 'source', 'bit')),
                    *(f'fast machine, {x}: seen' for x in ('source', 'lo', 'w', 'pos', 'bit'))],
         'today': ['the program of today'], 'files': ['programs written and read', 'programs equal to the chip', 'a file with a wrong bit: refused', '--today, then without it', 'a wrong document: refused', 'a reader of today refuses isa 6',
                                                             'a queue that is too full: refused', 'a queue that is too full, memories with a first content: refused']}


def guarded(a):
    name, seed = a
    try:
        return seed, dict(CASES[name][0](seed)), None
    except Exception as e:                                  # the proof goes on, and fails at the end
        return seed, {}, f'{type(e).__name__}: {str(e)[:500]}'


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('proof', choices=[*CASES, 'all'])
    a.add_argument('--count', type=int)
    a.add_argument('--from', type=int, default=0, dest='first')
    a.add_argument('--processes', type=int, default=2)
    x, bad = a.parse_args(), False
    for proof in CASES if x.proof == 'all' else [x.proof]:
        t, seen, wrong, count = time.time(), collections.Counter(), 0, x.count or CASES[proof][1]
        with cf.ProcessPoolExecutor(x.processes, mp_context=multiprocessing.get_context('spawn'), max_tasks_per_child=50) as pool:
            for seed, s, error in pool.map(guarded, [(proof, s) for s in range(x.first, x.first + count)]):
                seen.update(s)
                if error:
                    wrong += 1
                    print(f'{proof} {seed}: {error}', flush=True)
        for k in sorted(seen):
            print(f'{seen[k]:8d}  {k}')
        missing = [n for n in NEEDS[proof] if not seen[n]]
        print(f'{proof}: {count} cases, {wrong} wrong{f", never happened: {missing}" if missing else ""}; {time.time() - t:.0f} s', flush=True)
        bad |= bool(wrong or missing)
    return bad


if __name__ == '__main__':
    sys.exit(main())
