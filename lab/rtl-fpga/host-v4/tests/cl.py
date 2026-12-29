"""Test 3: the sequences of `runs.py` on the whole CL in Verilator (`machines/cl.cpp`), reached only through the ports of the shell by the code
that runs on the real machine. 1-3 FPGAs, others that the program does not use, slots without the exchange in front, a quick host and a slow
one, runs that go wrong in the middle, loads that go wrong, a host program that dies and another one that takes its place.

Usage: python3 cl.py [--sequences 200] [--first 0] [--steps 10] [--processes 4] [--one]     (--one: it stops at the first difference)"""
import argparse
import collections
import concurrent.futures
import ctypes as C
import functools
import glob
import multiprocessing
import os
import random
import re
import sys
import tempfile
import time
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import chip  # noqa: E402
import circuit  # noqa: E402
import runs  # noqa: E402
from chip import L, Port, lib, u32, u64  # noqa: E402

NOW = os.path.join(chip.programs.BUILD, f'cl-{os.getpid()}-')
# the bridge of the CL counts on DT = 2
CONFS = [dict(NX=2, NY=2, L=4, DP=2, DT=2), dict(NX=2, NY=3, L=7, DP=3, CN=2, DT=2, XF=256)]      # the queue of XSENDs has 512 places or 256
SMALL = dict(NX=2, NY=1, L=3, DP=2, DT=2)
STUCK, WRITE_ERROR, READ_ERROR, COMMAND, CL_ERROR, DEAD, REFUSED, BELL = range(1, 9)
TROUBLES = {STUCK: (lib.ETIMEOUT, 'nothing moves'), WRITE_ERROR: (lib.EMACHINE, 'of the exchange'), READ_ERROR: (lib.EMACHINE, 'of the exchange'),
            COMMAND: (lib.EMACHINE, 'a command while it was running'), CL_ERROR: (lib.EMACHINE, 'errors 0x1 of the CL'),
            DEAD: (lib.EMACHINE, 'does not answer'), REFUSED: (lib.EBACKEND, 'cannot be'),
            BELL: (lib.EMACHINE, 'a bell that cannot be')}
ERR = 2048
UNKNOWN = (1 << 64) - 1                                             # FNX_REREADS_UNKNOWN
OFTEN = []                                                          # --often: this action, three times in ten
ONLY = []                                                           # --trouble: only this one


class Config(C.Structure):
    _fields_ = [('fpgas', C.c_int), ('machine_fpgas', C.c_int), ('a', C.c_int), ('dirs', C.c_char_p * 3)]


@functools.lru_cache(None)
def library(sizes):
    so = C.CDLL(circuit.library(dict(sizes)))
    V, I = C.c_void_p, C.c_int
    for name, returns, takes in (('bench_new', V, [I, I, I, I, I, u64, V, I]), ('bench_free', None, [V]), ('bench_wrong', C.c_char_p, [V]), ('bench_config', None, [V, V]),
                                 ('bench_pace', None, [V, I]), ('bench_pass', None, [V, I]), ('bench_stagger', None, [V, I]), ('bench_load_afi', None, [V]), ('bench_count', u64, [V, I]),
                                 ('bench_lengths', C.c_long, [V, V, C.c_long]), ('bench_trouble', None, [V, I, I, I]), ('bench_happened', I, [V]), ('bench_relax', None, [V]),
                                 ('bench_lose_clock', I, [V, I, C.c_int64]), ('bench_clock_says', None, [V, I, u32, I]), ('bench_drop', None, [V, I]), ('bench_half', None, [V, I]), ('bench_refuse', None, [V, I]), ('bench_fail', None, [V, I]), ('bench_error', None, [V, I]), ('bench_identity', None, [V, I, u32, u32]), ('bench_lose', None, [V, I, C.c_int64, u64]), ('bench_how_lost', u64, [V, V]), ('bench_late', None, [V, I]), ('bench_scatter', None, [V, u32]), ('bench_pattern', None, [V, u64, u32]), ('bench_lost', None, [V, I]), ('bench_register', u32, [V, I, u32]), ('bench_poke', None, [V, I, u32, u32]),
                                 ('bench_fill', I, [V, C.c_int64]), ('bench_fill_at_start', None, [V, C.c_int64]), ('bench_filled', I, [V]), ('bench_die', None, [V, V]),
                                 ('fnx_cl_open', I, [V, V, C.c_char_p]), ('fnx_cl_port', None, [V, V]), ('fnx_cl_close', I, [V, V, C.c_char_p])):
        f = getattr(so, name)
        f.restype, f.argtypes = returns, takes
    return so


def sizes_of(car):
    """as the parameters of the circuit; a program does not say how deep the registers of the pipeline are"""
    d, m = car.p.doc, car.lim
    return dict({k: d[k] for k in ('NX', 'NY', 'L', 'W')}, DP=car.p.doc.get('DP', 2), **{k: m[k] for k in circuit.SIZES if k in m}, SENZA_MEM=m['SENZA_MEM'],
                **({'LANE': 1} if m.get('LF') else {}))


