"""The library as seen from Python (ctypes): functions, structures and a handy class with the values as integers."""
import ctypes as C
import os

HERE = os.path.dirname(os.path.abspath(__file__))
u32, u64, P = C.c_uint32, C.c_uint64, C.POINTER
(OK, EARGUMENT, EPROGRAM, EUNSUITABLE, ESTATE, EBACKEND, ETIMEOUT, EMACHINE, EBENCH, EFILE, EMEMORY) = range(11)
STATE, INPUT, OUTPUT = range(3)
REGISTER, PART, MEMORY, PORT_IN, PORT_OUT = range(5)
NO_PLACE = C.c_size_t(-1).value
U32P = P(u32)


class Place(C.Structure):
    _fields_ = [('fpga', u32), ('address', u32)]


F_GROUP = C.CFUNCTYPE(C.c_int, C.c_void_p, u64, U32P)
F_OUTPUTS = C.CFUNCTYPE(C.c_int, C.c_void_p, u64, U32P, u32)
F_BENCH_OUTPUTS = C.CFUNCTYPE(C.c_int, C.c_void_p, u64, U32P)


class Run(C.Structure):
    _fields_ = [('j0', u64), ('N', u32), ('mask', C.c_uint16), ('held', C.c_int), ('reactive', C.c_int), ('n', C.c_void_p),
                ('group', F_GROUP), ('outputs', F_OUTPUTS)]


ERR = P(C.c_char)
FUNCTIONS = {'program': C.CFUNCTYPE(C.c_int, C.c_void_p, C.c_void_p, P(u64), C.c_size_t, ERR),
            'warnings': C.CFUNCTYPE(C.c_void_p, C.c_void_p),
            'load': C.CFUNCTYPE(C.c_int, C.c_void_p, ERR),
            'read': C.CFUNCTYPE(C.c_int, C.c_void_p, u32, u32, U32P, u32, ERR),
            'write': C.CFUNCTYPE(C.c_int, C.c_void_p, u32, u32, U32P, u32, ERR),
            'write_cycle': C.CFUNCTYPE(C.c_int, C.c_void_p, u64, ERR),
            'held_inputs': C.CFUNCTYPE(C.c_int, C.c_void_p, U32P, ERR),
            'run': C.CFUNCTYPE(C.c_int, C.c_void_p, P(Run), U32P, ERR),
            'place': C.CFUNCTYPE(u32, C.c_void_p, u32, u32, u32, u64),
            'outside': C.CFUNCTYPE(C.c_size_t, C.c_void_p, u32, u32, u64, P(Place), C.c_size_t),
            'arrives': C.CFUNCTYPE(C.c_int, C.c_void_p, u32),
            'lane': C.CFUNCTYPE(C.c_int, C.c_void_p, P(u64), C.c_size_t, ERR)}


class Backend(C.Structure):
    _fields_ = [('x', C.c_void_p)] + list(FUNCTIONS.items())


class Info(C.Structure):
    _fields_ = [('name', C.c_char_p), ('scope', C.c_int), ('type', C.c_int), ('width', u32), ('depth', u32),
                ('place', C.c_size_t), ('derived', C.c_int)]


class Dep(C.Structure):
    _fields_ = [('h', C.c_int), ('entry', u32), ('n', u32), ('val', U32P)]


class Bench(C.Structure):
    _fields_ = [('x', C.c_void_p), ('inputs', F_GROUP), ('outputs', F_BENCH_OUTPUTS), ('reactive', C.c_int)]


class Outcome(C.Structure):
    _fields_ = [('done', u64), ('stopped', C.c_int), ('word', C.c_int)]


def load_library():
    l = C.CDLL(os.environ.get('FNXRT_LIB') or os.path.join(HERE, '..', 'build', 'tests.so'))
    V, I = C.c_void_p, C.c_int
    for name, returns, takes in [
            ('open', I, [P(V), C.c_char_p, P(Backend)]), ('close', None, [V]), ('error', C.c_char_p, [V]),
            ('warnings', C.c_char_p, [V]), ('load', I, [V]), ('cycle', u64, [V]), ('set', I, [V, I, u64]),
            ('count', I, [V]), ('find', I, [V, I, C.c_char_p]), ('info', I, [V, I, P(Info)]), ('condition', I, [V, C.c_char_p]),
            ('input_words', C.c_size_t, [V]), ('output_words', C.c_size_t, [V]), ('read', I, [V, I, u32, u32, U32P]),
            ('deposit', I, [V, P(Dep), C.c_size_t]), ('image', I, [V, I, u32, U32P]), ('set_input', I, [V, I, U32P]),
            ('run', I, [V, u64, C.c_uint16, P(Bench), P(Outcome)]), ('queued_groups', C.c_size_t, [V]), ('drop_groups', I, [V]),
            ('snapshot', I, [V, P(V)]), ('restore', I, [V, V]), ('snap_cycle', u64, [V]), ('snap_save', I, [V, V, C.c_char_p]),
            ('snap_read', I, [V, C.c_char_p, P(V)]), ('snap_free', None, [V])]:
        f = getattr(l, 'fnxrt_' + name)
        f.restype, f.argtypes = returns, takes
    return l


