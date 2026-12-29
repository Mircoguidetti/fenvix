"""All the tests of the core (PROGETTO-runtime.md §7).

  python3 tests/run_tests.py [--asan] [--processes N] [--seeds N] [name ...]

Without names it does them all, split into independent chunks. Every chunk has its own fixed seeds: the result does not depend on the machine.
Exits with 1 if one fails; stops at the first."""
import argparse
import collections
import concurrent.futures as cf
import copy
import ctypes as C
import hashlib
import json
import os
import random
import struct
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)


# ---------------------------------------------------------------------------------------------- JSON and sha256
def check_json(start, a):
    import lib
    V = C.c_void_p

    class Node(C.Structure):
        _fields_ = [('v', C.c_int64), ('next', C.c_uint32), ('n', C.c_uint32), ('key', C.c_size_t), ('type', C.c_uint8)]

    class Doc(C.Structure):
        _fields_ = [('t', V), ('x', C.POINTER(Node)), ('n', C.c_size_t), ('cap', C.c_size_t)]
    parse = lib.L.fnx_json_parse
    parse.argtypes = [C.POINTER(Doc), V, C.c_size_t, C.c_char_p, C.c_size_t]

    def ours(text, after=b'"'):
        """`after`: the byte right after the text, which must not be looked at"""
        t, d, err = C.create_string_buffer(text + after, len(text) + 1), Doc.from_buffer_copy(b'\xa5' * C.sizeof(Doc)), C.create_string_buffer(256)
        e = parse(C.byref(d), t, len(text), err, 256)
        assert (e == 1) == bool(err.value), 'error without a text'
        try:
            if e:
                return None

            def string(start):
                return C.string_at(C.addressof(t) + start).decode()

            def value(i):
                x = d.x[i]
                if x.type < 3:
                    return [None, False, True][x.type]
                if x.type == 3:
                    return x.v
                if x.type in (4, 5):
                    s = C.string_at(C.addressof(t) + x.v, x.n).decode()
                    return int(s) if x.type == 4 else float(s)
                if x.type == 6:
                    assert len(string(x.v).encode()) == x.n
                    return string(x.v)
                children, k = [], i + 1 if x.n else 0
                while k:
                    children.append((string(d.x[k].key) if x.type == 8 else None, value(k)))
                    k = d.x[k].next
                assert len(children) == x.n
                return dict(children) if x.type == 8 else [v for _k, v in children]
            return [value(0)]
        finally:
            lib.L.fnx_json_free(C.byref(d))
            assert not d.x and not d.n

    def refuse(*_a):
        raise ValueError

    def pairs(p):
        return dict(p) if len(dict(p)) == len(p) else refuse()

    def by_python(text):
        try:
            s = text.decode('utf-8')
            v = json.loads(s, object_pairs_hook=pairs, parse_constant=refuse)
        except (ValueError, RecursionError):
            return None

        def ugly(v):                            # Python accepts them: half characters and zeros inside a text
            if isinstance(v, str):
                return '\0' in v or any(0xd800 <= ord(c) < 0xe000 for c in v)
            return any(map(ugly, v)) if isinstance(v, list) else isinstance(v, dict) and any(ugly(k) or ugly(x) for k, x in v.items())
        return None if ugly(v) else [v]
    fixed = ['', ' ', '0', '-0', '01', '-', '1.', '.5', '1e5', '1E+5', '1e', '-1.5e-3', '9223372036854775807', '9223372036854775808',
             '-9223372036854775807', '-9223372036854775808', '-9223372036854775809', '1' * 400, 'NaN', 'Infinity', '-Infinity', 'nul', 'nulls', 'true', 'false', 'null', '[]', '{}',
             '[1,]', '[,1]', '[1 2]', '{"a":1,}', '{"a" 1}', '{a:1}', '{"a":1,"a":2}', '{"a":1,"\\u0061":2}', '{"a":{"b":1,"b":1}}', '[1]x', '"', '"\\"',
             '"\\x"', '"\\u12"', '"\\u12g4"', '"\\ud83d\\ude00"', '"\\ud83d"', '"\\ude00"', '"\\ud83d\\u0041"', '"\\u0000"', '"\\ud800\\udc00\\udbff\\udfff\\uffff\\u07ff\\u0800\\u007f\\u0080"', '"\\u00e9\\u20ac"', '"\t"', '"\\t\\n\\r\\b\\f\\/\\\\\\""',
             '"é€😀"', '{"":1}', '[[[[]]]]', '[' * 100 + ']' * 100, '\ufeff1', '1 ', '\t[ 1 , 2 ]\r\n', '{"a":[1,{"b":null}],"c":"d"}', '{"A9":1,"B9":2}',
             '"\u07ff\u0800\ud7ff\ue000\uffff\U00010000\U0010ffff"', '{ }', '[ ]', '{ "a" : 1 , "b" :[ ] }', '{"a" :1}', '{"a"\n:\t[\r{ } ]}']
    tests = [x.encode() for x in fixed] + [b'"\xff"', b'"\xc0\x80"', b'"\xed\xa0\x80"', b'"\xf4\x90\x80\x80"', b'"\xe2\x82"', b'"\xf0\x80\x80\x80"', b'"\xe0\x80\x80"', b'"\xc1\xbf"', b'"\xf4\x8f\xbf\xbf"']
    for t in tests:
        for after in b'"', b'5', b'e', b'+', b':', b']', b'}', b'\x80', b'\0':
            assert ours(t, after) == by_python(t), f'JSON {t[:60]!r}: {ours(t, after)} instead of {by_python(t)}'
    # texts broken beyond the first 16 bytes, which Python keeps in a place of its own: here AddressSanitizer sees who reads or writes outside
    for t, after in (b'"' + b'a' * 40 + b'\xe2', b'\x80'), (b'"' + b'a' * 40, b'5'), (b'[' + b'0,' * 255 + b'x]', b'"'), (b'[' * 20 + b'"' + b'\\u12', b'5'):
        assert ours(t, after) is None is by_python(t), t
    # the memory that runs out at request n, from the first
    for t, always in [(t, s) for t in (b'5', b'"a"', b'null', b'[]', b'[[]]', b'{"a":[1,"b"],"c":0}', b'[' + b'0,' * 600 + b'0]') for s in (0, 1)]:
        n = 1
        while n:
            b, d, err = C.create_string_buffer(t, len(t) + 1), Doc(), C.create_string_buffer(256)
            lib.alloc.value, lib.exhausted.value = n, always
            e = parse(C.byref(d), b, len(t), err, 256)
            reached, lib.alloc.value, lib.exhausted.value = lib.alloc.value == 0, 0, 0
            lib.L.fnx_json_free(C.byref(d))
            assert e == (2 if reached else 0), f'{t[:20]}, request {n}: {e}'
            n = n + 1 if reached else 0
    assert ours(b'[' * 101 + b']' * 101) is None and ours(b'[' * 100000) is None, 'too many levels'
    valid = 0
    for seed in range(start, a):
        r = random.Random(seed)

        def sample(depth):
            q = r.randint(0, 7 if depth else 5)
            if q < 2:
                return r.choice([0, 1, -1, r.randint(-1000, 1000), r.getrandbits(64), -r.getrandbits(70), r.getrandbits(200)])
            if q == 2:
                return r.choice([None, True, False, r.random(), 1e300])
            if q < 6:
                return ''.join(r.choice(['a', 'b', '"', '\\', '\n', 'é', '€', '😀', '/', ' ', '\x1f', '\x7f']) for _ in range(r.randint(0, 6)))
            n = r.choice([0, 1, 2, 5, 30])
            return [sample(depth - 1) for _ in range(n)] if q == 6 else {f'{sample(0)}{i % (n + 1)}': sample(depth - 1) for i in range(n)}
        t = json.dumps(sample(3), ensure_ascii=r.random() < .5, indent=r.choice([None, 1])).encode()
        assert ours(t) == by_python(t) is not None, t
        for _ in range(20):                     # broken in one point
            x = bytearray(t)
            q = r.randint(0, 3)
            i = r.randrange(len(x))
            if q == 0:
                x[i] = r.choice(b'"\\{}[],:0123456789-+.eEtfnu \n\xc3\x80') if r.random() < .8 else r.getrandbits(8)
            elif q == 1:
                del x[i]
            elif q == 2:
                x[i:i] = x[r.randrange(len(x)):][:r.randint(1, 5)]
            else:
                del x[i:]
            x = bytes(x)
            assert ours(x, bytes([r.choice(b'"5e+:]}\x80\\,.')])) == by_python(x), f'JSON {x!r}: {ours(x)} instead of {by_python(x)}'
            valid += by_python(x) is not None
    return f'{(a - start) * 21} texts, {valid} still valid after the breakage'


def check_sha256():
    import lib
    s = C.create_string_buffer(256)
    for n in list(range(0, 200)) + [1000, 4096, 100003]:
        d, out = random.Random(n).randbytes(n), C.create_string_buffer(32)
        r = random.Random(n + 1)
        lib.L.fnx_sha256_start(s)
        i = 0
        while i < n:                            # in pieces
            m = r.choice([1, 3, 55, 56, 63, 64, 65, 130, n])
            lib.L.fnx_sha256_add(s, d[i:i + m], C.c_size_t(len(d[i:i + m])))
            i += m
        lib.L.fnx_sha256_finish(s, out)
        assert out.raw == hashlib.sha256(d).digest(), f'sha256 of {n} bytes'
    return '203 lengths'