def random_times(r):
    """how the memory of the host answers: as scambio-pcim/bench/real_cores.py"""
    lr0 = r.choice([5, 50, 200])
    return (lr0, lr0 + r.choice([0, 100, 600]), r.choice([0, 100, 1500]), int(r.random() < .5), int(r.random() < .3), r.choice([8, 8, 4, 2]), int(r.random() < .2))


class Lengths:
    def __init__(self, m):
        self.m = m

    def __iter__(self):
        b = (u32 * 1000)()
        return iter(b[:self.m.cl.bench_lengths(self.m.b, b, 1000)])

    def clear(self):
        list(self)


class Machine:
    """the machine room: a host with its FPGAs, and the library on it. As `runs.Machine`, for `chip.Scenario`"""
    so = runs.SO                                                    # the reference is the C++ model

    def __init__(self, r, used, sizes, a=None, wait_ns=20000000, all_=None, lead=None, times=None):
        self.r, self.used = r, used
        self.cl = library(tuple(sorted(sizes.items())))
        self.all = r.randint(used, 3) if all_ is None else all_
        self.lead = r.choice([0, 0, 1, 2]) if lead is None else lead
        self.a = r.choice([9, 9, 10, 11]) if a is None else a
        self.wait_ns = wait_ns
        self.b = self.cl.bench_new(self.lead, r.random() < .5, self.all, used, self.a, r.getrandbits(60), (C.c_double * 7)(*(times or random_times(r))), 1)
        self.lengths = Lengths(self)
        self.rereads = 0
        self.may_be_unknown = False                                 # how many were read again: a card has not answered
        self.new_pace()
        self.open()

    def open(self):
        c, err = Config(), C.create_string_buffer(ERR)
        self.h, self.v = C.c_void_p(), C.c_void_p()
        self.cl.bench_config(self.b, C.byref(c))
        for f, says, text in self.other_clocks():
            self.cl.bench_clock_says(self.b, f, says, 0)
            e = self.cl.fnx_cl_open(C.byref(self.h), C.byref(c), err)
            assert e and text in err.value.decode() and not self.h, f'opening with the clock of FPGA {f} at {says:#x}: {e} {err.value.decode()}'
            assert not self.cl.bench_count(self.b, 3), 'files of the DMA or BAR0 left open'
        self.cl.bench_clock_says(self.b, 0, 0, 0)
        if self.r.random() < .3:                                    # the AFI of another program
            self.cl.bench_identity(self.b, self.r.randrange(self.all), *self.r.choice([(0x464E5832, 0), (0, 2)]))
            e = self.cl.fnx_cl_open(C.byref(self.h), C.byref(c), err)
            assert e == lib.EBACKEND and b'it is not the CL of this program' in err.value and not self.h, f'opening on another CL: {e} {err.value.decode()}'
            assert not self.cl.bench_count(self.b, 3), 'files of the DMA or BAR0 left open'
            self.cl.bench_identity(self.b, 0, 0, 0)
            if self.r.random() < .5:                                # an access that the CL does not answer in time, while it is opened
                self.lose(self.r.choice([1, 2, 3]), self.r.choice([0, 0, 4000000]), self.r.randrange(250 * self.all))
                e = self.cl.fnx_cl_open(C.byref(self.h), C.byref(c), err)
                n, _what = self.found()
                assert n or not e, f'opening: {e} {err.value.decode()} {self.wrong()}'
                if not e:                                           # it does not matter: all that comes after must be right
                    return self.opened()
                assert not self.wrong(), self.wrong()
        e = self.cl.fnx_cl_open(C.byref(self.h), C.byref(c), err)
        assert e == 0, f'opening: {e} {err.value.decode()} {self.wrong()}'
        self.opened()

    def two_clocks(self):
        return bool(self.cl.bench_lose_clock(self.b, -1, 0))

    def other_clocks(self):
        """now and then, (FPGA, what its register of the clock says, the text of the error)"""
        if self.two_clocks() and self.r.random() < .15:
            yield self.r.randrange(self.all), 2000 << 16, 'is not there: load its AFI again'
            yield self.r.randrange(self.all), 2000 << 16 | 2, 'has been lost: load its AFI again'
            if self.all > 1:
                yield self.r.randrange(self.all), 2250 << 16 | 1, 'they are not the same AFI'

    def opened(self):
        port = Port()
        self.cl.fnx_cl_port(self.h, C.byref(port))
        assert all(self.cl.bench_register(self.b, f, 0x20c) & 1 for f in range(self.used)), 'opened, and an exchange is off'
        assert port.fpgas == self.used
        self.port = port
        assert L.fnx_v4_open(C.byref(self.v), C.byref(port), C.byref(chip.Options(self.wait_ns, self.r.choice([1000, 20000, 200000])))) == 0
        self.backend = lib.Backend()
        L.fnx_v4_backend(self.v, C.byref(self.backend))

    def lose(self, kind, ns, after):
        self.cl.bench_lose(self.b, kind, after, ns)

    def found(self):
        """(how many accesses have been lost, the first one); from now on none"""
        at = u32()
        n = self.cl.bench_how_lost(self.b, C.byref(at))
        self.cl.bench_lose(self.b, 0, 0, 0)
        where = 'the DMA' if at.value >> 30 & 1 else f'{at.value & 0xffff:#x}'
        return n, f'{"write" if at.value >> 31 else "read"} of {where}'

    def new_pace(self):
        """a host that is always there, or one that does something else in between, also between the start of an FPGA and that of the next"""
        self.cl.bench_stagger(self.b, self.r.choice([0, 0, 0, 300, 3000]))
        self.cl.bench_pace(self.b, self.r.choice([4, 40, 40, 800, 5000]))

    def program(self, p):
        self.p = p

    def wrong(self):
        return self.cl.bench_wrong(self.b).decode()

    def check(self):
        assert not self.wrong(), 'the bench: ' + self.wrong()

    @property
    def calls(self):
        return self.cl.bench_count(self.b, 0)

    def read(self, f, a, n):
        x, err = (u64 * n)(), C.create_string_buffer(ERR)
        read = C.CFUNCTYPE(C.c_int, C.c_void_p, u32, u32, C.c_void_p, u32, C.c_char_p)(self.port.f[1])
        assert read(self.port.x, f, a, x, n, err) == 0, err.value.decode()
        return x

    def write(self, f, a, words):
        """(code, text)"""
        err = C.create_string_buffer(ERR)
        write = C.CFUNCTYPE(C.c_int, C.c_void_p, u32, u32, C.c_void_p, u32, C.c_char_p)(self.port.f[0])
        return write(self.port.x, f, a, (u64 * len(words))(*words), len(words), err), err.value.decode()

    def same(self, ref, always=False):
        """everything that a core holds, read through the port. Not each time: it takes long"""
        if not always and self.r.random() < .7:
            return ''
        p, t = self.p.p, C.create_string_buffer(300)
        for f in range(p.F):
            j = self.read(f, 0x80000006, 1)[0]
            if j != ref.j & 0xffffffff:
                return f'FPGA {f} is at cycle {j}, not {ref.j}'
            for c in range(p.NX * p.NY):
                x = [*self.read(f, c << 20, 2048), *self.read(f, c << 20 | 1 << 18, p.W), *self.read(f, c << 20 | 3 << 18 | 8192, 2 * self.p.car.lim['CP'])]
                if not runs.SO.model_core(ref.m.m, f, c, (u64 * len(x))(*x), t, 300):
                    return t.value.decode()
            if self.p.car.lim.get('LF'):                            # the lane, also when the program has none
                x = self.read(f, p.NX * p.NY << 20, 4096)
                if not runs.SO.model_core(ref.m.m, f, p.NX * p.NY, x, t, 300):
                    return t.value.decode()
        return ''

    def trouble(self, kind, countdown):
        self.cl.bench_trouble(self.b, kind, countdown, self.r.randrange(self.p.p.F if kind == BELL else self.used) if kind else 0)      # nobody looks at the bell of an FPGA not used

    def fired(self):
        return (False, True, 'perhaps')[self.cl.bench_happened(self.b)]

    @property
    def resets(self):
        return self.cl.bench_count(self.b, 2)

    def count(self):
        """the messages read again so far, as the library tells them"""
        n, err = u64(), C.create_string_buffer(ERR)
        f = C.CFUNCTYPE(C.c_int, C.c_void_p, C.c_void_p, C.c_char_p)(self.port.f[11])
        assert f(self.port.x, C.byref(n), err) == 0, err.value
        self.again(n.value)
        return n.value

    def again(self, n):
        assert n < 1 << 31 or n == UNKNOWN and self.may_be_unknown, f'{n} messages read again'

    def shut(self):
        n, err = u64(), C.create_string_buffer(ERR)
        L.fnx_v4_close(self.v)
        e = self.cl.fnx_cl_close(self.h, C.byref(n), err)
        assert e == 0, f'closing: {e} {err.value.decode()} {self.wrong()}'
        self.rereads += n.value if n.value != UNKNOWN else 0
        self.again(n.value)
        assert not self.cl.bench_count(self.b, 3), 'files of the DMA or BAR0 left open'
        self.check()

    def close(self):
        self.check()
        self.shut()
        self.cl.bench_free(self.b)