L = load_library()
alloc = C.c_long.in_dll(L, 'fnx_test_alloc')             # the memory request that fails (memory.c)
exhausted = C.c_long.in_dll(L, 'fnx_test_exhausted')     # 1: from that one on they all fail
short_write = C.c_long.in_dll(L, 'fnx_test_write')       # the fwrite that writes less than it should
live = C.c_long.in_dll(L, 'fnx_test_live')               # how much memory is taken and not given back yet


def words(w):
    return (w + 31) // 32


def to_words(v, n):
    """integer -> n 32-bit words"""
    return (u32 * max(n, 1)).from_buffer_copy(v.to_bytes(4 * max(n, 1), 'little'))


def from_words(p, n, start=0):
    return int.from_bytes(C.string_at(C.addressof(p.contents) + 4 * start if isinstance(p, U32P) else C.addressof(p) + 4 * start, 4 * n), 'little')


def put(p, start, v, n):
    """integer v into n words of a pointer, from word `start`"""
    C.memmove(C.addressof(p.contents) + 4 * start, v.to_bytes(4 * n, 'little'), 4 * n)


class LibError(Exception):
    def __init__(self, code, text):
        super().__init__(f'{code}: {text}')
        self.code, self.text = code, text


class Rt:
    """An open library. A code other than 0 becomes a `LibError`."""

    def __init__(self, program, backend):
        self.r, self.backend = C.c_void_p(), backend
        e = L.fnxrt_open(C.byref(self.r), program.encode(), C.byref(backend) if backend else None)
        if e:
            x = LibError(e, L.fnxrt_error(self.r).decode(errors='replace'))
            x.warnings = L.fnxrt_warnings(self.r).decode(errors='replace') if self.r else ''
            L.fnxrt_close(self.r)
            self.r = None
            raise x
        self.info = []
        for h in range(L.fnxrt_count(self.r)):
            i = Info()
            assert L.fnxrt_info(self.r, h, C.byref(i)) == OK
            self.info.append(dict(name=i.name.decode(), scope=i.scope, type=i.type, w=i.width, entries=i.depth, place=i.place,
                                  derived=i.derived))
        self.h = {(x['scope'], x['name']): h for h, x in enumerate(self.info)}

    def close(self):
        L.fnxrt_close(self.r)
        self.r = None

    def _(self, e):
        if e:
            raise LibError(e, L.fnxrt_error(self.r).decode(errors='replace'))

    def load(self): self._(L.fnxrt_load(self.r))
    def set(self, n): self._(L.fnxrt_set(self.r, 0, n))
    def cycle(self): return L.fnxrt_cycle(self.r)
    def queued(self): return L.fnxrt_queued_groups(self.r)
    def drop(self): self._(L.fnxrt_drop_groups(self.r))

    def read(self, scope, name, entry=0, n=1):
        h = self.h[scope, name]
        p = words(self.info[h]['w'])
        d = (u32 * (p * n + 1))(*[0xdeadbeef] * (p * n + 1))      # the caller may give dirty memory
        self._(L.fnxrt_read(self.r, h, entry, n, d))
        assert d[p * n] == 0xdeadbeef, 'writes past the end'
        v = [from_words(d, p, i * p) for i in range(n)]
        return v if self.info[h]['type'] == MEMORY else v[0]

    def deposit(self, items):
        """[(name, entry, [values])], in order"""
        d = (Dep * max(len(items), 1))()
        alive = []
        for x, (name, entry, values) in zip(d, items):
            h = self.h[STATE, name]
            p = words(self.info[h]['w'])
            b = (u32 * (p * len(values) + 1))()
            for i, v in enumerate(values):
                b[p * i:p * i + p] = to_words(v, p)
            alive.append(b)
            x.h, x.entry, x.n, x.val = h, entry, len(values), C.cast(b, U32P)
        self._(L.fnxrt_deposit(self.r, d, len(items)))

    def image(self, name, values):
        h = self.h[STATE, name]
        p = words(self.info[h]['w'])
        self._(L.fnxrt_image(self.r, h, len(values), to_words(sum(v << 32 * p * i for i, v in enumerate(values)), p * len(values))))

    def set_input(self, name, v):
        h = self.h[INPUT, name]
        self._(L.fnxrt_set_input(self.r, h, to_words(v, words(self.info[h]['w']))))

    def run(self, n, mask=0, bench=None):
        """(code, done, stopped, word)"""
        e = Outcome()
        r = L.fnxrt_run(self.r, n, mask, C.byref(bench) if bench else None, C.byref(e))
        return r, e.done, e.stopped, e.word

    def snapshot(self):
        f = C.c_void_p()
        self._(L.fnxrt_snapshot(self.r, C.byref(f)))
        return f

    def restore(self, f): self._(L.fnxrt_restore(self.r, f))
    def save(self, f, file): self._(L.fnxrt_snap_save(self.r, f, file.encode()))

    def snap_from(self, file):
        f = C.c_void_p()
        self._(L.fnxrt_snap_read(self.r, file.encode(), C.byref(f)))
        return f