# ---------------------------------------------------------------------------------------------- operations
def check_operations(a, b):
    import fake   # noqa: F401  (puts ops.py in the search path)
    import lib
    from ops import OPS
    L, u32 = lib.L, lib.u32
    L.fnx_op_scratch.restype = C.c_size_t
    L.fnx_op_find.argtypes = [C.c_char_p]
    L.fnx_op.restype = None
    L.fnx_op.argtypes = [C.c_int, u32, C.POINTER(C.c_void_p), C.POINTER(u32), u32, C.c_void_p, C.c_void_p]
    assert L.fnx_op_find(b'memr') == -1 and L.fnx_op_find(b'ad') == -1
    names = [n for n in OPS if n not in ('memr', 'const', 'concat')]             # concat does not go through here: it is in the cones of the sequences
    assert all(L.fnx_op_find(n.encode()) >= 0 for n in OPS if n != 'memr')
    cases = 0
    for seed in range(a, b):
        r = random.Random(seed)
        w = seed % 200 + 1

        def value(w, same_as=None):
            x = r.choice([0, 1, 2, (1 << w) - 1, (1 << w) - 2, 1 << (w - 1), (1 << (w - 1)) - 1, r.getrandbits(w), r.getrandbits(w), r.getrandbits(r.randint(1, w))])
            return same_as if same_as is not None and r.random() < .15 else x & (1 << w) - 1
        for name in names:
            for turn in range(8):
                wr, ints = w, []
                if name in ('shl', 'shru', 'shrs'):
                    ws = [w, r.choice([1, 5, 8, w, 32, 33, 40, 70])]
                    v = [value(w), r.choice([0, 1, w - 1, w, w + 1, 31, 32, 33, 1 << 31, (1 << 32) - 1, 1 << 32, (1 << 32) + 1, 1 << 64, r.randint(0, w)]) & (1 << ws[1]) - 1]
                elif name == 'mux':
                    ws = [1, w, w]
                    v = [r.getrandbits(1), value(w), value(w)]
                elif name == 'extract':         # also beyond the argument: it happens with the constants
                    ws, wr = [w], r.randint(1, 200)
                    ints = [r.choice([0, w - 1, w, w + 40, (1 << 32) - 1, r.randrange(w)])]
                    v = [value(w)]
                elif name == 'repl':
                    ws = [r.choice([1, 2, 7, 31, 32, 33, w])]
                    wr, v = ws[0] * r.randint(1, 6), [value(ws[0])]
                else:
                    ws = [w, w]
                    v = [value(w)]
                    v.append(value(w, v[0]))
                    wr = 1 if name in ('eq', 'ne') or name[0] in 'us' and name[1:] in ('lt', 'le', 'gt', 'ge') else w
                if turn < 2 and len(ws) == 2 and ws == [w, w]:      # minimum and -1, minimum and 1: at 32 and 64 bits the division has a rule of its own
                    v = [1 << (w - 1), [(1 << w) - 1, 1][turn]]
                if name in ('eq', 'ne', 'ult', 'ule', 'ugt', 'uge') and r.random() < .5:       # two constants: each one as wide as it needs
                    v = [x & (1 << 32 * r.randint(1, 7)) - 1 for x in v]
                    ws = [max(1, x.bit_length()) for x in v]
                wanted = OPS[name][2](wr, ws, v, ints)
                # after each argument, the high words of the other: whoever reads past the end gets the result wrong
                data = []
                for x, y, z in zip(ws, v, reversed(v)):
                    q = 32 * lib.words(x)
                    data.append((u32 * (lib.words(x) + 8)).from_buffer_copy((y | (z >> q & (1 << 256) - 1) << q).to_bytes(q // 8 + 32, 'little')))
                n = lib.words(wr)
                d = (u32 * (n + 1))(*[0xdeadbeef] * (n + 1))
                m = L.fnx_op_scratch(u32(wr))
                scratch = (u32 * m)(*[0x55555555] * m)
                L.fnx_op(L.fnx_op_find(name.encode()), wr, (C.c_void_p * len(ws))(*[C.addressof(x) for x in data]), (u32 * len(ws))(*ws),
                         ints[0] if ints else 0, d, scratch)
                got = int.from_bytes(bytes(d)[:4 * n], 'little')
                assert got == wanted, f'{name} {wr} {ws} {v} {ints}: {got}, it should have been {wanted}'
                assert d[n] == 0xdeadbeef, f'{name}: writes past the end'
                cases += 1
    return f'{cases} cases, {len(names)} operations'


# ---------------------------------------------------------------------------------------------- sequences
def check_sequences(a, b):
    import sequences
    t, with_derived = collections.Counter(), 0
    for seed in range(a, b):
        c, d = sequences.sequence(seed, 30, seed % 4 > 0)
        t.update(c)
        with_derived += d > 0
    runs = sum(v for k, v in t.items() if k != 'snapshots with a queue')
    if b - a >= 200:
        for mode in range(3):                   # every case must really happen
            for outcome in ((0, False), (8, True)) + ((8, False),) * (mode > 0):
                assert t['run', mode, *outcome] >= 10, f'case hardly ever tested: mode {mode}, {outcome}'
        assert with_derived > (b - a) // 2 and t['snapshots with a queue'] > 50
    return f'{b - a} sequences of 30 actions, {runs} runs, {t["snapshots with a queue"]} snapshots with a non-empty queue'


def check_images(a, b):
    """the same sequences on programs with first contents in the memories, and other contents given in between; then the load that goes wrong at every point"""
    import lib
    import sequences
    t, cases = collections.Counter(), 0
    for seed in range(a, b):
        t.update(sequences.sequence(1_000_000 + seed, 30, seed % 4 > 0, images=True)[0])
    if b - a >= 100:
        assert t['images'] > 100, 'other images hardly ever given'
    for seed in range(a, min(b, a + 8)):
        with tempfile.TemporaryDirectory() as folder:
            p = sequences.Scenario(2_000_000 + seed, seed % 2 == 1, folder, images=True)
            for wrong in 'backend', 'memory':
                n = 1
                while n:
                    p.run(3, 0, 0)
                    p.check_same()
                    p.f.fault, p.f.fault_at = lib.EMACHINE, p.f.calls + n if wrong == 'backend' else 0
                    lib.alloc.value = n if wrong == 'memory' else 0
                    try:
                        p.rt.load()
                        n = 0
                    except lib.LibError as e:
                        assert e.code == (lib.EMACHINE if wrong == 'backend' else lib.EMEMORY), e
                        n += 1
                        cases += 1
                    lib.alloc.value, p.f.fault_at = 0, 0
                    if n and wrong == 'memory':
                        p.check_same()          # nothing had been touched yet
                    elif n:
                        assert p.rt.run(1)[0] == lib.ESTATE
                    p.load()
                    p.check_same()
            p.close()
    return f'{b - a} sequences of 30 actions, {t["images"]} other images, {cases} loads that go wrong'


# ---------------------------------------------------------------------------------------------- a chosen circuit
def counter():
    """r counts the cycles, s sums the inputs; `hit` is true when r = threshold. m reads a registered address"""
    import fnx
    f = fnx.Fnx()
    f.nome, f.clock = 'counts', 'clk'
    x, a = f.ingresso('x', 20), f.ingresso('a', 3)
    r, s, threshold, p = f.registro('r', 40, 0), f.registro('s', 45, 3), f.registro('threshold', 40, 0), f.registro('p', 3, 0)
    m = f.memoria('m', 37, 8, 'm')
    f.prossimo(r, f.op('add', 40, [r, f.op('const', 40, [], [1])]))
    f.prossimo(s, f.op('add', 45, [s, f.op('concat', 45, [f.op('const', 25, [], [0]), x])]))
    f.prossimo(threshold, threshold)
    f.prossimo(p, a)
    read_out = f.op('memr', 37, [m, p])
    f.scrivi(m, f.op('extract', 1, [x], [0]), a, f.op('extract', 37, [s], [2]))
    f.uscita('hit', f.op('eq', 1, [r, threshold]))
    f.uscita('s', s)
    f.uscita('read_out', read_out)
    return fnx.leggi_testo(f.testo())


def open_counter(seed, folder, alternating=True, circuit=None):
    """a Scenario of the counter"""
    import fake
    import sequences
    real = fake.circuit
    fake.circuit = lambda r: circuit or counter()
    try:
        p = sequences.Scenario(seed, alternating, folder)
    finally:
        fake.circuit = real
    return p


def with_condition(folder, start=0, cut=None):
    """the first Scenario of the counter that has `hit` among the conditions and all the outputs arriving; cut: and its memory in pieces, or whole"""
    for seed in range(start, start + 1000):
        p = open_counter(seed, folder, seed % 2 == 0)
        if 'hit' in p.c.conditions and cut in (None, 'pezzi' in p.c.memories['m']):
            return p, 1 << p.c.conditions.index('hit')
        p.close()


def to_cycle(p, j):
    """brings the library, the machine and the reference to cycle j, with a snapshot file written by hand"""
    import lib
    f = p.rt.snapshot()
    file = os.path.join(p.folder, 'f')
    p.rt.save(f, file)
    lib.L.fnxrt_snap_free(f)
    with open(file, 'r+b') as o:
        d = bytearray(o.read())
        d[40:48] = struct.pack('<Q', j)
        d[-32:] = hashlib.sha256(d[:-32]).digest()
        o.seek(0)
        o.write(d)
    f = p.rt.snap_from(file)
    assert lib.L.fnxrt_snap_cycle(f) == j
    p.rt.restore(f)
    lib.L.fnxrt_snap_free(f)
    p.ref.j, p.ref.held = j, None
    if p.ref.outputs is None:
        p.ref.outputs = {n: 0 for n in p.c.outputs}
    p.rt.drop()
    p.b.failed.clear()
    p.b.next_cycle = j


def check_bounds():
    import lib
    import sequences
    runs = 0
    with tempfile.TemporaryDirectory() as t:
        for start in (0, 1, 50, 51):
            p, m = with_condition(t, start)
            for mode in range(3):
                for chunk in range(1, 6):
                    p.rt.set(chunk)
                    p.chunk = chunk
                    for n in (0, 1, 2, 5, 10, 11):
                        for stop_at in (0, 1, 3, 4, 5, 9, 10, 99):          # the cycle, counted from here, in which `hit` is true
                            p.rt.deposit([('threshold', 0, [p.ref.register('r') + stop_at])])
                            p.ref.deposit([('threshold', 0, [p.ref.register('r') + stop_at])])
                            e = p.run(n, mode, m)
                            assert e[:3] == (0, min(n, stop_at + 1), int(stop_at < n)), f'{e}'
                            p.check_same()
                            runs += 1
            # n beyond 2^32: the stop after more than 5 cycles, and the default chunks
            p.close()
            p, m = with_condition(t, start)
            for mode in range(3):
                for outputs in (False, True):
                    if mode == sequences.HELD:
                        p.rt.drop()
                        p.b.failed.clear()
                        p.held_inputs()
                    p.b.use_outputs = outputs
                    p.b.next_cycle = max(p.b.next_cycle, p.ref.j)
                    p.rt.deposit([('threshold', 0, [p.ref.register('r') + 11])])
                    p.ref.deposit([('threshold', 0, [p.ref.register('r') + 11])])
                    p.f.lengths.clear()
                    s = p.b.structure(mode) if mode or outputs else None
                    got = p.rt.run((1 << 32) + 5, m, s)
                    p.check_clean()
                    wanted = sequences.expected_run(p.ref, p.b, (1 << 32) + 5, m, 65536)
                    assert got == wanted[:4] and got[:3] == (0, 12, 1), got
                    assert p.f.lengths == [65536 if mode or outputs else 0xffffffff], p.f.lengths
                    p.check_same()
                    runs += 1
            # the cycle across 2^32: a snapshot file with that cycle
            for j in ((1 << 32) - 3, (1 << 32) - 4, (1 << 64) - 30):
                to_cycle(p, j)
                p.check_same()
                for mode in range(3):
                    p.rt.set(4)
                    p.chunk = 4
                    p.run(7, mode, 0)
                    p.check_same()
                    runs += 1
                state, file = p.ref.snap(), os.path.join(t, 'beyond')
                f = p.rt.snapshot()
                assert lib.L.fnxrt_snap_cycle(f) == p.ref.j
                p.rt.save(f, file)
                p.run(2, 1, 0)
                p.rt.restore(z := p.rt.snap_from(file))
                p.ref.put_back(state)
                p.check_same()
                lib.L.fnxrt_snap_free(f)
                lib.L.fnxrt_snap_free(z)
            assert p.rt.run(20)[0] == lib.EARGUMENT, 'the cycle goes past 2^64'
            to_cycle(p, (1 << 64) - 6)          # up to the last cycle that can be counted, and not one more
            assert p.rt.run(6)[0] == lib.EARGUMENT
            p.run(5, 1, 0)
            p.check_same()
            assert p.rt.cycle() == (1 << 64) - 1 and p.rt.run(1)[0] == lib.EARGUMENT and p.rt.run(0)[0] == 0
            p.close()
    return f'{runs} runs'


def check_bench_errors():
    """an error at every cycle, on the inputs, on the outputs and on both, with every lookahead; then two more runs"""
    import sequences
    cases = 0
    with tempfile.TemporaryDirectory() as t:
        p, m = with_condition(t)
        for mode in range(3):
            for lookahead in (0, 1, 3, 50):
                p.f.lookahead = lookahead
                for chunk in (1, 3, 4, 100):
                    p.rt.set(chunk)
                    p.chunk = chunk
                    for stop_at in (4, 99):
                        for ei, eo in [(k, None) for k in range(9)] + [(None, k) for k in range(9)] + [(3, 3), (3, 2), (2, 3), (6, 1), (5, 5)]:
                            if mode == sequences.HELD and ei is not None:
                                continue
                            p.load()
                            for x in (p.b.err_in, p.b.err_out, p.b.too_wide):
                                x.clear()
                            if ei is not None:
                                (p.b.too_wide if cases % 3 == 0 else p.b.err_in).add(ei)
                            if eo is not None:
                                p.b.err_out.add(eo)
                            p.rt.deposit([('threshold', 0, [stop_at])])
                            p.ref.deposit([('threshold', 0, [stop_at])])
                            snap = p.rt.snapshot(), p.ref.snap(), p.b.memory(), 0
                            p.snaps.append(snap)
                            for turn in range(3):
                                if p.broken:
                                    p.restore()
                                p.r.seed(cases)                     # same choices with every lookahead
                                p.b.r.seed(cases)
                                p.run(7, mode if turn != 1 else cases % 3, m)
                                if not p.broken:
                                    p.check_same()
                            sequences.lib.L.fnxrt_snap_free(p.snaps.pop()[0])
                            p.broken = False
                            cases += 1
        p.close()
    return f'{cases} cases of 3 runs'


def check_from_bench():
    """inside its functions the bench can only look up names: the rest returns an error and the run ends the same"""
    import lib
    from lib import ESTATE, L
    with tempfile.TemporaryDirectory() as t:
        p, _m = with_condition(t)
        rt, n = p.rt, 0
        f = rt.snapshot()
        file = os.path.join(t, 'f')
        rt.save(f, file)

        def inside():
            nonlocal n
            h = L.fnxrt_find(rt.r, lib.STATE, b'r')
            i = lib.Info()
            assert h >= 0 and L.fnxrt_info(rt.r, h, C.byref(i)) == 0 and i.name == b'r' and L.fnxrt_condition(rt.r, b'hit') >= 0
            for fn in (lambda: rt.read(lib.STATE, 'r'), lambda: rt.deposit([('r', 0, [5])]), lambda: rt.image('r', [5]), lambda: rt.set_input('x', 1), rt.drop, rt.load, rt.snapshot,
                       lambda: rt.restore(f), lambda: rt.save(f, file), lambda: rt.snap_from(file), lambda: rt.set(3)):
                p.must_fail(ESTATE, fn)
            assert rt.run(1)[0] == ESTATE
            L.fnxrt_close(rt.r)
            n += 1
        p.b.inside = inside
        for mode in range(3):
            for _ in range(3):
                p.run(6, mode, 0)
                p.check_same()
        L.fnxrt_snap_free(f)
        p.close()
        assert n > 30
    return f'{n} times 12 functions'


def check_conditions():
    """every function before the load; a snapshot restored in a library opened afresh"""
    import fake
    import lib
    from lib import ESTATE
    with tempfile.TemporaryDirectory() as t:
        for seed in range(6):
            p = open_counter(seed, t, seed % 2 == 0)
            for _ in range(4):
                p.run(5)
            file = os.path.join(t, 'f')
            f = p.rt.snapshot()
            p.rt.save(f, file)
            lib.L.fnxrt_snap_free(f)
            state, old = p.ref.snap(), p.rt
            p.f = fake.FakeMachine(p.c, random.Random(seed))
            p.rt = rt = lib.Rt(p.name, p.f.backend)
            f = rt.snap_from(file)
            for fn in (lambda: rt.read(lib.STATE, 'r'), lambda: rt.deposit([('r', 0, [5])]), lambda: rt.deposit([]), lambda: rt.set_input('x', 1), rt.drop, rt.snapshot,
                       lambda: rt.restore(f)):
                p.must_fail(ESTATE, fn, 'fnxrt_load is needed first')
            assert rt.run(1)[0] == ESTATE and rt.run(0)[0] == ESTATE
            p.check_clean()
            p.load()
            p.check_same()
            rt.restore(f)
            p.ref.put_back(state)
            p.b.next_cycle, p.ref.held = p.ref.j, None
            rt.drop()
            lib.L.fnxrt_snap_free(f)
            for _ in range(4):
                p.check_same()
                p.run(5)
            p.load()                            # the held inputs are written once, also for several runs and several chunks
            p.held_inputs()
            rt.set(2)
            before = p.f.call_counts['held_inputs']
            assert rt.run(5)[:2] == rt.run(5)[:2] == (0, 5) and p.f.call_counts['held_inputs'] == before + 1
            assert lib.L.fnxrt_run(rt.r, 2, 0, None, None) == 0 and rt.cycle() == 12, 'outcome may be missing'
            for what, amount in (0, 0), (0, 1 << 32), (1, 5):
                assert lib.L.fnxrt_set(rt.r, what, amount) == lib.EARGUMENT
            old.close()
            p.close()
    return '6 programs'


def check_snap_file():
    import lib
    from lib import EFILE
    n = 0
    with tempfile.TemporaryDirectory() as t:
        p, _m = with_condition(t)
        p.f.lookahead = 9
        p.rt.deposit([('threshold', 0, [3])])
        p.ref.deposit([('threshold', 0, [3])])
        p.run(9, 1, _m)
        assert p.rt.queued()
        f, file = p.rt.snapshot(), os.path.join(t, 'f')
        p.rt.save(f, file)
        assert not os.path.exists(file + '.tmp')
        with open(file, 'rb') as o:
            d = o.read()

        def bad(x):
            with open(file, 'wb') as o:
                o.write(x)
            p.must_fail(EFILE, lambda: p.rt.snap_from(file))
        r = random.Random(1)
        for i in range(len(d)):
            bad(d[:i] + bytes([d[i] ^ 1 << r.randrange(8)]) + d[i + 1:])
            bad(d[:i])
            n += 2
        header, words = 60, list(struct.unpack(f'<{(len(d) - 92) // 4}I', d[60:-32]))
        widths = [x['w'] for x in p.c.registers.values()] + [x['w'] for x in p.c.outputs.values()] + [x['w'] for x in p.c.memories.values() for _ in range(x['profondita'])]
        widths += list(p.c.inputs.values()) * p.rt.queued()
        i = 0
        for w in widths:                        # a bit above the width, with the sha256 redone
            i += lib.words(w)
            if w % 32:
                y = list(words)
                y[i - 1] |= 1 << w % 32
                x = d[:header] + struct.pack(f'<{len(y)}I', *y)
                bad(x + hashlib.sha256(x).digest())
                n += 1
        assert i == len(words) and p.rt.queued()
        bad(d + b'\0')
        bad(d + b'\0' * 4)
        p.must_fail(EFILE, lambda: p.rt.snap_from(os.path.join(t, 'not', 'c')))
        p.must_fail(EFILE, lambda: p.rt.save(f, os.path.join(t, 'not', 'c')))
        p.rt.save(f, file)
        os.symlink('/dev/full', file + '.tmp')  # the disk fills up halfway: the previous snapshot stays
        p.must_fail(EFILE, lambda: p.rt.save(f, file))
        with open(file, 'rb') as o:
            assert o.read() == d and not os.path.lexists(file + '.tmp')
        write_no = 1                            # a write that goes wrong once only, and the one after it works
        while write_no:
            lib.short_write.value = write_no
            try:
                p.rt.save(f, file)
                assert lib.short_write.value > 0, f'write {write_no} went wrong, snapshot saved'
                write_no = 0
            except lib.LibError as e:
                assert e.code == EFILE and not os.path.exists(file + '.tmp'), e
                write_no += 1
            lib.short_write.value = 0
            with open(file, 'rb') as o:
                assert o.read() == d
        os.mkdir(os.path.join(t, 'folder'))
        p.must_fail(EFILE, lambda: p.rt.save(f, os.path.join(t, 'folder')))
        assert not os.path.exists(os.path.join(t, 'folder.tmp')), 'a piece of file left behind'
        assert lib.L.fnxrt_snap_save(p.rt.r, None, b'x') == lib.L.fnxrt_snap_save(p.rt.r, f, None) == lib.EARGUMENT
        assert lib.L.fnxrt_restore(p.rt.r, None) == lib.L.fnxrt_snapshot(p.rt.r, None) == lib.L.fnxrt_snap_read(p.rt.r, None, None) == lib.EARGUMENT
        # of another program: from the file and from the object
        os.mkdir(os.path.join(t, 'b'))
        q = open_counter(77, os.path.join(t, 'b'))
        with open(file, 'wb') as o:
            o.write(d)
        q.must_fail(EFILE, lambda: q.rt.snap_from(file))
        q.must_fail(lib.EARGUMENT, lambda: q.rt.restore(f))
        # same binary file, other JSON: it is another program
        import fake
        fake.write_files(p.name, dict(p.c.doc, note=2.5), p.c.instructions)
        z = lib.Rt(p.name, fake.FakeMachine(p.c, r).backend)
        try:
            z.snap_from(file)
            assert False, 'snapshot of another program accepted'
        except lib.LibError as e:
            assert e.code == EFILE
        z.close()
        lib.L.fnxrt_snap_free(p.rt.snap_from(file))
        lib.L.fnxrt_snap_free(f)
        q.close()
        p.close()
    return f'{n} corrupt files'


def check_dirty():
    """bits set above the width: in a register, a memory, an output, the word of a derived register, the outputs of a run"""
    import lib
    from lib import EMACHINE, ESTATE
    n = 0
    with tempfile.TemporaryDirectory() as t:
        for start in (0, 1):
            p, _m = with_condition(t, start, cut=start == 1)
            c, f, rt = p.c, p.f, p.rt

            def bad(fn, who='', what='bits set above the width'):
                nonlocal n
                try:
                    e = fn()
                    e = e[0] if e else 0
                except lib.LibError as x:
                    e = x.code
                p.check_clean()
                text = lib.L.fnxrt_error(rt.r).decode()
                assert e == EMACHINE and f'{who}: ' in text and what in text, f'{e}: {text}'
                p.must_fail(ESTATE, lambda: rt.read(lib.STATE, 'r'))  # a load is needed
                p.load()
                p.check_same()
                n += 1

            def raise_bit(name):
                x = c.registers[name]
                f.places[f.physical(x['padrone'][-1], f.j)] |= 1 << 15
            for name in [x for x in c.registers if c.registers[x]['w'] % 16]:
                raise_bit(name)
                bad(lambda: rt.read(lib.STATE, name))
                raise_bit(name)
                bad(rt.snapshot)
            for part, x in c.packs.items():
                if c.registers[x['registro']]['w'] % 16:
                    raise_bit(x['registro'])
                    bad(lambda: rt.deposit([(part, 0, [1])]))
            m = c.memories['m']
            for entry in range(8):
                f.places[f.word(m, entry, 2)] |= 1 << 5
                bad(lambda: rt.read(lib.STATE, 'm', entry, 1))
                f.places[f.word(m, entry, 2)] |= 1 << 5
                bad(rt.snapshot)
            if c.derived_names:                 # the derived register reads m[p]
                f.places[f.word(m, 5, 2)] |= 1 << 5
                bad(lambda: rt.deposit([('p', 0, [5])]))
                if c.registers.get('p'):
                    raise_bit('p')
                    bad(lambda: rt.deposit([('threshold', 0, [1])]))
            for u in c.outputs:
                if c.outputs[u]['w'] % 16:
                    for fn in (lambda: rt.read(lib.OUTPUT, u), rt.snapshot):
                        p.run(2, 1, 0)
                        f.places[f.physical(c.outputs[u]['parole'][-1], f.j - 1)] |= 1 << 15
                        bad(fn, u)
            # in the run: the bench does not receive that cycle
            for h, i in enumerate(rt.info):
                if i['scope'] == lib.OUTPUT and i['place'] != lib.NO_PLACE:
                    f.dirty = 1 << 32 * (i['place'] + lib.words(i['w'])) - 1
                    bad(lambda: rt.run(3, 0, p.b.structure(1)), 'output ' + i['name'])
                    assert not p.b.delivered
                    f.dirty = 0
            f.extra_word = 1 << len(c.conditions)
            bad(lambda: rt.run(3, 0, p.b.structure(1)), 'run', 'conditions has one that the program does not have')
            f.extra_word = 0
            p.close()
    return f'{n} cases'


def check_broken_backend():
    """a backend that does not follow the rules of fnx_backend.h"""
    import lib
    from lib import ESTATE, EBACKEND
    names = []
    with tempfile.TemporaryDirectory() as t:
        p, m = with_condition(t)
        rt, f = p.rt, p.f
        G = lambda c, k: c.group(c.n, k, (lib.u32 * 20)())
        U = lambda c, k, w=0: c.outputs(c.n, k, (lib.u32 * 20)(), w)

        def rule(name, text, mode, fn, done, n=5, mask=0):
            """fn returns what the last wrong call answered: the backend must know that it has to stop"""
            def machine_run(c, count):
                answers.append(fn(c, c.j0))
                if done is not None:
                    count[0] = done
            answers = []
            f.broken_run = machine_run
            if mode == 0:
                p.held_inputs()
            e = rt.run(n, mask, p.b.structure(mode))
            f.broken_run = None
            f.check()
            got = lib.L.fnxrt_error(rt.r).decode()
            assert e[0] == EBACKEND and text in got and answers[0] != 0, f'{name}: {e} {answers} {got}'
            p.must_fail(ESTATE, rt.snapshot)
            p.b.errors.clear()
            p.load()
            p.check_same()
            names.append(name)

        def everything(c, j, which=range(5)):
            for i in which:
                assert not G(c, j + i) and not U(c, j + i)
        order_g, order_u = 'asks for a group out of order or past the end', 'gives outputs out of order or past the end'
        rule('group twice', order_g, 1, lambda c, j: (G(c, j), G(c, j))[-1], 0)
        rule('group skipped', order_g, 1, lambda c, j: (G(c, j), G(c, j + 2))[-1], 0)
        rule('group past the end', order_g, 1, lambda c, j: (everything(c, j), G(c, j + 5))[-1], 5)
        rule('group with held inputs', 'with held inputs', 0, lambda c, j: G(c, j), 0)
        rule('group too early in reactive mode', 'before giving the outputs', 2, lambda c, j: (G(c, j), G(c, j + 1))[-1], 0)
        rule('outputs without a group', 'without its inputs', 1, lambda c, j: U(c, j), 1)
        rule('outputs twice', order_u, 1, lambda c, j: (G(c, j), G(c, j + 1), U(c, j), U(c, j))[-1], 1)
        rule('outputs skipped', order_u, 1, lambda c, j: (G(c, j), G(c, j + 1), U(c, j + 1))[-1], 0)
        rule('outputs skipped with held inputs', order_u, 0, lambda c, j: (U(c, j), U(c, j + 2))[-1], 1)
        rule('outputs past the end', order_u, 0, lambda c, j: [U(c, j + i) for i in range(6)][-1], 5)
        to_cycle(p, (1 << 32) + 10)
        rule('group past the end, after 2^32', order_g, 1, lambda c, j: (everything(c, j), G(c, j + 5))[-1], 5)
        rule('outputs after the stop', 'after the stop', 0, lambda c, j: [U(c, j + i, m) for i in range(2)][-1], 1, mask=m)
        rule('cycles counted wrong', 'counts different cycles', 1, everything, 4)
        rule('ended early', 'ended early', 1, lambda c, j: everything(c, j, range(3)), 3)
        rule('nothing', 'ended early', 0, lambda c, j: None, 0)
        rule('does not say how many cycles it did', 'counts different cycles', 0, lambda c, j: U(c, j) or None, None, n=1)

        def insists(c, j):
            """after an error the backend goes on: the rules stay broken and the bench is not called any more"""
            G(c, j), G(c, j + 3)
            return G(c, j + 1) and U(c, j)
        rule('insists', f'{order_g} (cycle 3)', 1, insists, 1)
        p.close()
    return f'{len(names)} rules'


def scene(p):
    """fixed actions that go through all the functions, one at a time"""
    import lib
    r, file = p.r, os.path.join(p.folder, 'scene')
    kept = {}

    def snap():
        kept['f'] = p.rt.snapshot(), p.ref.snap(), p.b.memory()

    def put_back():
        if 'f' not in kept:                     # the snapshot had failed
            snap()
        f, state, bench = kept['f']
        p.rt.restore(f)
        p.ref.put_back(state)
        p.b.put_back(bench)
        p.ref.held, p.broken = None, False

    def to_file():
        if 'f' not in kept:
            snap()
        p.rt.save(kept['f'][0], file)
        f = p.rt.snap_from(file)
        lib.L.fnxrt_snap_free(f)

    def discard_snap():
        if 'f' in kept:
            lib.L.fnxrt_snap_free(kept.pop('f')[0])
    machine_run = lambda n, mode: lambda: ('run', n, mode)
    r.seed(5)
    return [p.load, p.held_inputs_if_any, machine_run(3, 0), machine_run(7, 1), p.deposit, p.deposit, machine_run(40, 1), snap, to_file, machine_run(5, 2), put_back, p.deposit, machine_run(4, 1), machine_run(3, 0)], discard_snap


def scene_run(p, n, mode, codes):
    """a run that may end with one of `codes`; aligns the reference. Returns (code, cycles left)"""
    import lib
    import sequences
    if mode == 0:
        p.rt.drop()
        p.b.failed.clear()
        p.held_inputs()
        p.b.next_cycle = max(p.b.next_cycle, p.ref.j)
    p.b.use_outputs = True
    e = p.rt.run(n, 0, p.b.structure(mode))
    p.check_clean()
    if e[0]:
        text = lib.L.fnxrt_error(p.rt.r).decode()
        assert e[0] in codes and ("host memory exhausted" in text or 'backend fault in' in text or text.endswith('x' * 256)), f'{e} {text}'
        return e
    wanted = sequences.expected_run(p.ref, p.b, n, 0, p.chunk)
    assert e == wanted[:4] and p.b.delivered == wanted[4]
    if mode:
        p.ref.held = None
    else:
        p.b.next_cycle = p.ref.j
    return e


def check_backend_faults():
    """the backend fails at the n-th call, for every n: the right code, and after a load everything adds up again"""
    import lib
    from lib import EMACHINE, EMEMORY, EUNSUITABLE, ESTATE, EBACKEND, ETIMEOUT
    codes, cases = [EBACKEND, EUNSUITABLE, ETIMEOUT, EMACHINE, EMEMORY, 99, -3], 0
    with tempfile.TemporaryDirectory() as t:
        for seed in (3, 4):
            n = 1
            while n:
                try:
                    p = open_with_fault(seed, t, n, codes[n % 7])
                except lib.LibError as e:
                    assert n <= 2 and e.code == (codes[n % 7] if codes[n % 7] in range(2, 11) else EBACKEND), e
                    n += 1
                    continue
                if seed == 4:                   # a text as long as the whole space, without a final zero
                    p.f.fault_text = b'x' * 256
                actions, discard_snap = scene(p)
                wanted = codes[n % 7] if codes[n % 7] in range(2, 11) else EBACKEND
                reached = False
                for a in actions:
                    p.r.seed(n)
                    code = 0
                    try:
                        x = a()
                        if isinstance(x, tuple) and x and x[0] == 'run':
                            code = scene_run(p, x[1], x[2], [wanted])[0]
                    except lib.LibError as e:
                        code = e.code
                        assert 'backend fault in' in e.text or p.f.fault_text and e.text.endswith('x' * 256), e.text
                    if code:
                        assert code == wanted and not reached, f'call {n}: {code}'
                        reached = True
                        p.must_fail(ESTATE, p.rt.snapshot)
                        p.must_fail(ESTATE, lambda: p.rt.read(lib.STATE, 'r'))
                        p.b.errors.clear()
                        p.load()
                    if reached:                 # before that, the comparison would move the call that fails
                        p.check_same()
                discard_snap()
                p.close()
                cases += 1
                n = n + 1 if reached else 0
        p = open_counter(3, t)
        p.f.fault_text, p.f.fault, p.f.fault_at = b'\0', ETIMEOUT, p.f.calls + 1
        try:
            p.rt.load()
            assert False
        except lib.LibError as e:
            assert e.code == ETIMEOUT and e.text == 'load: error without a text', e
        p.f.fault_at = 0
        p.load()
        p.check_same()
        p.close()
    return f'{cases} faults'


def open_with_fault(seed, folder, n, code):
    """like `open_counter`, but the backend fails at call n: 1 is `program`, 2 the first load"""
    import fake
    original = fake.FakeMachine.__init__

    def init(self, *a, **k):
        original(self, *a, **k)
        self.fault_at, self.fault = n, code
    fake.FakeMachine.__init__ = init
    try:
        return open_counter(seed, folder, seed % 2 == 0)
    finally:
        fake.FakeMachine.__init__ = original


def check_memory():
    """the n-th memory request fails, for every n: nothing changes, and on a retry it works"""
    import fake
    import lib
    import sequences
    from lib import EMEMORY
    cases = 0
    with tempfile.TemporaryDirectory() as t:
        for seed in (3, 4):
            # opening
            c = fake.Chip(random.Random(seed), seed % 2 == 0)
            name = os.path.join(t, 'a')
            c.write(name)
            n = 1
            while n:
                f = fake.FakeMachine(c, random.Random(1), 'warning')
                lib.alloc.value = n
                try:
                    lib.Rt(name, f.backend).close()
                    assert lib.alloc.value > 0
                    n = 0
                except lib.LibError as e:
                    assert e.code == EMEMORY and e.text == "host memory exhausted", e
                    assert e.warnings in ('', 'warning'), f'warnings never written: {e.warnings!r}'
                    n += 1
                    cases += 1
                lib.alloc.value = 0
                f.check()
            # every action of the scene
            p = open_counter(seed, t, seed % 2 == 0)
            p.f.lookahead = 30                  # the queue grows with the run already started
            actions, discard_snap = scene(p)
            for a in actions:
                n, left = 1, None
                while n:
                    p.r.seed(n)
                    lib.alloc.value = n
                    code, x = 0, None
                    try:
                        x = a() if left is None else left
                        if isinstance(x, tuple) and x and x[0] == 'run':
                            before = p.ref.j
                            e = scene_run(p, x[1], x[2], [EMEMORY])
                            code = e[0]
                    except lib.LibError as e:
                        code = e.code
                    reached, lib.alloc.value = lib.alloc.value == 0, 0
                    p.check_clean()
                    assert code == (EMEMORY if reached else 0), f'{a}, request {n}: code {code}'
                    if not reached:
                        n = 0
                    else:
                        n += 1
                        cases += 1
                        if isinstance(x, tuple) and x and x[0] == 'run' and code:
                            for k in range(e[1]):                   # the good cycles
                                p.ref.cycle(p.b.given[before + k] if x[2] else p.ref.held or {})
                            try:
                                p.rt.read(lib.STATE, 'r')
                            except lib.LibError:                    # halfway: a load is needed
                                p.load()
                                continue
                            left = ('run', max(1, x[1] - e[1]), x[2])
                    p.check_same()
            discard_snap()
            p.close()
        # it runs out while the queue grows, but the run stops earlier: the bench was not asked for that cycle, and the error does not go into the snapshot
        n, seen = 1, 0
        while n:
            p, m = with_condition(t)
            p.f.lookahead = 30
            p.rt.deposit([('threshold', 0, [3])])
            p.ref.deposit([('threshold', 0, [3])])
            lib.alloc.value = n
            e = p.rt.run(50, m, p.b.structure(1))
            reached, lib.alloc.value = lib.alloc.value == 0, 0
            p.check_clean()
            if e[0]:
                assert reached and e[:2] == (EMEMORY, 0), e
            else:
                assert e == sequences.expected_run(p.ref, p.b, 50, m, p.chunk)[:4] and p.rt.queued() == p.b.next_cycle - p.ref.j + reached
                f = p.rt.snapshot()
                p.rt.restore(f)
                lib.L.fnxrt_snap_free(f)
                assert p.rt.queued() == p.b.next_cycle - p.ref.j, 'the exhausted memory got into the snapshot'
                seen += reached
            p.check_same()
            p.run(40, 1, 0)
            p.check_same()
            p.close()
            n = n + 1 if reached else 0
        assert seen
    return f'{cases} failed requests'


# ---------------------------------------------------------------------------------------------- broken programs
def check_programs():
    import fake
    import lib
    from lib import EARGUMENT, EFILE, EUNSUITABLE, EPROGRAM
    good = lambda: dict(
        isa=4, voli=1, F=2, NX=2, NY=3, R=2048, W=4096,
        core=[dict(fpga=0, core=0, inizio=0, lunghezza=2), dict(fpga=1, core=3, inizio=2, lunghezza=1)],
        registri={'a': dict(w=20, padrone=[[0, 0, 0], [0, 0, 1]], copie=[[[0, 0, 0], [1, 3, 5]]]), 'b': dict(w=1, padrone=[[0, 0, 2]], copie=[]),
                  'd': dict(w=8, padrone=[[0, 0, 3]], copie=[]), 'e': dict(w=8, padrone=[[0, 0, 4]], copie=[])},
        uscite={'a': dict(w=16, parole=[[0, 0, 9]]), 'u': dict(w=16, parole=[[0, 0, 9]])}, ingressi={'a': dict(w=3)},
        memorie={'m': dict(fpga=0, core=0, base=0, w=8, parole_per_voce=1, profondita=16), 'n': dict(fpga=0, core=0, base=16, w=20, parole_per_voce=2, profondita=4)},
        pacchi={'p': dict(registro='a', bit=2, w=3), 'q': dict(registro='a', bit=5, w=15), 'pd': dict(registro='d', bit=1, w=4), 'pe': dict(registro='e', bit=0, w=8)}, condizioni=['a', 'zz'],
        derivati=[dict(registro='d', memoria='m', nodi=[['add', 3, [['r', 'p'], ['k', 7]], []]], indirizzo=['n', 0]),
                  dict(registro='e', memoria='m', nodi=[['const', 8, [], [255]], ['and', 8, [['r', 'd'], ['n', 0]], []]], indirizzo=['n', 1])])
    cases = 0
    with tempfile.TemporaryDirectory() as t:
        name = os.path.join(t, 'p')

        class Mute(fake.FakeMachine):           # a backend that accepts everything
            def __init__(self):
                self.c = type('', (), dict(alternating=False, arrives=[], registers={}, outputs={}, memories={}, packs={}, inputs={}, g=counter()))
                self.r, self.reg, self.fault_at, self.calls, self.errors = None, [], 0, 0, []
                s = self.backend = lib.Backend(x=None)
                for n in ('program', 'load', 'read', 'write', 'write_cycle', 'held_inputs', 'run'):
                    setattr(s, n, lib.FUNCTIONS[n](lambda *_a: 0))
                s.read = lib.FUNCTIONS['read'](lambda _x, _f, _a, d, n, _e: C.memset(d, 0, 4 * n) and 0)

        def attempt(doc, code, text, instr=(1, 2, 3), warnings=''):
            nonlocal cases
            fake.write_files(name, doc, instr) if isinstance(doc, dict) else None
            try:
                rt = lib.Rt(name, Mute().backend)
                assert (w := lib.L.fnxrt_warnings(rt.r).decode()) == warnings, f'it should have warned {warnings!r}, it says {w!r}'
                rt.load()
                rt.restore(f := rt.snapshot())
                lib.L.fnxrt_snap_free(f)
                rt.close()
                e, said = 0, ''
            except lib.LibError as x:
                e, said = x.code, x.text
            assert e == code and text in said, f'should have given {code} "{text}", it gave {e} "{said}"'
            cases += 1
        attempt(good(), 0, '')
        n = 1                                   # the memory that runs out, also where the constants of the cones are kept
        while n:
            lib.alloc.value = n
            try:
                lib.Rt(name, Mute().backend).close()
                assert lib.alloc.value > 0, f'request {n} failed, opening succeeded'
                n = 0
            except lib.LibError as e:
                assert e.code == lib.EMEMORY, e
                n += 1
                cases += 1
            lib.alloc.value = 0

        def change(text, *where, code=EPROGRAM, warnings=''):
            """where: pairs (path in the document, new value); a value `...` removes the key"""
            d = json.loads(json.dumps(good()))
            for path, v in where:
                x = d
                for k in path[:-1]:
                    x = x[k]
                if v is ...:
                    del x[path[-1]]
                else:
                    x[path[-1]] = v
            attempt(d, code, text, warnings=warnings)
        for k in ('isa', 'voli', 'F', 'NX', 'NY', 'R', 'W', 'core', 'registri', 'uscite', 'ingressi', 'memorie'):
            change('missing', ([k], ...))
            change('', ([k], 'x'))
        for k in ('pacchi', 'condizioni', 'derivati'):      # these may be missing; `derivati` uses a pack
            change('', ([k], ...), (['derivati'], []), code=0) if k != 'derivati' else change('', ([k], ...), code=0)
        change('isa 2', (['isa'], 2))
        change('voli = 2', (['voli'], 2), code=EUNSUITABLE)
        for k, maximum in ('F', 8), ('NX', 2048), ('NY', 2048), ('R', 2048), ('W', 32768):
            change(f'{k}: 0 outside 1-{maximum}', ([k], 0))
            change(f'{k}: {maximum + 1} outside', ([k], maximum + 1))
        change('', (['F'], 8), (['R'], 10), (['W'], 32768), code=0)
        change('outside 0-9', (['R'], 10), (['registri', 'b', 'padrone'], [[0, 0, 10]]))
        change('', (['core', 1, 'core'], 5), (['registri', 'a', 'copie'], [[[0, 0, 0], [1, 5, 5]]]), code=0)
        change('outside 0-1', (['core', 1, 'fpga'], 2))
        change('an integer is needed', (['W'], 4096.0))
        change('an integer is needed', (['W'], True))
        change('more than 2048', (['NX'], 683))
        change('twice', (['core', 1, 'fpga'], 0), (['core', 1, 'core'], 0))
        change('outside', (['core', 1, 'core'], 6))
        change('does not follow', (['core', 1, 'inizio'], 1))
        change('does not follow', (['core', 1, 'lunghezza'], 2))
        change('extra instructions', (['core', 1, 'lunghezza'], 0))
        # places
        change('2 places are needed', (['registri', 'a', 'padrone'], [[0, 0, 0]]))
        change('2 places are needed', (['registri', 'a', 'copie'], [[[0, 0, 0]]]))
        change('2 places are needed', (['registri', 'a', 'copie'], [7]))
        change('a place is', (['registri', 'b', 'padrone'], [[0, 0]]))
        change('a place is', (['registri', 'b', 'padrone'], [7]))
        change('does not exist', (['registri', 'b', 'padrone'], [[0, 1, 2]]))
        change('outside', (['registri', 'b', 'padrone'], [[2, 0, 2]]))
        change('outside', (['registri', 'b', 'padrone'], [[0, 0, 2048]]))
        change('outside', (['registri', 'b', 'padrone'], [[0, 0, -1]]))
        change('place [0, 0, 1] is already taken by a register', (['registri', 'b', 'padrone'], [[0, 0, 1]]))
        change('is already taken by a register', (['registri', 'a', 'copie'], [[[0, 0, 1], [0, 0, 20]]]))
        change('place [1, 0, 30] is already taken by a register', (['registri', 'a', 'padrone'], [[1, 0, 30], [0, 0, 1]]), (['core', 1, 'core'], 0), (['registri', 'a', 'copie'], []),
               (['registri', 'z'], dict(w=1, padrone=[[0, 0, 30]], copie=[[[1, 0, 30]]])))         # same place as the master, but in another FPGA
        change('is already taken by a register', (['registri', 'a', 'copie'], [[[0, 0, 0], [1, 3, 5]], [[0, 0, 0], [1, 3, 5]]]))
        change('belongs to a register', (['uscite', 'u', 'parole'], [[1, 3, 5]]))
        change('belongs to a register', (['uscite', 'u'], dict(w=32, parole=[[0, 0, 9], [1, 3, 5]])))
        change('1 places are needed', (['uscite', 'u', 'parole'], []))
        change('b, w: ', (['registri', 'b', 'w'], 0))
        change('a, w: ', (['ingressi', 'a', 'w'], 0))
        change('u, w: ', (['uscite', 'u', 'w'], (1 << 24) + 1))
        change('padrone is missing', (['registri', 'b', 'padrone'], ...))
        change('copie is missing', (['registri', 'b', 'copie'], ...))
        # names
        change('two equal names: a', (['memorie', 'a'], dict(fpga=0, core=0, base=100, w=8, parole_per_voce=1, profondita=1)))
        change('two equal names: b', (['pacchi', 'b'], dict(registro='a', bit=0, w=1)))
        change('two equal names: p', (['memorie', 'p'], dict(fpga=0, core=0, base=100, w=8, parole_per_voce=1, profondita=1)))
        change('a repeated', (['condizioni'], ['a', 'a']))
        change('zz repeated', (['condizioni'], ['a', 'zz', 'zz']))
        change('16 names', (['condizioni'], [f'c{i}' for i in range(17)]))
        change('a name is needed', (['condizioni'], [1]))
        # memories
        change('want 2', (['memorie', 'm', 'w'], 17))
        change('memories m and n overlap', (['memorie', 'n', 'base'], 15))
        for k, v in ('fpga', 2), ('core', 6), ('base', 4096), ('w', 0), ('parole_per_voce', 0), ('profondita', 0), ('profondita', 4097):
            change(f'm, {k}: {v} outside', (['memorie', 'm', k], v))
        change('', (['memorie', 'm'], dict(fpga=0, core=0, base=4095, w=8, parole_per_voce=1, profondita=1)), code=0)
        change('overlap', (['memorie', 'm', 'base'], 23))
        change('past the end of the memory', (['memorie', 'n', 'base'], 4089))
        change('does not exist', (['memorie', 'n', 'core'], 1))
        # memories in pieces: c has 6 entries of 20 bits, in banks of 4
        piece = lambda f, c, b: dict(fpga=f, core=c, base=b)
        pieces = lambda: [piece(1, 3, 0), piece(0, 0, 24), piece(1, 3, 4), piece(1, 3, 6)]
        cut = lambda **other: (['memorie', 'c'], {k: v for k, v in dict(dict(w=20, parole_per_voce=2, profondita=6, banco=4, pezzi=pieces()), **other).items() if v is not ...})
        at = lambda k, **other: cut(pezzi=[dict(x, **other) if i == k else x for i, x in enumerate(pieces())])
        change('', cut(), code=0)
        change('', cut(profondita=4, pezzi=pieces()[:2]), code=0)
        change('', cut(w=16, parole_per_voce=1, pezzi=pieces()[1:3]), code=0)
        change('', cut(w=1, parole_per_voce=1, banco=32768, profondita=32769, pezzi=[piece(0, 0, 0), piece(1, 3, 0)]), (['W'], 32768), (['memorie', 'm'], ...), (['memorie', 'n'], ...), (['derivati'], ...),
               code=0)
        change('c, banco: 65536 outside 1-32768', cut(banco=65536))
        for k in 'fpga', 'core', 'base':
            change('cut in pieces, and with a place of its own', cut(**{k: 0}))
            change(f'c, {k}: missing', cut(pezzi=[*pieces()[:3], {x: v for x, v in piece(1, 3, 6).items() if x != k}]))
        for k in 'w', 'parole_per_voce', 'profondita', 'banco':
            change(f'c, {k}: 0 outside', cut(**{k: 0}))
            change(f'c, {k}: missing', cut(**{k: ...}))
        change('2 words per entry, but 33 bits want 3', cut(w=33))
        change('a bank of 3 entries is not a power of 2', cut(banco=3))
        change('pezzi: a list is needed', cut(pezzi={}))
        change('a piece has fpga, core, base', cut(pezzi=[*pieces()[:3], 7]))
        for some in pieces()[:3], pieces() + [piece(0, 0, 100)], []:
            change(f'{len(some)} pieces are not those of its size', cut(pezzi=some))
        change('1 pieces are not those of its size', cut(w=8, parole_per_voce=1, profondita=4, pezzi=pieces()[:1]))
        change('c, fpga: 2 outside', at(3, fpga=2))
        change('c, core: 6 outside', at(3, core=6))
        change('c, base: 4096 outside', at(3, base=4096))
        change('core 1 of FPGA 0 does not exist', at(0, fpga=0, core=1))
        change('', at(1, base=4092), code=0)
        change('c: goes past the end of the memory of the core', at(1, base=4093))
        change('', at(3, base=4094), code=0)                                                                  # the last bank has two entries
        change('c: goes past the end of the memory of the core', at(3, base=4095))
        change('memories c and c overlap', at(3, base=5))
        change('memories c and c overlap', at(0, base=1))
        change('memories n and c overlap', at(1, base=23))
        change('memories m and c overlap', at(1, base=13))
        change('', at(1, fpga=1, core=3, base=8), code=0)
        change('two equal names: a', (['memorie', 'a'], cut()[1]))
        # first contents
        change('', (['loadable'], ['m']), code=0)
        for v in 'm', {}, 1:
            change('loadable: a list is needed', (['loadable'], v))
        change('loadable: a name is needed', (['loadable'], [1]))
        change('loadable: m appears twice', (['loadable'], ['m', 'm']))
        for n in 'b', 'x', 'p':
            change(f'loadable: {n} is not a memory', (['loadable'], [n]))
        change('only with isa 104 or 105', (['immagini'], {}))
        image = lambda *words, n='m': (['immagini'], {n: dict(words=[list(w) for w in words])})
        with_images = lambda text, *where, **code: change(text, (['isa'], 104), (['loadable'], ['m']), *where, **code)
        for k, text in ('loadable', 'has the wrong shape'), ('derivati', 'a list is needed'):
            with_images(f'{k} is missing', image(), ([k], ...))
            with_images(text, image(), ([k], {}))
        with_images('immagini is missing')
        with_images('immagini has the wrong shape', (['immagini'], []))
        with_images('isa 104 or 105 without images', (['immagini'], {}))
        for w in (), ([0, '1'],), ([0, 'ff'], [15, '80']):
            with_images('', image(*w), code=0)
        with_images('', image([0, '1'], [3, 'fffff'], n='n'), code=0)
        with_images('is wider than 20 bits', image([3, '1fffff'], n='n'))
        with_images('is wider than 20 bits', image([3, '100000'], n='n'))
        for n in 'b', 'x':
            with_images(f'image of {n}: it is not a memory', image(n=n))
        with_images('words is missing', (['immagini'], {'m': {}}))
        with_images('words has the wrong shape', (['immagini'], {'m': dict(words={})}))
        for w in [0], [0, '1', 2], 7:
            with_images('a word is [index, value]', (['immagini'], {'m': dict(words=[w])}))
        for i in -1, 16:
            with_images(f'index of a word: {i} outside 0-15', image([i, '1']))
        with_images('index of a word: 2 outside 3-15', image([2, '1'], [2, '1']))
        with_images('index of a word: 1 outside 3-15', image([2, '1'], [1, '1']))
        with_images('an integer is needed', image(['0', '1']))
        with_images('a name is needed', image([0, 1]))
        for v in '', '0', '01', 'g', 'A', '1 ', '-1', '0x1', '1/', '1:', '1`':
            with_images('is not a hexadecimal number', image([0, v]))
        with_images('"100" is wider than 8 bits', image([0, '100']))
        with_images('path: a name is needed', (['immagini'], {'m': dict(words=[], path=1)}))
        same = lambda a, b: f'memories {a} and {b} start from the same file: fnxrt_image changes only the memory that it names'
        third = (['memorie', 'o'], dict(fpga=0, core=0, base=4000, w=8, parole_per_voce=1, profondita=1))
        for paths, may, said in (('abc', 'mno', ''), ('aab', '', ''), ('aab', 'o', ''), ('aab', 'm', same('m', 'n')), ('aab', 'n', same('m', 'n')), ('aab', 'mno', same('m', 'n')), ('abb', 'mno', same('n', 'o')), ('aba', 'mno', same('m', 'o')),
                                 ('aaa', 'mno', same('m', 'n') + '\n' + same('n', 'o')), *(('aaa', x, same('m', 'n') + '\n' + same('n', 'o')) for x in ('m', 'n', 'o', 'mo')), ((None, 'a', None), 'mno', ''), (('a', None, 'a'), 'mno', same('m', 'o'))):
            images = {n: dict(words=[], path=p) for n, p in zip('mno', paths)}
            with_images('', third, (['immagini'], images), (['loadable'], list(may)), code=0, warnings=said)
        # packs
        change('is not a register', (['pacchi', 'p', 'registro'], 'x'))
        change('is not a register', (['pacchi', 'p', 'registro'], 'm'))
        change('is not a register', (['pacchi', 'p', 'registro'], 'q'))
        change('p and q overlap', (['pacchi', 'p', 'w'], 4))
        change('q, w: ', (['pacchi', 'q', 'w'], 16))
        three = lambda **bit: {n: dict(registro='a', bit=b, w=w) for n, (b, w) in bit.items()}
        change('', (['pacchi'], three(z=(12, 8), y=(4, 8), x=(0, 4))), (['derivati'], []), code=0)
        change('x and z overlap', (['pacchi'], three(z=(4, 8), y=(12, 8), x=(0, 5))), (['derivati'], []))
        change('q, w: 0 outside 1-15', (['pacchi', 'q', 'w'], 0))
        change('q, bit', (['pacchi', 'q', 'bit'], 20))
        change('pacchi', (['pacchi'], []))
        # derived registers
        D0, D1 = ['derivati', 0], ['derivati', 1]
        change('twice', (D1 + ['registro'], 'd'))
        change('is not a register', (D1 + ['registro'], 'x'))
        change('is not a register', (D1 + ['registro'], 'p'))
        change('is not a memory', (D1 + ['memoria'], 'b'))
        change('has 8 bits and the memory 20', (D1 + ['memoria'], 'n'))
        change('comes later', (D0 + ['indirizzo'], ['r', 'e']))
        change('comes later', (D0 + ['indirizzo'], ['r', 'd']))
        change('comes later', (D0 + ['indirizzo'], ['r', 'pe']))
        change('comes later', (D0 + ['indirizzo'], ['r', 'pd']))
        change('', (D1 + ['indirizzo'], ['r', 'pd']), code=0)
        change('is not a register', (D0 + ['indirizzo'], ['r', 'm']))
        change('outside', (D0 + ['indirizzo'], ['n', 1]))
        change('outside', (D0 + ['nodi', 0, 2, 0], ['n', 0]))
        change('unknown', (D0 + ['indirizzo'], ['z', 1]))
        change('pair', (D0 + ['indirizzo'], ['k']))
        change('pair', (D0 + ['indirizzo'], ...))
        change('negative', (D0 + ['indirizzo'], ['k', -1]))
        change('negative', (D0 + ['indirizzo'], ['k', -(1 << 70)]))
        change('an integer is needed', (D0 + ['indirizzo'], ['k', 1.5]))
        change('nodi is missing', (D0 + ['nodi'], ...))

        def node(text, n, code=EPROGRAM):
            change(text, (D0 + ['nodi', 0], n), (D0 + ['indirizzo'], ['n', 0]), code=code)
        p, q, k = ['r', 'p'], ['r', 'q'], lambda v: ['k', v]        # 3 and 15 bits
        node('] is needed', ['add', 3, [p, p]])
        node('there is no operation', ['memr', 3, [p, p], []])
        node('arguments of add', ['add', 3, [p], []])
        node('arguments of add', ['add', 3, [p, p], [1]])
        node('arguments of extract', ['extract', 1, [p], []])
        node('arguments of concat', ['concat', 1, [], []])
        node('15 bits instead of 3', ['add', 3, [p, q], []])
        node('3 bits instead of 4', ['add', 4, [p, p], []])
        node('of 4 bits where 3 are needed', ['add', 3, [p, k(8)], []])
        node('of 100 bits where 3 are needed', ['add', 3, [p, k(1 << 99)], []])
        node('', ['shl', 3, [p, q], []], 0)
        node('', ['shl', 3, [p, k(1 << 99)], []], 0)
        node('', ['shl', 3, [k(7), p], []], 0)
        node('where 3 are needed', ['shl', 3, [k(8), p], []])
        node('a comparison has 1 bit', ['eq', 3, [p, p], []])
        node('15 bits instead of 3', ['eq', 1, [p, q], []])
        node('', ['eq', 1, [k(1), k(1 << 80)], []], 0)
        node('', ['slt', 1, [k(7), p], []], 0)
        node('where 3 are needed', ['slt', 1, [k(8), p], []])
        node('two constants', ['slt', 1, [k(1), k(2)], []])
        node('3 bits instead of 1', ['mux', 3, [p, p, p], []])
        node('', ['mux', 3, [k(1), p, k(5)], []], 0)
        node('outside the value', ['extract', 2, [p], [2]])
        node('', ['extract', 1, [p], [2]], 0)
        node('', ['extract', 9, [k(5)], [77]], 0)
        node('outside', ['extract', 1, [p], [1 << 32]])
        node('concat of a constant', ['concat', 4, [p, k(1)], []])
        node('wider', ['concat', 17, [p, q], []])
        node('18 bits instead of 19', ['concat', 19, [p, q], []])
        node('repl of a constant', ['repl', 4, [k(1)], []])
        node('not a multiple', ['repl', 4, [p], []])
        node('where 3 are needed', ['const', 3, [], [8]])
        node('negative', ['const', 3, [], [-1]])
        node('outside', ['add', 0, [p, p], []])
        node('', ['repl', 3 << 14, [p], []], 0)
        node('can handle 65536', ['repl', 3 << 15, [p], []], EUNSUITABLE)
        # the files
        attempt(good(), EPROGRAM, 'does not follow', (1, 2))
        attempt(good(), EPROGRAM, 'extra instructions', (1, 2, 3, 4))
        for text, code, what in (('{"isa": 4, "isa": 4}', EPROGRAM, 'repeated key "isa"'), ('[]', EPROGRAM, 'bin_sha256'), ('{', EPROGRAM, 'JSON'), ('{"bin_sha256": 3}', EPROGRAM, 'bin_sha256')):
            with open(name + '.fnxp.json', 'w') as o:
                o.write(text)
            attempt(None, code, what)
        fake.write_files(name, good(), (1, 2, 3))
        with open(name + '.fnxp.bin', 'ab') as o:
            o.write(b'x')
        attempt(None, EPROGRAM, 'bin_sha256')
        with open(name + '.fnxp.bin', 'wb') as o:
            o.write(struct.pack('<3Q', 1, 2, 4))
        attempt(None, EPROGRAM, 'bin_sha256')
        with open(name + '.fnxp.bin', 'wb') as o:       # right sha256, but not a multiple of 8
            o.write(b'x' * 25)
        with open(name + '.fnxp.json', 'w') as o:
            json.dump(dict(good(), bin_sha256=hashlib.sha256(b'x' * 25).hexdigest()), o)
        attempt(None, EPROGRAM, 'bin_sha256')
        os.remove(name + '.fnxp.bin')
        attempt(None, EFILE, 'fnxp.bin')
        os.remove(name + '.fnxp.json')
        attempt(None, EFILE, 'fnxp.json')
        # the incomplete backend
        fake.write_files(name, good(), (1, 2, 3))
        for missing in ('program', 'load', 'read', 'write', 'write_cycle', 'held_inputs', 'run', None):
            s = Mute().backend
            if missing:
                setattr(s, missing, lib.FUNCTIONS[missing]())
            else:
                s = None
            try:
                lib.Rt(name, s)
                assert False
            except lib.LibError as e:
                assert e.code == EARGUMENT
            cases += 1
        # what it says of the names
        rt = lib.Rt(name, Mute().backend)
        sees = {(x['scope'], x['name']): (x['type'], x['w'], x['entries'], x['place'], x['derived']) for x in rt.info}
        none = lib.NO_PLACE
        assert sees == {(0, 'a'): (0, 20, 1, none, 0), (0, 'b'): (0, 1, 1, none, 0), (0, 'd'): (0, 8, 1, none, 1), (0, 'e'): (0, 8, 1, none, 1), (0, 'p'): (1, 3, 1, none, 0), (0, 'q'): (1, 15, 1, none, 0),
                        (0, 'pd'): (1, 4, 1, none, 1), (0, 'pe'): (1, 8, 1, none, 1),
                        (0, 'm'): (2, 8, 16, none, 0), (0, 'n'): (2, 20, 4, none, 0), (1, 'a'): (3, 3, 1, 0, 0), (2, 'a'): (4, 16, 1, 0, 0), (2, 'u'): (4, 16, 1, 1, 0)}, sees
        for (scope, n), h in rt.h.items():
            assert lib.L.fnxrt_find(rt.r, scope, n.encode()) == h
        assert lib.L.fnxrt_find(rt.r, 0, b'zz') == -1 == lib.L.fnxrt_find(rt.r, 1, b'b') == lib.L.fnxrt_condition(rt.r, b'b') and lib.L.fnxrt_condition(rt.r, b'zz') == 1 and lib.L.fnxrt_condition(rt.r, b'a') == 0
        assert lib.L.fnxrt_info(rt.r, 13, C.byref(lib.Info())) == lib.L.fnxrt_info(rt.r, -1, C.byref(lib.Info())) == EARGUMENT
        assert lib.L.fnxrt_input_words(rt.r) == 1 and lib.L.fnxrt_output_words(rt.r) == 2
        rt.load()
        for n in 'd', 'pd', 'pe':
            try:
                rt.deposit([(n, 0, [0])])
                assert False, f'deposit into derived register {n}'
            except lib.LibError as e:
                assert e.code == EARGUMENT and 'derived' in e.text
        rt.close()
        # long names: the texts give them whole
        long_name = 'module/' * 40
        change(f'{long_name}x: lives in {long_name}y, which', (['pacchi', long_name + 'x'], dict(registro=long_name + 'y', bit=0, w=1)))
        change('n' * 300, (['registri', 'n' * 5000], dict(w=0, padrone=[], copie=[])))
        # a file that gives fewer bytes than it declares
        short_file = '/sys/kernel/mm/transparent_hugepage/enabled'
        if os.path.exists(short_file):
            fake.write_files(name, good(), (1, 2, 3))
            os.remove(name + '.fnxp.bin')
            os.symlink(short_file, name + '.fnxp.bin')
            attempt(None, EFILE, 'cannot be read to the end')
            os.remove(name + '.fnxp.bin')
        # a folder in place of a file
        os.remove(name + '.fnxp.json')
        os.mkdir(name + '.fnxp.json')
        attempt(None, EFILE, 'cannot be read')
        os.rmdir(name + '.fnxp.json')
        # after a failed opening every function gives an error, and the backend is not touched any more
        fake.write_files(name, good(), (1, 2, 3))
        for from_backend, code in (None, EPROGRAM), (EPROGRAM, EPROGRAM), (EUNSUITABLE, EUNSUITABLE), (99, lib.EBACKEND):
            m, calls, r = Mute(), [], C.c_void_p()
            for n in 'program', 'load', 'read', 'write', 'write_cycle', 'held_inputs', 'run':
                setattr(m.backend, n, lib.FUNCTIONS[n](lambda *_a, n=n: calls.append(n) or (from_backend if n == 'program' else 0)))
            if from_backend is None:
                fake.write_files(name, dict(good(), F=0), (1, 2, 3))
            else:
                fake.write_files(name, good(), (1, 2, 3))
            if from_backend == 99:              # the text may fill the whole space, without a final zero
                m.backend.program = lib.FUNCTIONS['program'](lambda *a: calls.append('program') or C.memmove(a[-1], b'x' * 256, 256) and 99)
            L, v, f = lib.L, (lib.u32 * 9)(), C.c_void_p()
            assert L.fnxrt_open(C.byref(r), name.encode(), C.byref(m.backend)) == code and L.fnxrt_error(r)
            assert from_backend != 99 or L.fnxrt_error(r).endswith(b': ' + b'x' * 256)
            assert {L.fnxrt_load(r), L.fnxrt_read(r, 0, 0, 1, v), L.fnxrt_deposit(r, None, 0), L.fnxrt_set_input(r, 0, v), L.fnxrt_run(r, 1, 0, None, None), L.fnxrt_drop_groups(r),
                    L.fnxrt_snapshot(r, C.byref(f)), L.fnxrt_restore(r, None), L.fnxrt_snap_read(r, b'x', C.byref(f))} == {lib.ESTATE}
            assert L.fnxrt_error(r).decode() == 'the program was not opened'
            assert L.fnxrt_count(r) == 0 and L.fnxrt_find(r, 0, b'a') == L.fnxrt_condition(r, b'a') == -1 and L.fnxrt_info(r, 0, C.byref(lib.Info())) == EARGUMENT
            assert L.fnxrt_warnings(r) == b'' and L.fnxrt_cycle(r) == L.fnxrt_queued_groups(r) == 0
            assert calls == ([] if from_backend is None else ['program']), calls
            L.fnxrt_close(r)
            cases += 1
    return f'{cases} programs'


def check_accesses():
    """words in a row in a single call, and never more than 32768 at a time: registers, memories, copies outside"""
    import fake
    import fnx
    import lib
    import sequences
    N = 33000                                   # words of the wide register, over 20 cores
    f = fnx.Fnx()
    f.nome, f.clock = 'big', 'clk'
    g, h, x = f.registro('g', 16 * N, 0), f.registro('h', 5, 3), f.ingresso('x', 5)
    m = f.memoria('m', 40, 10922, 'm')          # 3 words per entry: 32766 in all, as many as fit in one call
    f.prossimo(g, g)
    f.prossimo(h, x)
    f.scrivi(m, f.op('extract', 1, [x], [0]), f.op('concat', 14, [f.op('const', 9, [], [0]), x]), f.op('extract', 40, [g], [3]))
    f.uscita('h', h)
    f = fnx.leggi_testo(f.testo())

    class Chip(fake.Chip):
        def __init__(self, rnd, alternating, _f=None):
            super().__init__(rnd, alternating, f)
            step = 2 if alternating else 1      # in the alternating form every other place is used
            per_core = 2000 // step
            self.core[:] = [(p, c) for p in range(2) for c in range(20)]
            self.registers.clear()
            self.registers.update(g=dict(w=16 * N, padrone=[[i // per_core // 20, i // per_core % 20, i % per_core * step] for i in range(N)], copie=[]), h=dict(w=5, padrone=[[1, 19, 2010]], copie=[]))
            self.outside_copy = {('g', i): [(0, i)] for i in range(N)} if alternating else {}
            self.outputs.update(h=dict(w=5, parole=[[1, 19, 2020]]))
            self.memories.update(m=dict(fpga=1, core=2, base=0, w=40, parole_per_voce=3, profondita=10922))
            self.packs.clear()
            self.doc.update(F=2, NX=20, W=32768, core=[dict(fpga=p, core=c, inizio=0, lunghezza=0) for p, c in self.core])
            self.instructions, self.arrives = [], [True]

    class FakeMachine(fake.FakeMachine):
        @staticmethod
        def outside_copy(p, k):
            return p[0], fake.SP_OUTSIDE | p[1] + 40000 * (k & 1)
    originals = fake.Chip, fake.FakeMachine
    fake.Chip, fake.FakeMachine = Chip, FakeMachine
    try:
        with tempfile.TemporaryDirectory() as t:
            for alternating in (False, True):
                p = sequences.Scenario(5, alternating, t)
                chunks_g = N if alternating else 17             # 16 full cores and one half full
                calls_of = lambda what, fn: (p.f.call_counts.clear(), fn(), p.f.call_counts[what])[2]
                v = random.Random(1).getrandbits(16 * N)
                assert calls_of('write', lambda: p.rt.deposit([('g', 0, [v])])) == chunks_g + 2 * alternating, 'writes of g'
                p.ref.deposit([('g', 0, [v])])
                assert calls_of('read', lambda: p.rt.read(lib.STATE, 'g')) == chunks_g, 'reads of g'
                assert calls_of('read', lambda: p.rt.read(lib.STATE, 'm', 0, 10922)) == 1, 'reads of m'
                assert calls_of('read', lambda: p.rt.read(lib.STATE, 'm', 5, 0)) == 0, 'reads of no entry'
                p.run(3, 1, 0)
                p.f.asked_cycles.clear()
                p.rt.read(lib.OUTPUT, 'h')
                assert p.f.asked_cycles == ({2} if alternating else set()), "the output is in the place of the previous cycle"
                p.check_same()
                snap, state = [], p.ref.snap()
                assert calls_of('read', lambda: snap.append(p.rt.snapshot())) == chunks_g + 3, 'snapshot'       # g, h, the output, m
                assert calls_of('write', lambda: p.rt.restore(snap[0])) == chunks_g + 2 * alternating + 3, 'restore'
                p.check_same()
                p.rt.save(snap[0], os.path.join(t, 'f'))        # longer than one read block
                p.run(1, 1, 0)
                p.rt.restore(z := p.rt.snap_from(os.path.join(t, 'f')))
                p.ref.put_back(state)
                p.check_same()
                lib.L.fnxrt_snap_free(z)
                lib.L.fnxrt_snap_free(snap[0])
                p.close()
    finally:
        fake.Chip, fake.FakeMachine = originals
    return f'{N} words in a row'


def check_limits():
    """derived registers that read the largest memory there can be, in the last core of the last FPGA, with addresses inside and outside;
    a snapshot file that declares 2^60 groups in a program without inputs"""
    import fake
    import lib
    cases, r = 0, random.Random(1)
    with tempfile.TemporaryDirectory() as t:
        name, file = os.path.join(t, 'p'), os.path.join(t, 'f')
        for w, entries, base in (16, 32768, 0), (16, 32767, 1), (48, 10922, 2), (32000, 16, 768):
            for wi in 16, 100:
                np, ni, places = -(-w // 16), -(-wi // 16), collections.defaultdict(int)

                def read(_x, f, a, d, n, _e):
                    for i in range(n):
                        d[i] = places[f, a + i]
                    return a >> 20 != 2047      # the other cores do not exist

                def write(_x, f, a, d, n, _e):
                    for i in range(n):
                        places[f, a + i] = d[i]
                    return a >> 20 != 2047
                s = lib.Backend(x=None)
                for n in ('program', 'load', 'read', 'write', 'write_cycle', 'held_inputs', 'run'):
                    setattr(s, n, lib.FUNCTIONS[n](dict(read=read, write=write).get(n, lambda *_a: 0)))
                fake.write_files(name, dict(
                    isa=4, voli=1, F=8, NX=1, NY=2048, R=2048, W=32768, core=[dict(fpga=f, core=2047, inizio=0, lunghezza=0) for f in (0, 7)],
                    registri={'i': dict(w=wi, padrone=[[7, 2047, 2047 - q] for q in range(ni)], copie=[]),
                              'd': dict(w=w, padrone=[[0, 2047, q] for q in range(2000)][:np], copie=[[[7, 2047, q] for q in range(np)]])},
                    uscite={}, ingressi={}, memorie={'m': dict(fpga=7, core=2047, base=base, w=w, parole_per_voce=np, profondita=entries)}, loadable=['m'],
                    derivati=[dict(registro='d', memoria='m', nodi=[], indirizzo=['r', 'i'])]))
                rt = lib.Rt(name, s)
                rt.load()
                v = [r.getrandbits(w) for _ in range(entries)]
                rt.deposit([('m', 0, v)])
                assert rt.read(lib.STATE, 'm', 0, entries) == v
                for i in {x & (1 << wi) - 1 for x in (0, 1, 1023, 1024, 4095, 4096, entries - 1, entries, 65535, 65536, (1 << 32) + 5, (1 << 100) - 1, r.randrange(entries), r.randrange(entries))}:
                    rt.deposit([('i', 0, [i])])
                    wanted = v[i] if i < entries else 0
                    assert rt.read(lib.STATE, 'd') == wanted, f'{entries} entries of {w} bits, address {i}'
                    for q in range(np):         # the copy on the other FPGA
                        assert places[7, 2047 << 20 | q] == wanted >> 16 * q & 0xffff
                    cases += 1
                f = rt.snapshot()
                rt.save(f, file)
                lib.L.fnxrt_snap_free(f)
                with open(file, 'rb') as o:
                    x = bytearray(o.read()[:-32])
                x[48:56] = struct.pack('<Q', 1 << 60)
                with open(file, 'wb') as o:
                    o.write(x + hashlib.sha256(x).digest())
                lib.L.fnxrt_snap_free(rt.snap_from(file))
                rt.close()
    return f'{cases} derived registers'


def check_lane():
    """isa 5: the third file, the lane that goes to the backend before the program, and names that live in the lane, which is core NX * NY"""
    import fake
    import lib
    from lib import EFILE, EMEMORY, EPROGRAM, EUNSUITABLE
    words = [0x1122334455667788 + (i << 64) + (i << 100) for i in range(5)]
    data = b''.join(w.to_bytes(16, 'little') for w in words)
    slots = lambda *n: [[sum(n[:i]), x] for i, x in enumerate(n)]
    first, second = slots(1, 0, 0, 2, 0, 0, 0, 0), [[a + 3, n] for a, n in slots(0, 0, 0, 0, 0, 0, 0, 2)]
    good = lambda: dict(
        isa=5, voli=1, F=3, NX=2, NY=1, R=2048, W=16, Lf=4, Sc=4, Pc=4096, corsia_sha256=hashlib.sha256(data).hexdigest(),
        corsie=[dict(fpga=2, posti=copy.deepcopy(first)), dict(fpga=0, posti=copy.deepcopy(second))],
        core=[dict(fpga=0, core=0, inizio=0, lunghezza=0), dict(fpga=1, core=1, inizio=0, lunghezza=0)],
        registri={'a': dict(w=20, padrone=[[0, 2, 4095], [2, 2, 2048]], copie=[[[0, 0, 7], [2, 2, 2048]]]), 'b': dict(w=16, padrone=[[1, 1, 2047]], copie=[[[0, 2, 0]]])},
        uscite={'o': dict(w=32, parole=[[2, 2, 9], [1, 1, 3]])}, ingressi={}, memorie={'m': dict(fpga=0, core=0, base=0, w=8, parole_per_voce=1, profondita=4)}, loadable=['m'], derivati=[])
    cases = 0
    with tempfile.TemporaryDirectory() as t:
        name = os.path.join(t, 'p')

        class Machine:
            def __init__(self, lane=True, fault=0):
                self.places, self.calls, self.fault = {}, [], fault
                self.s = lib.Backend(x=None)
                for n in ('program', 'load', 'read', 'write', 'write_cycle', 'held_inputs', 'run', *(['lane'] if lane else [])):
                    setattr(self.s, n, lib.FUNCTIONS[n](getattr(self, n, lambda *_a: 0)))

            def lane(self, _x, w, n, e):
                self.calls.append(('lane', [w[2 * i] | w[2 * i + 1] << 64 for i in range(n)]))
                if self.fault:
                    C.memmove(e, b'no lane today\0', 14)
                return self.fault

            def program(self, _x, _doc, _w, n, _e):
                self.calls.append(('program', n))
                return 0

            def read(self, _x, f, a, d, n, _e):
                for i in range(n):
                    d[i] = self.places.get((f, a + i), 0)
                return 0

            def write(self, _x, f, a, d, n, _e):
                for i in range(n):
                    self.places[f, a + i] = d[i]
                return 0

            def run(self, _x, c, done, _e):
                done[0] = c[0].N
                return any(c[0].outputs(c[0].n, c[0].j0 + k, (C.c_uint32 * 1)(), 0) for k in range(c[0].N))

        def opens(doc=None, third=data, lane=True, fault=0):
            fake.write_files(name, doc or good())
            if third is not None:
                with open(name + '.fnxc.bin', 'wb') as o:
                    o.write(third)
            elif os.path.exists(name + '.fnxc.bin'):
                os.remove(name + '.fnxc.bin')
            m = Machine(lane, fault)
            return m, lib.Rt(name, m.s)

        m, rt = opens()
        assert m.calls == [('lane', words), ('program', 0)], m.calls
        rt.load()
        rt.deposit([('a', 0, [0xabcde]), ('b', 0, [0x1234])])
        assert m.places == {(0, 2 << 20 | 4095): 0xbcde, (2, 2 << 20 | 2048): 0xa, (0, 7): 0xbcde, (1, 1 << 20 | 2047): 0x1234, (0, 2 << 20): 0x1234}, m.places
        m.places.update({(2, 2 << 20 | 9): 0x5555, (1, 1 << 20 | 3): 0x6666})
        assert rt.run(1)[:2] == (0, 1)
        assert (rt.read(lib.STATE, 'a'), rt.read(lib.STATE, 'b'), rt.read(lib.OUTPUT, 'o')) == (0xabcde, 0x1234, 0x66665555)
        f, before = rt.snapshot(), dict(m.places)
        rt.deposit([('a', 0, [0]), ('b', 0, [1])])
        assert m.places != before
        rt.restore(f)
        lib.L.fnxrt_snap_free(f)
        assert {k: m.places[k] for k in before} == before, 'the snapshot has forgotten the lane'
        rt.close()
        empty = dict(good(), corsie=[], corsia_sha256=hashlib.sha256(b'').hexdigest(), registri={}, uscite={})
        m, rt = opens(empty, b'')
        assert m.calls == [('lane', []), ('program', 0)], m.calls
        rt.close()
        m, rt = opens(dict(empty, isa=4, corsia_sha256=7), None)                        # with isa 4 nobody looks for a lane
        assert m.calls == [('program', 0)], m.calls
        rt.close()

        def refused(code, text, doc=None, **k):
            nonlocal cases
            cases += 1
            try:
                opens(doc, **k)[1].close()
                got = 0, ''
            except lib.LibError as e:
                got = e.code, e.text
            assert got[0] == code and text in got[1], f'{text}: {got}'
        refused(EFILE, '.fnxc.bin', third=None)
        refused(EUNSUITABLE, 'does not take a program with the lane', lane=False)
        refused(EUNSUITABLE, 'no lane today', fault=EUNSUITABLE)
        refused(EPROGRAM, 'corsia_sha256', third=data[:-1])
        refused(EPROGRAM, 'corsia_sha256', third=data[:-16])
        x = data + bytes(8)
        refused(EPROGRAM, 'corsia_sha256', dict(good(), corsia_sha256=hashlib.sha256(x).hexdigest()), third=x)
        x = data + bytes(16)
        refused(EPROGRAM, '1 extra words', dict(good(), corsia_sha256=hashlib.sha256(x).hexdigest()), third=x)
        # isa 105: all that is asked of isa 5 and all that is asked of isa 104. The register `d` of the lane holds what the memory has at the address `b`
        filled = dict(good(), isa=105, immagini={'m': dict(path=None, words=[[0, 'a5'], [3, '7e']])}, derivati=[dict(registro='d', memoria='m', nodi=[], indirizzo=['r', 'b'])],
                      registri=dict(good()['registri'], b=dict(w=2, padrone=[[1, 1, 2047]], copie=[]), d=dict(w=8, padrone=[[2, 2, 4000]], copie=[])))
        m, rt = opens(filled)
        assert m.calls == [('lane', words), ('program', 0)], m.calls
        rt.load()
        assert m.places == {(0, 1 << 18): 0xa5, (0, 1 << 18 | 1): 0, (0, 1 << 18 | 2): 0, (0, 1 << 18 | 3): 0x7e, (2, 2 << 20 | 4000): 0xa5}, m.places
        rt.deposit([('b', 0, [3])])
        assert m.places[2, 2 << 20 | 4000] == rt.read(lib.STATE, 'd') == 0x7e
        rt.image('m', [1, 2, 3, 4])
        rt.load()
        assert [m.places[0, 1 << 18 | i] for i in range(4)] == [1, 2, 3, 4] and m.places[2, 2 << 20 | 4000] == 4, m.places          # this machine keeps `b` through a load
        rt.close()
        refused(EPROGRAM, 'immagini is missing', dict(good(), isa=105))
        refused(EPROGRAM, 'isa 104 or 105 without images', dict(filled, immagini={}))
        refused(EPROGRAM, 'only with isa 104 or 105', dict(filled, isa=5))
        refused(EPROGRAM, 'at most 2047 cores', dict(filled, NX=2, NY=1024))
        refused(EFILE, '.fnxc.bin', filled, third=None)
        refused(EUNSUITABLE, 'does not take a program with the lane', filled, lane=False)
        for v in (0, 3, 6, 7, 103, 106):
            refused(EPROGRAM, f'isa {v}', dict(good(), isa=v))
        for k in ('Lf', 'Sc', 'Pc', 'corsie', 'corsia_sha256'):
            refused(EPROGRAM, k, {a: b for a, b in good().items() if a != k}, third=None)               # before the file is looked for
            refused(EPROGRAM, k, dict(good(), **{k: 1.5}))
        refused(EPROGRAM, 'at most 2047 cores', dict(good(), NX=2, NY=1024))
        big = dict(empty, NX=2047, core=[dict(fpga=0, core=2046, inizio=0, lunghezza=0)], corsie=[dict(fpga=0, posti=slots(*[0] * 8))], registri={'a': dict(w=16, padrone=[[0, 2047, 4095]], copie=[])},
                   memorie={}, loadable=[])
        m, rt = opens(big, b'')
        rt.load()
        rt.deposit([('a', 0, [5])])
        assert m.places == {(0, 2047 << 20 | 4095): 5}
        rt.close()

        def spoiled(change, code, text):
            doc = good()
            change(doc)
            refused(code, text, doc)

        def put(place, value):
            def f(doc):
                x = doc
                for k in place[:-1]:
                    x = x[k]
                x[place[-1]] = value
            return f
        a = ('registri', 'a', 'padrone', 0)
        for place, value, text in (
                (('corsie', 0, 'fpga'), 3, 'fpga'), (('corsie', 0, 'fpga'), 0, 'two lanes'), (('corsie', 0, 'fpga'), None, 'fpga'), (('corsie', 0, 'posti'), 7, 'posti'),
                (('corsie', 0, 'posti'), first[:7], '7 slots'), (('corsie', 0, 'posti'), [*first, [3, 0]], '9 slots'), (('corsie', 0, 'posti', 0), [0, 1, 2], 'a slot is'), (('corsie', 0, 'posti', 0), 3, 'a slot is'),
                (('corsie', 0, 'posti', 0), [1, 1], 'does not follow'), (('corsie', 0, 'posti', 0), [0, 2], 'does not follow'), (('corsie', 1, 'posti', 7), [3, 3], 'goes past the end'),
                (('corsie', 1, 'posti', 7), [3, 1], '1 extra words'), (('corsie', 0, 'posti', 0), [0, -1], 'slot'), (('corsie', 0, 'posti', 0), ['0', 1], 'slot'),
                (a, [0, 2, 4096], '4096 outside'), (a, [0, 3, 0], '3 outside'), (a, [1, 2, 0], 'does not exist'), (a, [0, 1, 0], 'does not exist'), (a, [0, 0, 2048], '2048 outside'),
                (('registri', 'b', 'padrone', 0), [0, 2, 4095], 'already taken'), (('uscite', 'o', 'parole', 0), [2, 2, 2048], 'belongs to a register'),
                (('memorie', 'm', 'core'), 2, 'core')):
            spoiled(put(place, value), EPROGRAM, text)
        refused(EPROGRAM, 'outside', dict(good(), isa=4))                               # the same places, in a program that has no lane
        n = 1
        while n:                                                # one request of memory refused at a time
            fake.write_files(name, good())
            with open(name + '.fnxc.bin', 'wb') as o:
                o.write(data)
            m = Machine()
            lib.alloc.value = n
            try:
                lib.Rt(name, m.s).close()
                code = 0
            except lib.LibError as e:
                code = e.code
            reached, lib.alloc.value = lib.alloc.value == 0, 0
            assert code == (EMEMORY if reached else 0), f'request {n}: {code}'
            n, cases = n + 1 if reached else 0, cases + 1
    return f'{cases} programs refused or without memory'


def check_shape():
    """no global variables, no prints, exits or network; the headers also work in C++ and in strict C"""
    root = os.path.join(HERE, '..')
    archive = os.path.join(root, 'build', 'libfnxrt.a')
    ask = lambda *a: subprocess.run([*a, archive], capture_output=True, text=True, check=True).stdout.split('\n')
    data = [r.split() for r in ask('size', '-A') if r.split() and r.split()[0] in ('.data', '.bss', '.tdata', '.tbss')]
    assert len(data) >= 12 and all(int(n) == 0 for _s, n, _a in data), f'global variables: {data}'
    x = ask('nm')
    defined = {r.split()[2] for r in x if len(r.split()) == 3}
    undefined = {r.split()[1] for r in x if len(r.split()) == 2 and r.split()[0] == 'U'} - defined
    allowed = set('malloc calloc realloc free memcpy memmove memset memcmp memchr strlen strcmp strchr strcpy strcat qsort snprintf vsnprintf fopen fclose fread fwrite fseek ftell fgetc getc '
               'rename remove __stack_chk_fail __snprintf_chk __vsnprintf_chk __memcpy_chk __strcpy_chk __strcat_chk _GLOBAL_OFFSET_TABLE_'.split())
    assert all(n.startswith('fnx') for n in defined if n in {r.split()[2] for r in x if ' T ' in r}), 'names without a prefix: they clash with those of whoever links the library'
    assert undefined <= allowed, f'calls that must not be there: {undefined - allowed}'
    for cmd in (['gcc', '-std=c99', '-pedantic', '-xc'], ['g++', '-std=c++11', '-xc++']):
        subprocess.run(cmd + ['-Wall', '-Wextra', '-Werror', '-fsyntax-only', '-'], input='#include "fnx_rt.h"\nint main(void) { return FNXRT_OK; }\n', text=True, check=True, cwd=os.path.join(root, 'include'))
    return f'{len(undefined)} functions of the C library'


# ---------------------------------------------------------------------------------------------- all
def jobs(seeds):
    """(name, function, arguments), independent chunks"""
    in_chunks = lambda name, f, total, size: [(name, f, (a, min(a + size, total))) for a in range(0, total, size)]
    singles = [(n[6:], f, ()) for n, f in globals().items() if n.startswith('check_') and n not in ('check_json', 'check_operations', 'check_sequences', 'check_images')]
    return singles + in_chunks('json', check_json, seeds, 500) + in_chunks('operations', check_operations, seeds, 250) + in_chunks('sequences', check_sequences, seeds, 200) + in_chunks('images', check_images, (seeds + 3) // 4, 100)


def execute(f, a):
    """one test; at the end the library must have given back all the memory"""
    import lib
    before = lib.live.value
    text = f(*a)
    assert lib.live.value == before, f'{lib.live.value - before} pieces of memory never given back'
    return text


def do_chunk(n, seeds):
    name, f, a = jobs(seeds)[n]
    t = time.time()
    return name, a, execute(f, a), time.time() - t


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--asan', action='store_true')
    p.add_argument('--processes', type=int, default=os.cpu_count())
    p.add_argument('--seeds', type=int, default=4000)
    p.add_argument('names', nargs='*')
    o = p.parse_args()
    if unknown := set(o.names) - {n for n, _f, _a in jobs(1)}:
        p.error(f'tests that do not exist: {unknown}')
    if 'FNXRT_LIB' not in os.environ:           # never test a library older than the sources
        subprocess.run(['make', '-s', '-C', os.path.join(HERE, '..')], check=True)
    if o.asan and 'FNXRT_LIB' not in os.environ:        # Python restarts with AddressSanitizer loaded first, which also sees Python's memory
        asan = subprocess.run(['gcc', '-print-file-name=libasan.so'], capture_output=True, text=True, check=True).stdout.strip()
        os.environ.update(FNXRT_LIB=os.path.join(HERE, '..', 'build', 'tests-asan.so'), LD_PRELOAD=asan, PYTHONMALLOC='malloc', ASAN_OPTIONS='detect_leaks=0:abort_on_error=0', UBSAN_OPTIONS='print_stacktrace=1')
        os.execv(sys.executable, [sys.executable, *sys.argv])
    chosen = [i for i, (n, _f, _a) in enumerate(jobs(o.seeds)) if not o.names or n in o.names]
    t = time.time()
    sums = collections.defaultdict(list)
    with cf.ProcessPoolExecutor(o.processes) as e:
        pending = [e.submit(do_chunk, i, o.seeds) for i in chosen]
        for f in cf.as_completed(pending):
            try:
                name, _a, text, s = f.result()
            except BaseException as x:
                for g in pending:
                    g.cancel()
                print(f'FAILED: {type(x).__name__}: {x}', flush=True)
                e.shutdown(wait=False, cancel_futures=True)
                sys.exit(1)
            sums[name].append((s, text))
    for name, x in sums.items():
        print(f'{name}: {len(x)} chunks, {sum(s for s, _t in x):.1f} s; {x[0][1]}')
    print(f'ALL PASSED: {len(chosen)} chunks in {time.time() - t:.0f} s with {o.processes} processes' + (' (AddressSanitizer and UBSan)' if o.asan else ''))


if __name__ == '__main__':
    main()