class Scenario(chip.Scenario):
    def reopen(self, how):
        """the program ends well or badly in the middle of its work, and another one takes its place with the same chip"""
        r, m = self.r, self.f
        if self.broken:
            self.load()
        if how == 'dies' and r.random() < .7:                       # in the middle of a run: the bench stops it, and nothing else is done
            s = self.b.structure(r.choice([chip.sequences.STREAMING, chip.sequences.REACTIVE]))
            self.rt.drop()
            self.b.next_cycle = self.ref.j
            self.b.err_out.add(self.ref.j + r.randint(0, 9))
            self.rt.run(20, 0, s)
        if how == 'loses its clock':
            self.lose_clock()
        L.fnxrt_close(self.rt.r)
        self.rt.r = None
        if how == 'dies':
            L.fnx_v4_close(m.v)
            m.cl.bench_die(m.b, m.h)
        elif how == 'falls off':                                    # a card: the way out is the one that the library says
            dead, err = r.randrange(m.used), C.create_string_buffer(ERR)
            m.cl.bench_trouble(m.b, DEAD, 0, dead)
            m.cl.bench_relax(m.b)
            L.fnx_v4_close(m.v)
            e = m.cl.fnx_cl_close(m.h, None, err)
            assert e == lib.EMACHINE and not m.cl.bench_count(m.b, 3), f'closing with a dead card: {e} {err.value.decode()}'
            m.trouble(0, 0)
            m.cl.bench_load_afi(m.b)
        else:
            m.shut()                                                # without the clock of the cores too: the exchange has another one
            if how == 'loses its clock' and r.random() < .3:
                c, err = Config(), C.create_string_buffer(ERR)
                m.cl.bench_config(m.b, C.byref(c))
                e = m.cl.fnx_cl_open(C.byref(m.h), C.byref(c), err)
                assert e == lib.EMACHINE and 'has been lost: load its AFI again' in err.value.decode(), f'opening without the clock: {e} {err.value.decode()}'
            if how in ('loads the AFI', 'loses its clock'):
                m.cl.bench_load_afi(m.b)
        m.new_pace()
        m.open()
        m.check()
        self.tally['another program: the one before ' + how] += 1

    def lose_clock(self):
        """an FPGA loses the clock of its cores, sooner or later, whatever the library is doing: until then all is right, then an error that says so"""
        r, m, S = self.r, self.f, chip.sequences
        self.rt.drop()
        for x in (self.b.failed, self.b.err_in, self.b.err_out, self.b.too_wide):
            x.clear()
        self.b.next_cycle = self.ref.j
        m.cl.bench_lose_clock(m.b, r.randrange(m.used), r.randrange(r.choice([1, 3000, 100000])))
        for _ in range(1000):
            what = r.choice(['deposit', 'read', 'snapshot', 'run', 'run', 'held inputs', 'load'])
            try:
                if what == 'read':
                    S.Scenario.check_same(self)
                elif what in ('run', 'held inputs'):
                    self.run(r.randint(1, 20), S.HELD if what != 'run' else r.choice([S.STREAMING, S.REACTIVE]))
                else:
                    getattr(self, what)()
            except (AssertionError, KeyError, lib.LibError) as e:
                why = L.fnxrt_error(self.rt.r).decode()
                assert 'the clock of its cores has been lost: load its AFI again' in why, f'{what} without the clock of the cores: {type(e).__name__} {e} | {why}'
                self.tally[f'the clock of the cores lost, {what}'] += 1
                return
        raise AssertionError('the clock of the cores has gone away, and nobody has seen it')


def life(seed, r, conf):                                            # `host-lane/cl_lane.py` has another one
    if conf is SMALL:
        name, doc, istr, _lim, cir = chip.life(seed, r, kinds=('small',))
        return name, dict(doc, W=max(doc['W'], 64)), istr, chip.programs.prove4.limiti(conf), cir
    return chip.life(seed, r, (conf,), ('circuit', 'ahead', 'dense', 'dense', 'silent', 'mute'))


def program(seed, r, conf):
    return with_sizes(chip.Program(*life(seed, r, conf)), conf)


def with_sizes(p, conf):
    return p, dict(sizes_of(p.car), DP=conf['DP'])


def dead_load(s):
    """a load on a card that has fallen off: it cannot even be stopped, and the text says which one it is"""
    m, dead = s.f, s.r.randrange(s.f.used)
    if s.broken:
        s.load()
    m.cl.bench_trouble(m.b, DEAD, 0, dead)
    m.cl.bench_relax(m.b)
    m.may_be_unknown = True
    code, why = L.fnxrt_load(s.rt.r), L.fnxrt_error(s.rt.r).decode()
    assert code == lib.EMACHINE and f'load the AFI again: slot {m.lead + dead}' in why, f'a load on a dead card: {code} {why}'
    m.trouble(0, 0)
    s.tally['loads on a dead card'] += 1
    s.load()
    s.check_same()


def dead_state(s):
    """a card that falls off with the engine stopped: whoever reads the state has the right value or an error, never one made of ones"""
    m, r, c, one = s.f, s.r, s.c, s.r.random() < .6                 # one: a DMA that goes wrong once, on a card that is well
    if s.broken:
        s.load()
    fails = one and r.random() < .3
    if fails:
        m.cl.bench_fail(m.b, 1)
    elif one:                                                       # some of its words come back as all ones
        m.lose(2, 0, r.randrange(4))
    else:
        d = m.p.doc                                                 # one that has something to read
        holds = {x['padrone'][0][0] for x in d['registri'].values()} | {y['fpga'] for x in d['memorie'].values() for y in x.get('pezzi', [x])} | {w[0] for x in d['uscite'].values() for w in x['parole'] if s.ref.j}
        m.cl.bench_trouble(m.b, DEAD, 0, r.choice(sorted(holds)))
        m.cl.bench_relax(m.b)
    names = [(lib.STATE, n, 1, lambda n=n: s.ref.register(n)) for n in c.registers]
    names += [(lib.STATE, n, x['profondita'], lambda n=n: s.ref.it.M[s.ref.id_mem[n]]) for n, x in c.memories.items()]
    names += [(lib.OUTPUT, n, 1, lambda n=n: s.ref.outputs[n]) for n in c.outputs if s.ref.j]
    names.append(('snapshot', '', 0, None))
    r.shuffle(names)
    if fails and r.random() < .7:                                   # it can also stop half way, where there is more than one word
        names.sort(key=lambda x: -x[2])
    for scope, n, entries, want in names:                           # until the first error: after it the library wants a load
        try:
            if want is None:
                L.fnxrt_snap_free(s.rt.snapshot())
                assert one, 'a snapshot of a dead card'
                continue
            v = s.rt.read(scope, n, 0, entries)
            assert v == want(), f'{n} read from a dead card: {v}, it should have been {want()}'
        except lib.LibError as e:
            assert e.code in (lib.EMACHINE, lib.EBACKEND) and re.search('does not answer|the DMA', e.text), e
            break
    m.trouble(0, 0)
    m.cl.bench_fail(m.b, 0)
    m.found()
    s.tally[('a read gone wrong once: ' if one else 'a dead card does not give ') + {lib.STATE: 'a register or a memory', lib.OUTPUT: 'an output'}.get(scope, scope)] += 1
    s.load()
    s.check_same()


def lost_access(s, r):
    """one access to a card is not answered in time, or all those of 4 ms, or now and then one from there on, whatever the library is doing: an error, or everything is right"""
    m, S = s.f, chip.sequences
    if s.broken:
        s.load()
    s.rt.drop()
    for x in (s.b.failed, s.b.err_in, s.b.err_out, s.b.too_wide):
        x.clear()
    s.b.next_cycle = s.ref.j
    what, among = r.choice([('deposit', 8), ('read', 25), ('snapshot', 10), ('restore', 40), ('load', 60), ('load', 1500), ('held inputs', 60), ('run', 60), ('run', 15), ('count', 3)])
    if what == 'restore':
        s.snapshot()
        s.run(2, S.STREAMING)
    if what == 'load' and r.random() < .5:                          # one with a reset
        m.cl.bench_error(m.b, r.randrange(m.used))
    before = m.count()
    assert before != UNKNOWN or m.may_be_unknown
    m.may_be_unknown = True
    ns, odds = r.choice([(0, 0), (0, 0), (0, 0), (4000000, 0), (0, 2), (0, 20)])
    m.lose(r.choice([1, 1, 2, 3]), ns, r.randrange(among))
    m.cl.bench_scatter(m.b, odds)
    error = ''
    try:
        if what == 'read':
            S.Scenario.check_same(s)
        elif what == 'count':
            now = m.count()
            assert now == UNKNOWN or now >= before, f'{now} messages read again, there were {before}'
            assert now == UNKNOWN or not ns or not m.cl.bench_how_lost(m.b, C.byref(u32())), f'{now} messages read again, and a card has not answered'
        elif what in ('run', 'held inputs'):
            s.run(r.randint(1, 5), S.HELD if what != 'run' else r.choice([S.STREAMING, S.REACTIVE]))
        else:
            getattr(s, what)()
    except (AssertionError, KeyError, lib.LibError) as e:           # the scenario knows only the errors of the bench: is it one of the machine?
        error = L.fnxrt_error(s.rt.r).decode()
        try:
            assert isinstance(e, lib.LibError) or L.fnxrt_error(s.rt.r)
            L.fnxrt_snap_free(s.rt.snapshot())
            failed = isinstance(e, lib.LibError) and e.code in (lib.EMACHINE, lib.EBACKEND, lib.ETIMEOUT)
        except lib.LibError as x:
            failed = x.code in (lib.ESTATE, lib.EMACHINE, lib.EBACKEND)
        if not failed:
            n, where = m.found()
            raise AssertionError(f'{what}, {n} accesses lost, the first is the {where}: {type(e).__name__} {e}') from e
    n, where = m.found()
    m.check()
    assert n or not error, f'{what}: an error, and no access has been lost: {error}'
    s.tally[f'accesses lost, {what}: ' + ('none' if not n else 'an error' if error else 'all is right')] += 1
    if error:
        s.load()
    try:
        s.check_same()
        if x := m.same(s.ref, always=True):
            raise AssertionError(x)
        s.run(3, S.STREAMING, 0)
        s.check_same()
        now = m.count()
        assert now == UNKNOWN or now >= before, f'{now} messages read again, there were {before}'        # once unknown, always unknown
    except (AssertionError, KeyError, lib.LibError) as e:
        raise AssertionError(f'after {what} ({error or "no error"}), {n} accesses lost, the first is the {where}: {type(e).__name__} {e}') from e


def late_words(s, r):
    """the driver comes back before the words have arrived, and then the host is still for longer than the longest wait: not an error"""
    if s.broken:
        s.load()
    s.f.cl.bench_late(s.f.b, r.randint(1, 3))
    s.deposit()
    s.f.cl.bench_late(s.f.b, 0)
    s.tally['words that arrive late'] += 1
    s.check_same()


def not_written(s, n):
    """a register of the exchange that cannot be written while it is turned on, in n loads in a row: at a reset, so there must be one"""
    before = s.f.count()
    s.f.cl.bench_error(s.f.b, 0)
    s.f.cl.bench_refuse(s.f.b, n)
    code, why = L.fnxrt_load(s.rt.r), L.fnxrt_error(s.rt.r).decode()
    assert before == UNKNOWN or before <= s.f.count() < before + 60, f'{s.f.count()} messages read again after {n} resets gone wrong, and no run: there were {before}'
    assert code == (0 if n < 3 else lib.EBACKEND), f'{n} loads with a register not written: {code} {why}'
    assert n < 3 or 'cannot be reached' in why, why


def bad_loads(s, r):
    """loads that go wrong once, twice, three times in a row"""
    m, n, how = s.f, r.randint(1, 3), r.choice(['a lost block', 'an error of the CL', 'a register not written'])
    if s.broken:
        s.load()
    # a lost block spoils a whole attempt; an error of the CL is seen at the end of one, with all the ones before it
    if how == 'a register not written':
        not_written(s, n)
    elif how == 'a lost block':
        m.cl.bench_drop(m.b, n)
        code = L.fnxrt_load(s.rt.r)
        why = L.fnxrt_error(s.rt.r).decode()
        assert code == (0 if n < 3 else lib.EMACHINE), f'{n} loads with a lost block: {code} {why}'
        assert n < 3 or 'have arrived' in why, why
    else:
        m.cl.bench_half(m.b, 100000 if n == 3 else 1)
        code = L.fnxrt_load(s.rt.r)
        why = L.fnxrt_error(s.rt.r).decode()
        m.cl.bench_half(m.b, 0)
        assert code == (0 if n < 3 else lib.EMACHINE), f'{n} loads with an error of the CL: {code} {why}'
        assert n < 3 or 'errors 0x1 of the CL (0x1 before the last reset)' in why, why
    s.tally[f'loads gone wrong, {how}: {n}'] += 1
    s.load()
    s.check_same()


def road(which, lost=None):
    """(reads, writes) that it takes to open the machine and a program, to load it and to run it a little. `lost`: (kind, point), see `opening`"""
    """the machine is opened, then a program, it is loaded and it runs, with one access that is lost, or all those of 4 ms from it on: at every point
    of that road, one after the other. An error that says who does not answer, or everything is right; never an exchange turned on with an
    address that is not its own: the bench looks at them all"""
    r, tally = random.Random(f'road {which}'), collections.Counter()
    p, sizes = program(which, random.Random(which), CONFS[0])
    m, error = Machine(r, p.p.F, sizes, all_=p.p.F, lead=0, times=(5, 5, 0, 1, 0, 8, 0)), C.create_string_buffer(ERR)
    with tempfile.TemporaryDirectory(prefix='host-v4-') as folder:
        try:
            m.may_be_unknown = True
            m.shut()
            for f in range(p.p.F):                                  # or the registers would have what they need from before
                for x in (*range(5, 10), *(32 + 8 * i + k for i in range(9) for k in range(7))):
                    m.cl.bench_poke(m.b, f, 0x200 + 4 * x, r.getrandbits(32))
            config = Config()
            m.cl.bench_config(m.b, C.byref(config))
            before = [m.cl.bench_count(m.b, i) for i in (4, 5)]
            if lost:
                m.lose(lost[0], 4000000 if lost[0] == 3 else 0, lost[1])
            code, why = m.cl.fnx_cl_open(C.byref(m.h), C.byref(config), error), ''
            if code:
                n, why = m.found()[0], error.value.decode()
                assert n, f'nothing lost: {code} {why}'
                assert m.cl.fnx_cl_open(C.byref(m.h), C.byref(config), error) == 0, error.value.decode()
            m.opened()
            s, ran = None, False
            try:
                s = Scenario(which, r, p, m, folder)
                ran = True
                s.run(5, chip.sequences.STREAMING, 0)
            except (AssertionError, KeyError, lib.LibError) as e:
                why = L.fnxrt_error(s.rt.r).decode() if ran else str(e)
                if not ran:                                         # nobody has kept it: it is the program that cannot be opened
                    assert isinstance(e, lib.LibError) and e.code != lib.EUNSUITABLE, f'{type(e).__name__} {e}'
                    assert m.found()[0], f'nothing lost, and {why}'
                    s = Scenario(which, r, p, m, folder)            # the card answers again
                else:
                    assert why, f'{type(e).__name__} {e}'
                    assert m.found()[0], f'nothing lost, and {why}'
                    s.load()
            n, where = m.found() if not why else (1, '')
            if not lost:
                return [int(m.cl.bench_count(m.b, i) - x) for i, x in zip((4, 5), before)]
            assert n, f'nothing is lost at point {lost[1]}: the road is shorter'
            tally['a loss while opening, loading and running: ' + ('an error' if why else 'all is right')] += 1
            for _ in range(2):
                s.check_same()
                if x := m.same(s.ref, always=True):
                    raise AssertionError(x)
                s.run(5, chip.sequences.STREAMING, 0)
            s.check_same()
            s.close()
            m.close()
        except BaseException as e:
            raise AssertionError(f'opening {which}, {lost}: {type(e).__name__} {e} | {m.wrong()}') from e
    return tally


ROADS = {}                                                          # program with 1, 2, 3 FPGAs: the first of its kind


def every_point(fpgas=None, kind=None):
    """every point of the road, with a write lost, with a read lost and with all lost for 4 ms, for a program on 1, on 2 and on 3 FPGAs"""
    for i in range(20):
        ROADS.setdefault(program(i, random.Random(i), CONFS[0])[0].p.F, i)
    jobs = []
    for F, i in sorted(ROADS.items()):
        if fpgas and F != fpgas:
            continue
        reads, writes = road(i)
        print(f'program {i}, {F} FPGAs: {reads} reads and {writes} writes from the opening to the end of the first run', flush=True)
        jobs += [(i, (1, n)) for n in range(writes)] + [(i, (2, n)) for n in range(reads)] + [(i, (3, n)) for n in range(reads + writes)]
    return [x for x in jobs if not kind or x[1][0] == kind]


def opening(i, lost):
    return road(i, lost)


def goes_wrong(s, r, load=True):
    kind = ONLY[0] if ONLY else r.choice([k for k in TROUBLES if k != STUCK or s.c.doc['lotti']])
    s.trouble(kind, r.randint(1, 12) if kind in (WRITE_ERROR, READ_ERROR) else r.randint(1, 1500) if kind == STUCK else r.randint(1, 8),
              {TROUBLES[kind][0]}, TROUBLES[kind][1], load=load)


def sequence(seed, steps, program=program, confs=(*CONFS, *CONFS, SMALL), most_programs=2, before_steps=None):
    r, tally, machine, before = random.Random(f'cl {seed}'), collections.Counter(), None, lib.live.value
    title, i, t0 = '', None, time.time()
    conf = confs[seed % len(confs)]
    with tempfile.TemporaryDirectory(prefix='host-v4-') as folder:
        try:
            how_many = r.randint(1, most_programs)
            chosen = [program(seed * 10 + n, r, conf) for n in range(how_many)]
            most = max(p.p.F for p, _ in chosen)
            W = max(s['W'] for _, s in chosen)
            for n, (p, sizes) in enumerate(chosen):
                title = p.title
                if sizes['W'] != W:                                 # the machine is one: its memory is that of the program that wants more
                    p = type(p)(p.title, dict(p.doc, W=W), p.instructions, p.car.lim, p.circuit)
                    sizes['W'] = W
                if machine is None:
                    machine = Machine(r, r.randint(most, 3) if r.random() < .3 else most, sizes)
                i = 'opening'
                resets = machine.resets
                s = Scenario(seed * 10 + n, r, p, machine, folder)
                try:
                    assert machine.resets == resets + 1, f'{machine.resets - resets} resets to open a program and load it: one is enough, and there must be one'
                    s.check_same()
                    tally['programs'] += 1
                    tally[f'programs with {p.p.F} FPGAs'] += 1
                    tally['programs ' + title.split(':' if ':' in title else None)[0]] += 1
                    if before_steps:
                        before_steps(s)
                    if r.random() < .15:
                        s.run()
                        if not s.broken:
                            s.far(r.choice([1 << 32, 1 << 16]) - r.randint(1, 12))
                    for i in range(steps):
                        machine.new_pace()
                        x = r.random()
                        if OFTEN and OFTEN != ['lost_clock'] and x < .3:
                            globals()[OFTEN[0]](*(s, r)[:1 + (OFTEN[0] in ('bad_loads', 'lost_access', 'late_words'))])
                        elif x < .12:
                            goes_wrong(s, r)
                        elif x < .17:
                            bad_loads(s, r)
                        elif x < .18:
                            dead_load(s)
                        elif x < .22:
                            dead_state(s)
                        elif x < .29:
                            lost_access(s, r)
                        elif x < .30:
                            late_words(s, r)
                        elif x < .36:
                            s.bench_errors()
                        else:
                            s.step()
                    if n + 1 < how_many and r.random() < .6:        # the next program finds the machine as an error leaves it
                        goes_wrong(s, r, load=False)
                        s.tally['another program after an error, without a load'] += 1
                    elif OFTEN == ['lost_clock']:
                        s.reopen('loses its clock')
                    elif r.random() < .5:
                        how = r.choice(['dies', 'dies', 'closes', 'loads the AFI', 'falls off', *['loses its clock'] * 2 * machine.two_clocks()])
                        s.reopen(how)
                    tally.update(s.tally)
                finally:
                    s.close()
        except BaseException as e:
            raise AssertionError(f'sequence {seed}, {title}, step {i}: {type(e).__name__} {e} at {" < ".join(f"{os.path.basename(x.filename)}:{x.lineno}" for x in reversed(traceback.extract_tb(e.__traceback__)[-4:]))}'
                                 + (f' | {machine.wrong()}' if machine else '')) from e
        finally:
            if machine and not sys.exc_info()[0]:
                tally['with FPGAs that the program does not use'] += machine.all > machine.used
                tally['with slots without the exchange'] += machine.lead > 0
                tally['cycles'] += machine.cl.bench_count(machine.b, 1)
                machine.close()
                tally['messages read again'] += machine.rereads
                tally['sequences with messages read again'] += machine.rereads > 0
    assert lib.live.value == before, f'sequence {seed}: memory not given back'
    tally['sequences'] += 1
    tally['seconds of one CPU'] += round(time.time() - t0)
    return tally


def many(x):
    i, steps, what = x
    with open(f'{NOW}{os.getpid()}', 'w') as f:                     # if the library kills the process, this says with what
        f.write(f'sequence {i}')
    try:
        return what(i, steps), None
    except AssertionError as e:
        return collections.Counter(), str(e)


def all_of(jobs, one, a):
    """(sum of the counts, errors) of `one` on every job, in several processes"""
    tally, bad = collections.Counter(), []
    with concurrent.futures.ProcessPoolExecutor(a.processes, multiprocessing.get_context('fork'), max_tasks_per_child=None) as pool:
        waiting = [pool.submit(one, x) for x in jobs]
        try:
            for w in concurrent.futures.as_completed(waiting):
                t, b = w.result()
                tally += t
                bad += [b] if b else []
                if bad and a.one:
                    pool.shutdown(wait=True, cancel_futures=True)
                    break
        except concurrent.futures.process.BrokenProcessPool:
            bad.append('a process has died; they were at: ' + '; '.join(open(x).read() for x in glob.glob(NOW + '*')))
    for x in glob.glob(NOW + '*'):
        os.remove(x)
    return tally, bad


def tell(tally, bad, t0):
    for k in sorted(tally, key=str):
        print(f'{tally[k]:8} {k}')
    print(f'{time.time() - t0:.0f} s')
    for e in bad[:10]:
        print('DIFFERENT:', e[:900])
    print('RIGHT' if not bad else f'WRONG: {len(bad)}')
    return bool(bad)


def main(sequence=sequence):
    a = argparse.ArgumentParser()
    a.add_argument('--sequences', type=int, default=200)
    a.add_argument('--first', type=int, default=0)
    a.add_argument('--steps', type=int, default=10)
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--often', choices=['dead_state', 'bad_loads', 'dead_load', 'lost_access', 'late_words', 'lost_clock'])
    a.add_argument('--trouble', type=int, choices=list(TROUBLES))
    a.add_argument('--openings', type=int, default=0, help='1: every point of the road; n: one in n, from the point --first')
    a.add_argument('--among', type=int, nargs=2, default=(0, None), help='with --openings: only the points from one number to another')
    a.add_argument('--fpgas', type=int, choices=[1, 2, 3], help='with --openings: only the points of the program on so many FPGAs')
    a.add_argument('--kind', type=int, choices=[1, 2, 3], help='with --openings: only a write lost (1), a read lost (2), all lost for 4 ms (3)')
    a.add_argument('--one', action='store_true')
    a = a.parse_args()
    OFTEN[:] = [a.often] if a.often else []
    ONLY[:] = [a.trouble] if a.trouble else []
    t0 = time.time()
    chip.motore4.libreria()                                         # built once, before the processes
    jobs = [(i, lost, opening) for i, lost in every_point(a.fpgas, a.kind)[a.among[0]:a.among[1]][a.first::a.openings]] if a.openings else [(i, a.steps, sequence) for i in range(a.first, a.first + a.sequences)]
    assert jobs, 'nothing to try'
    return tell(*all_of(jobs, many, a), t0)


if __name__ == '__main__':
    sys.exit(main())
