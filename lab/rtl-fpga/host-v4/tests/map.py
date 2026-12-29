"""Test 6: every number of include/fnx_v4_map.h tried on the circuit in Verilator, by the library that uses it. First the library as it is,
in groups of checks; then, with --change, the numbers one at a time: each is changed in a copy of our sources, the library is built again,
and the group of that number must see it.

Usage: python3 map.py [--groups G…]                          the numbers as they are
       python3 map.py --change [--only NAME…] [--processes 4]"""
import argparse
import collections
import concurrent.futures
import copy
import ctypes as C
import os
import random
import re
import shutil
import signal
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
HOST = os.path.dirname(HERE)
OURS = os.environ.get('HOST_V4_SOURCES', HOST)
WORK = os.path.join(os.environ.get('HOST_V4_BUILD', '/tmp/host-v4'), 'map')
HEADER = os.path.join('include', 'fnx_v4_map.h')
sys.path.insert(0, HERE)


def numbers(folder):
    """{name: value} of the header, as the compiler sees it: every name that it defines and that is a number"""
    with open(os.path.join(folder, HEADER)) as f:
        text = re.sub(r'/\*.*?\*/', '', f.read(), flags=re.S)
    names = re.findall(r'\b(V4_\w+)\s*=', text) + re.findall(r'^#define\s+(V4_\w+) ', text, re.M)
    with tempfile.TemporaryDirectory(prefix='host-v4-') as d:
        with open(os.path.join(d, 'x.c'), 'w') as f:
            f.write(f'#include "{os.path.join(folder, HEADER)}"\n#include <stdio.h>\nint main(void) {{\n'
                    + ''.join(f'  printf("{n} %lld\\n", (long long)({n}));\n' for n in names) + '  return 0;\n}\n')
        subprocess.run(['gcc', '-o', os.path.join(d, 'x'), os.path.join(d, 'x.c')], check=True)
        out = subprocess.run([os.path.join(d, 'x')], check=True, capture_output=True, text=True).stdout
    return {x.split()[0]: int(x.split()[1]) for x in out.splitlines()}


# ---------------------------------------------------------------------------------------------- tools
def tools():
    global chip, cl, circuit, lib, L, prove4, programs, carica4, u32, V, I, K
    import chip
    import circuit
    import cl
    import programs
    import prove_v4
    from chip import L, lib, u32
    from programs import carica4, prove4
    I, K = prove_v4.I, prove_v4.K
    V = numbers(OURS)
    chip.motore4.libreria()


SMALL = dict(NX=2, NY=1, L=3, DP=2, DT=2)
SPECIAL = [0, 1, 0xffffffff, 0xfffffffe, 0xbaadc1df]                # values of a register that could be taken for something else
QUICK = (5, 5, 0, 1, 0, 8, 0)                                       # times of the memory of the host: everything lands at once and in order
REFERENCE = dict(XF=512)                                            # the reference has room for everything


class Room:
    """a program loaded by the library on the whole CL"""

    def __init__(self, doc, istr, conf, ref=None, seed=1, **k):
        r, lim = random.Random(seed), prove4.limiti(conf)
        self.folder = tempfile.TemporaryDirectory(prefix='host-v4-')
        self.p = p = chip.Program('map', *(ref or (doc, istr)), dict(lim, **REFERENCE))
        if ref:                                                     # the library reads one document, the reference another that means the same
            p.write = lambda path: programs.write(path, doc, istr)
        sizes = dict(cl.sizes_of(p.car), DP=conf['DP'], W=doc['W'], XF=lim.get('XF', carica4.LIMITI['XF']))
        self.m = cl.Machine(r, p.p.F, sizes, a=9, wait_ns=3000000, all_=p.p.F, lead=0, **k)
        try:
            self.s = cl.Scenario(seed, r, p, self.m, self.folder.name)
        except BaseException:
            self.shut(False)
            raise

    def shut(self, good):
        if good:
            self.s.close()
            self.m.close()
        else:                                                       # after a difference nothing is asked to work any more
            self.m.cl.bench_free(self.m.b)
        self.folder.cleanup()

    def __enter__(self):
        return self

    def __exit__(self, kind, *_):
        self.shut(kind is None)

    def write(self, f, a, *d):
        err = C.create_string_buffer(cl.ERR)
        e = C.CFUNCTYPE(C.c_int, C.c_void_p, u32, u32, C.c_void_p, u32, C.c_char_p)(self.m.port.f[0])(self.m.port.x, f, a, (C.c_uint64 * len(d))(*d), len(d), err)
        assert e == 0, err.value.decode()

    def register(self, f, r, *d):
        """a register of the machine, read or written as the library does"""
        a = V['V4_THE_MACHINE'] | V['V4_Z_REG'] << V['V4_ZONE_SHIFT'] | r
        return self.write(f, a, *d) if d else self.m.read(f, a, 1)[0]

    def start(self, number, n=1, held=1):
        for f in range(self.p.p.F):
            for r, x in ((V['V4_R_N'], n), (V['V4_R_MASK'], 0), (V['V4_R_HELD'], held)):
                self.register(f, r, x)
        for f in range(self.p.p.F):
            self.register(f, V['V4_R_START'], number)

    def bare_run(self, n, held):
        """a run straight to the backend, with inputs at 0 if they are not held: (code, text)"""
        run = lib.Run(0, n, 0, held, 0, None, lib.F_GROUP(lambda *_: 0), lib.F_OUTPUTS(lambda *_: 0))
        done, err = u32(), C.create_string_buffer(cl.ERR)
        return self.m.backend.run(self.m.backend.x, C.byref(run), C.byref(done), err), err.value.decode()


def right(doc, istr, conf, runs=((3, 1), (4, 0), (2, 2)), pace=None, **k):
    """the library runs the program on the circuit, and everything is as in the reference"""
    with Room(doc, istr, conf, **k) as x:
        for n, mode in runs:
            if pace:
                x.m.cl.bench_pace(x.m.b, pace)
            x.s.run(n, mode if x.p.inputs else 0, 0)
            x.s.check_same()
        assert not (t := x.m.same(x.s.ref, always=True)), t


def refused(f, *a, **k):
    """the text of the library that refuses the program, or '' """
    try:
        f(*a, **k)
    except lib.LibError as e:
        if e.code == lib.EUNSUITABLE:
            return e.text
        raise AssertionError(f'{e.code} {e.text}') from e
    return ''


def limit(at, over, conf, ref, **k):
    """the program `at` the limit runs well; the one over it is refused, or it runs well too: then the library is too severe, and says so"""
    right(*at, conf, **k)
    why = refused(right, *over, conf, ref=ref, **k)
    assert why, 'one more than the limit runs well: the limit is not there'
    print('   refused, one more:', why)


# ---------------------------------------------------------------------------------------------- the groups of checks
def group_runs():
    """what is used all the time: addresses, registers, tables"""
    for i in (0, 1, 2, 3, 4, 5, 7):
        _tally, bad = cl.many((i, 10, cl.sequence))
        assert not bad, bad


def group_vcpl():
    car = programs.captured(prove4.limite_periodo)
    doc, istr = car.p.doc, car.istr
    limit((doc, istr), (dict(doc, vcpl=65536), istr), dict(prove4.CONF[0], DT=2), (doc, istr), runs=((2, 0), (1, 0)))


def full(rows, Q):
    cores = __import__('reset').cl_cores
    before, cores.LINES = cores.LINES, rows
    try:
        doc, istr = cores.full_program(cl.CONFS[0], 1, False)
    finally:
        cores.LINES = before
    return dict(doc, Q=Q), istr


def group_q():
    # a host that is slow enough to leave all the copies out at once
    rows = (100, 3, 90)
    limit(full(rows, 4), full(rows, 5), cl.CONFS[0], full(rows, 4), runs=((9, 0), (9, 1)), pace=60000)


def group_rows():
    limit(full((255,), 4), full((256,), 4), cl.CONFS[0], full((128, 128), 4), runs=((3, 0), (5, 1)))


def group_built():
    """how many batches and lanes the circuit can have: with one more it is not built"""
    p = chip.Program('map', *full((1,), 1), prove4.limiti(cl.CONFS[0]))
    sizes = dict(cl.sizes_of(p.car), DP=2)
    for name, most in (('NLOT', V['V4_MAX_BATCHES']), ('CN', V['V4_MAX_LANES'])):
        assert circuit.can_be_built(dict(sizes, **{name: most})), f'{name} = {most}: it is not built'
        assert not circuit.can_be_built(dict(sizes, **{name: most + 1})), f'{name} = {most + 1}: it is built'


def crowd(conf, n):
    """every core sends n words to the host, one after the other: the queue fills"""
    cores = range(conf['NX'] * conf['NY'])
    code = {(0, c): [(q, 'XSEND', dict(slot=2000 * c + q, a=100 + q)) for q in range(n)] for c in cores}
    batches = [dict(tipo='uscita', da=0, a='host', voci=[dict(casella=2000 * c + q, uscita=[f'o{c}', q]) for q in range(n)]) for c in cores]
    doc, istr = prove4.a_mano(conf, code, batches, vcpl=6000, uscite={f'o{c}': dict(w=16 * n, parole=[[0, c, 100 + q] for q in range(n)]) for c in cores})
    for k in doc['core']:
        k['init'] = [[100 + q, (1000 * k['core'] + 7 * q + 1) & 0xffff] for q in range(n)]
    return dict(doc, W=max(doc['W'], 1024)), istr


def group_queue():
    """the room that a queue of XSENDs needs: a program for which 8 places are just enough, and one that wants 9. The margin is the one of the
    Python loader: with one place more the first one would want 9 already"""
    conf = dict(SMALL, CN=1, XF=8)

    def program(n, others):
        code = {(0, 0): [(0, I('ADD', rd=600, a=600, b=K)), *((10 + q, I('XSEND', a=700 + q, slot=q)) for q in range(n))], (0, 1): [(10 + q, I('XSEND', a=700 + q, slot=100 + q)) for q in range(others)]}
        words = [(0, q, q) for q in range(n)] + [(1, 100 + q, q) for q in range(others)]
        return __import__('prove_v4').doc_a_mano(
            code, voli=1, Rnd=0, NX=2, NY=1, L=3, memorie={}, vcpl=80, registri=dict(q=dict(w=16, padrone=[[0, 0, 600]], copie=[])),
            uscite=dict(o=dict(w=16 * len(words), parole=[[0, c, 700 + q] for c, _s, q in words])),
            lotti=[dict(tipo='uscita', da=0, a='host', voci=[dict(casella=s, uscita=['o', i]) for i, (_c, s, _q) in enumerate(words)])],
            core_extra={(0, c): dict(init=[[700 + q, 1000 * c + q + 7] for q in range(30)]) for c in range(2)})
    def peak(doc, istr, later=0):
        carica4.MARGINE_CODA += later
        try:
            return max(carica4.Caricatore(doc, istr, dict(prove4.limiti(conf), XF=512)).picco.values())
        finally:
            carica4.MARGINE_CODA -= later
    found = {}
    for n in range(4, 30):
        for others in range(0, 12):
            p = program(n, others)
            found.setdefault((peak(*p), peak(*p, later=1)), p)
    limit(found[8, 9], found[9, 10], conf, found[9, 10], runs=((4, 0), (1, 0)))
    # the queues of the two circuits that are built: 256 places, all used also without the place of margin, and more than 256 in the one of 512
    for conf, most in (cl.CONFS[1], 256), (cl.CONFS[0], 300):
        at = max((p for p in (crowd(conf, n) for n in range(290, 420)) if peak(*p) <= most), key=lambda p: (peak(*p), peak(*p, later=-1)))
        assert (peak(*at), peak(*at, later=-1)) == (most, most), (peak(*at), peak(*at, later=-1))
        if most == 256:
            limit(at, next(p for p in (crowd(conf, n) for n in range(290, 420)) if peak(*p) == most + 1), conf, ref=at, runs=((3, 0), (1, 0)))
        else:
            right(*at, conf, runs=((3, 0), (1, 0)))


def group_ring():
    """inputs of so many rows that the ring of an FPGA holds two batches of the four that the host may send: they wait, and none is lost.
    Nobody reads the wide input but at its two ends"""
    places, conf = 32 * 250, cl.CONFS[0]
    doc, istr = full((3,), 4)
    for b in doc['lotti']:
        if b['tipo'] == 'ingresso':
            b['voci'] += [dict(ingresso=['wide', i], posti=[]) for i in range(places)]
    doc['ingressi'] = dict(doc['ingressi'], wide=dict(w=16 * places))
    right(doc, istr, conf, runs=((9, 1), (12, 1)))


def group_deliver():
    """the cycles to deliver a batch: the library says that an FPGA pauses all the time exactly when it does"""
    import prove_v4
    places = 200                                                    # of one core: a step for each, enough to hide the journey between two FPGAs
    work = 0
    for period in range(places + 2, places + 10):
        doc, istr = prove_v4.doc_a_mano(
            {(0, 0): [], (1, 0): [(0, I('ADD', rd=700, a=700, b=K)), (4, I('XSEND', a=700, slot=1))]}, voli=1, Rnd=0, NX=2, NY=1, L=3, F=2, Q=4, Cp=256, vcpl=period, memorie={},
            registri=dict(r=dict(w=16, padrone=[[1, 0, 700]], copie=[])),
            lotti=[dict(tipo='stato', da=1, a=0, scadenza=30, voci=[dict(casella=1, stato=['r', 0], posti=[[0, i] for i in range(places)])])])
        with Room(doc, istr, SMALL, times=QUICK) as x:
            says = 'pauses all the time' in L.fnxrt_warnings(x.s.rt.r).decode()
            x.start(100, 100000)
            x.m.cl.bench_pass(x.m.b, 4000)
            j0, c0 = x.register(0, V['V4_R_J']), x.m.cl.bench_count(x.m.b, 6)
            x.m.cl.bench_pass(x.m.b, 100000)
            j1, c1 = x.register(0, V['V4_R_J']), x.m.cl.bench_count(x.m.b, 6)
            real = (c1 - c0) / (j1 - j0)
            work = work or int(real)                                # with the shortest period, that has no room for it
            may = 'may pause' in L.fnxrt_warnings(x.s.rt.r).decode()
            print(f'   period {period}: a cycle takes {real:.2f}, the library says that it {"pauses all the time" if says else "may pause" if may else "never pauses"}')
            assert says == (period < work) and (says or may or real < period + .5), f'period {period}: a cycle takes {real:.2f}, the delivery {work}'


def group_states():
    """the four states, in order, and where the engine stands when it waits"""
    doc, istr = next((d, i) for n, d, i in chip.small() if n == 'counter')
    seen = []
    with Room(dict(doc, W=64), istr, SMALL) as x:
        for wait in range(200):
            x.start(200 + wait, 4)                                  # long enough for the first look to find it running
            x.m.cl.bench_pass(x.m.b, wait)
            seen.append(x.register(0, V['V4_R_STATE']))
            x.m.cl.bench_pass(x.m.b, 300)
    want = [V[n] for n in ('V4_RUNNING', 'V4_DRAINING', 'V4_STOPPED')]
    assert list(dict.fromkeys(seen)) == want and set(seen[160:]) == {V['V4_STOPPED']}, f'the states after the start: {seen}'      # the shell's times are a little random


def group_cycle():
    """the cycle of the period, on an FPGA that waits for its inputs at a known one"""
    doc, istr = next((d, i) for n, d, i in chip.small() if n == 'sum of the inputs')
    at = []
    for deadline in (1, 2):
        d = copy.deepcopy(dict(doc, W=64))
        d['lotti'][0]['scadenza'] = deadline
        with Room(d, istr, SMALL) as x:
            x.start(9, held=0)
            x.m.cl.bench_pass(x.m.b, 2000)
            at.append(x.register(0, V['V4_R_CYCLE']))
            x.m.cl.bench_pass(x.m.b, 100)
            assert x.register(0, V['V4_R_CYCLE']) == at[-1] and x.register(0, V['V4_R_J']) == 0, 'it does not wait'
    assert at[1] - at[0] == 1 and 0 <= at[0] <= 3, f'waiting for cycles 1 and 2 it stands at {at}'


ERRORS = dict(x='two messages on a link x', y='two messages on a link y', arrivi='two arrivals in a core', vuota='a core without its program',
              piena='a queue of XSENDs is full', secca='a value that was not there', arrivo='more than Q copies of a batch')


def group_errors():
    """each error of the machine, provoked as core-v4/prove4.py does: the library must say which one it is"""
    conf = dict(NX=3, NY=3, L=4, DP=2, DT=2)

    class Stop(Exception):
        pass

    class Recorder:                                                 # what that test writes on its machine, after the program
        def __init__(self, doc, istr, conf, *_a, **_k):
            self.doc, self.istr, self.writes = doc, istr, []
            self.car = carica4.Caricatore(doc, istr, prove4.limiti(conf))
            self.p, Recorder.last = self.car.p, self

        def scrivi_host(self, f, pairs):
            self.writes += [(f, a, d) for a, d in pairs]

        def errori_ammessi(self, _yes):
            pass

        def solo_rtl(self, _n):
            raise Stop

        def corsa(self, *_a):
            raise Stop
    before, prove4.macchina = prove4.macchina, Recorder
    try:
        for kind, text in ERRORS.items():
            try:
                prove4.caso_errori(1, conf, kind)
            except Stop:
                pass
            x = Recorder.last
            with Room(x.doc, x.istr, conf) as room:
                room.s.held_inputs()
                for f, a, d in x.writes:
                    room.write(f, a, d)
                many = kind == 'arrivo'                             # the inputs are sent Q cycles ahead, and that FPGA believes that Q is 1
                code, why = room.bare_run(20 if many else 2, not many)
                assert code == lib.EMACHINE and text in why, f'{kind}: {code} {why}'
                room.s.load()
                print('  ', why)
    finally:
        prove4.macchina = before


def group_cl():
    """the errors of the CL are all cleared, those that only a reset can light too; the words that a DMA has written are counted"""
    doc, istr = next((d, i) for n, d, i in chip.small() if n == 'counter')
    with Room(dict(doc, W=64), istr, SMALL) as x:
        b, m = x.m.cl, x.m.b
        b.bench_lost(m, 0)
        lit = b.bench_register(m, 0, V['V4_CL_ERRORS'])
        assert lit >> 4 & 1, f'a request lost in a reset lights nothing: {lit:#x}'
        b.bench_error(m, 0)
        assert L.fnxrt_load(x.s.rt.r) in (lib.OK, lib.EMACHINE)     # it finds them and starts again from a reset
        x.s.load()
        assert b.bench_register(m, 0, V['V4_CL_ERRORS']) == 0
        x.s.run(3, 0)
        x.s.check_same()
        # a register that is really all ones is not a card that does not answer
        x.m.write(0, 0x80000006, [0xffffffff])
        assert x.m.read(0, 0x80000006, 1)[0] == 0xffffffff
        # whatever the accesses that are lost, and wherever the count of the words is, also where it goes around: an error, or what was asked for
        r, tally = random.Random(6), collections.Counter()
        j = V['V4_CL_DIRECT'] + 4 * V['V4_R_J']
        for i in range(6000):
            n, what = r.choice([1, 1, 2, 3]), r.choice(['word', 'word', 'register', 'read', 'count'])
            words = r.choice([0, 0xffffffff, (-1 - n) & 0xffffffff, (-2 - n) & 0xffffffff, r.getrandbits(32)]) - b.bench_register(m, 0, V['V4_CL_WORDS']) & 0xffffffff
            pattern = 0 if i % 8 == 0 else r.getrandbits(24) | r.choice([0, 0, 0xff, 0x1ff, 0xffff]) if i % 2 else ((1 << r.randint(1, 8)) - 1) * (1 + (1 << r.randint(9, 20)))
            new = [r.getrandbits(16) for _ in range(n)]
            at = 1 << 18 if what in ('word', 'read') else 0x80000006
            if what == 'read' and r.random() < .5:                  # a register
                at, new = 0x80000006, [r.choice(SPECIAL + [r.getrandbits(32)])]
            late, fails = r.choice([0, 0, 1, 2]), int(what == 'read' and r.random() < .1)
            x.m.cl.bench_pattern(m, 0, 0)
            if what == 'read':
                assert x.m.write(0, at, new)[0] == 0
            if what == 'register':
                new = [r.choice(SPECIAL + [r.getrandbits(32)])]
            full = b.bench_register(m, 0, V['V4_CL_WORDS']) + words & 0xffffffff == 0xffffffff      # only another program leaves it so: "load its AFI again"
            at_j = b.bench_register(m, 0, j)
            b.bench_pattern(m, pattern, words)
            b.bench_late(m, late)
            b.bench_fail(m, fails)
            if what == 'count':
                x.m.may_be_unknown = True
                got = x.m.count()
                assert got == 0 or got == cl.UNKNOWN and pattern, f'{got} messages read again, pattern {pattern:#x}'
                code = 0
            elif what == 'read':
                try:
                    got, code = list(x.m.read(0, at, len(new))), 0
                except AssertionError as e:
                    got, code = str(e), 1
                assert got == new if not code else pattern or fails, f'read {got}, there was {new}, pattern {pattern:#x}'
            else:
                code, why = x.m.write(0, at, new)
                b.bench_pattern(m, 0, 0)
                b.bench_late(m, 0)
                assert pattern or full if code else list(x.m.read(0, at, len(new))) == new, f'{what} {new} written: {code} {why}, pattern {pattern:#x}, count {words:#x}'
            assert what == 'register' or b.bench_register(m, 0, j) == at_j, 'the cycle has been written'
            b.bench_late(m, 0)
            b.bench_fail(m, 0)
            tally[what, 'an error' if code else 'right'] += 1
        b.bench_pattern(m, 0, 0)
        x.m.found()
        print('  ', dict(tally))


def group_rereads():
    """the FPGAs count what they read again: nothing when every write lands in order, also if the host is so slow that nobody finds room (the
    counter beside it); something when the lines of a message land one by one"""
    doc, istr = __import__('reset').cl_cores.full_program(cl.CONFS[0], 3, True)
    got = []
    for times in (QUICK, (5, 600, 1500, 0, 1, 2, 0)):
        with Room(doc, istr, cl.CONFS[0], seed=2, times=times) as x:                # seed 1 cuts the runs into cycles: the ring never fills
            for _ in range(3):
                x.m.cl.bench_pace(x.m.b, 60000 if times is QUICK else 40)
                x.s.run(6, 0 if times is QUICK else 1)              # held inputs: the FPGAs never wait for the host, but for its room
            if times is QUICK:
                assert any(x.m.cl.bench_register(x.m.b, f, V['V4_CL_EXCHANGE'] + 4 * 23) for f in range(3)), 'there was room for everything: this says nothing'
            x.s.check_same()
            got.append(x.m.count())
            before = x.m.resets
            x.m.cl.bench_error(x.m.b, 0)                            # so that the load resets
            x.s.load()
            assert x.m.resets == before + 1 and x.m.count() >= got[-1], f'{x.m.count()} messages read again after a reset, {got[-1]} before'
            if got[-1]:
                before = x.m.count()
                x.s.run(6, 1)
                assert x.m.count() > before
                cl.not_written(x.s, 2)                              # resets that go wrong do not count them twice
                x.s.load()
                x.s.check_same()
                x.m.may_be_unknown, err = True, C.create_string_buffer(cl.ERR)
                x.m.lose(2, 4000000, 0)                             # a card that does not answer just before a reset: its count is lost, for ever
                C.CFUNCTYPE(C.c_int, C.c_void_p, C.c_char_p)(x.m.port.f[8])(x.m.port.x, err)
                assert x.m.found()[0]
                x.s.load()
                x.s.run(6, 1)
                assert x.m.cl.bench_register(x.m.b, 0, V['V4_CL_EXCHANGE'] + 4 * 22) and x.m.count() == cl.UNKNOWN, f'{x.m.count()} messages read again, and some have been lost'
    print('   messages read again:', got)
    assert got[0] == 0 < got[1], f'messages read again with writes in order and out of order: {got}'
    # who reads again: only the FPGAs, if nobody sends anything to the host; the host too, if it alone receives long messages
    said = []
    for program in (chip.silence(doc, istr, random.Random(1), True), __import__('reset').cl_cores.full_program(cl.CONFS[0], 1, False)):
        with Room(*program, cl.CONFS[0], seed=2, times=(5, 600, 1500, 0, 1, 2, 0)) as x:
            x.s.run(40, 0)                                          # held inputs: not even their credits go to the host
            said.append((x.m.count(), sum(x.m.cl.bench_register(x.m.b, f, 0x200 + 4 * 22) for f in range(x.p.p.F))))
    print('   the library, the FPGAs:', said)
    assert said[0][0] == said[0][1] > 0 and said[1][0] > said[1][1], f'messages read again: {said}'



def group_start():
    """a run after one with held inputs and another mask, and one of the accesses that start it is lost. The writes of the registers are looked at
    before the start, or the run would go on for the cycles, or with the inputs or the mask, of the one before; without the start nothing moves.
    A look that is lost is looked at again, and nobody knows"""
    circuits = (programs.circuit(seed, SMALL, False) for seed in range(100))
    _name, doc, istr, *_ = next(x for x in circuits if x and x[1]['F'] == 1 and x[1]['Rn'] == carica4.RN and x[1]['ingressi'] and x[1]['condizioni'])
    S, said = chip.sequences, []

    def fresh(x):                                                   # the bench gives the inputs from the cycle where the machine is
        x.s.rt.drop()
        for y in (x.s.b.failed, x.s.b.err_in, x.s.b.err_out, x.s.b.too_wide):
            y.clear()
        x.s.b.next_cycle = x.s.ref.j
    for kind, lost in ((1, 0), (1, 1), (1, 2), (1, 3), (2, 0), (2, 1), (2, 2)):
        with Room(doc, istr, SMALL) as x:
            x.s.run(3, S.HELD, 1)
            fresh(x)
            x.s.check_same()
            before = L.fnxrt_error(x.s.rt.r).decode()               # it stays there until the next error
            x.m.lose(kind, 0, lost)
            try:
                x.s.run(4, S.STREAMING, 0)
                x.s.check_same()
                why = ''
            except (AssertionError, KeyError, lib.LibError) as e:     # KeyError: the run has stopped before what the bench has given
                why = L.fnxrt_error(x.s.rt.r).decode()
                assert why and why != before, f'access {kind} {lost} of a start lost, and no error: {type(e).__name__} {e}'
            n, where = x.m.found()
            assert n == 1, f'{n} accesses lost'
            if kind == 2:
                assert not why and where.startswith('read of 0x'), f'the {where} lost, and it was enough to look again: {why}'
            else:
                assert ('after writing' if lost < 3 else 'nothing moves') in why, f'the {where} lost: {why or "no error"}'
            said.append(f'{where}: {why or "all is right"}')
            if why:
                x.s.load()
            fresh(x)
            x.s.run(4, S.STREAMING, 0)
            x.s.check_same()
    print('  ', *said, sep='\n   ')


def group_number():
    """the number of the run after a reset, when it is past 32,768: an FPGA throws away what is of an old run, and the first batches reach it
    from the others before its own start"""
    doc, istr = __import__('reset').cl_cores.full_program(cl.CONFS[0], 2, True)
    with Room(doc, istr, cl.CONFS[0]) as x:
        x.s.run(3, 0)
        assert L.v4_test_run_number(x.m.v, 40000) == 0
        x.m.cl.bench_error(x.m.b, 0)                                # so that the load resets
        before = x.m.resets
        x.s.load()
        assert x.m.resets == before + 1
        x.m.cl.bench_stagger(x.m.b, 3000)
        x.s.run(4, 0)
        x.s.check_same()


def group_clock():
    """the clock of the cores: not there yet, lost, of another frequency"""
    if not circuit.two_clocks():
        return print('   this circuit has one clock only: nothing to look at')
    doc, istr = next((d, i) for n, d, i in chip.small() if n == 'counter')
    lost, why = 'the clock of its cores has been lost: load its AFI again', C.create_string_buffer(cl.ERR)
    for what in ('a register', 'the same through the DMA', 'a memory', 'a word written', 'a register written', 'the errors'):
        with Room(dict(doc, W=64), istr, SMALL) as x:
            b, m, port = x.m.cl, x.m.b, x.m.port
            x.s.run(3, 0)
            b.bench_lose_clock(m, 0, 0)
            for _ in range(600):
                b.bench_relax(m)
            said = b.bench_register(m, 0, 0x34)
            assert said & 0xffff == 2, f'the clock has been lost, and register 0x34 says {said:#x}'
            text = ''
            if what == 'the errors':
                text = why.value.decode() if C.CFUNCTYPE(C.c_int, C.c_void_p, C.c_char_p)(port.f[7])(port.x, why) else ''
            elif 'written' in what:
                text = x.m.write(0, 1 << 18 if what == 'a word written' else 0x80000007, [5])[1]
            else:
                try:
                    x.m.read(0, 1 << 18 if what == 'a memory' else 0x80000006, 2 if what == 'the same through the DMA' else 1)
                except AssertionError as e:
                    text = str(e)
            assert lost in text, f'{what}, and the clock has been lost: {text!r}'
            x.m.shut()
            c, h = cl.Config(), C.c_void_p()
            b.bench_config(m, C.byref(c))
            for says, text in ((said, lost), (2000 << 16, 'the clock of its cores is not there: load its AFI again')):
                b.bench_clock_says(m, 0, says, 0)
                e = b.fnx_cl_open(C.byref(h), C.byref(c), why)
                assert e and text in why.value.decode(), f'opened with {says:#x} in 0x34: {e} {why.value.decode()}'
            b.bench_load_afi(m)
            b.bench_pace(m, 4)
            b.bench_clock_says(m, 0, 2000 << 16, 5)                 # the clock is not there at once: the opening waits for it
            e = b.fnx_cl_open(C.byref(x.m.h), C.byref(c), why)
            assert not e, f'opened just before the clock is there: {e} {why.value.decode()}'
            x.m.opened()
            x.s.rt = lib.Rt(x.s.name, x.m.backend)
            x.s.load()
            x.s.run(3, 0)
            x.s.check_same()
    r, tally = random.Random(3), collections.Counter()
    for i in range(16):                                             # it goes away in the middle of a long DMA
        with Room(dict(doc, W=1024), istr, SMALL) as x:
            b, m, d = x.m.cl, x.m.b, [r.getrandbits(16) for _ in range(1024)]
            assert x.m.write(0, 1 << 18, d)[0] == 0
            b.bench_lose_clock(m, 0, r.randrange(400))
            try:
                got, text = x.m.write(0, 1 << 18, d)[1] if i % 2 else list(x.m.read(0, 1 << 18, 1024)), ''
                assert i % 2 or got == d, 'wrong words'
                text = got if i % 2 else ''
            except AssertionError as e:
                text = str(e)
            assert not text or lost in text, f'the clock lost in the middle of a DMA: {text!r}'
            x.m.check()
            said = b.bench_register(m, 0, 0x34) & 2
            assert text or not said or i % 2 and x.m.write(0, 1 << 18, [1])[0], 'without clock, and all is right'
            tally['written' if i % 2 else 'read', 'an error' if text else f'all is right, and the clock {"has gone away after it" if said else "is there"}'] += 1
            x.m.shut()
            b.bench_lose_clock(m, -1, 0)
            b.bench_load_afi(m)
            x.m.open()
            x.s.rt = lib.Rt(x.s.name, x.m.backend)
            x.s.load()
    print('  ', dict(tally))
    doc, istr = __import__('reset').cl_cores.full_program(cl.CONFS[0], 2, True)
    with Room(doc, istr, cl.CONFS[0]) as x:                         # two FPGAs, and one says that it runs faster
        x.m.shut()
        c, h = cl.Config(), C.c_void_p()
        x.m.cl.bench_config(x.m.b, C.byref(c))
        x.m.cl.bench_clock_says(x.m.b, 1, 2250 << 16 | 1, 0)
        e = x.m.cl.fnx_cl_open(C.byref(h), C.byref(c), why)
        assert e and re.search(r'run at 2250 tenths of MHz, those of slot \d at 2000: they are not the same AFI', why.value.decode()), why.value.decode()
        x.m.cl.bench_clock_says(x.m.b, 0, 0, 0)
        x.m.open()


def group_lane():
    """the lane: its place in the map, how many registers and slots it has, the bank of each port and slot"""
    sys.path.insert(0, os.path.join(HOST, '..', 'host-lane'))
    import cl_lane
    cl_lane.limits(V['V4_LANE_REGISTERS'], V['V4_LANE_SLOTS'])
    for i in range(3):
        _tally, bad = cl.many((i, 2, cl_lane.sequence))
        assert not bad, bad


GROUPS = {n[6:]: f for n, f in list(globals().items()) if n.startswith('group_')}


# ---------------------------------------------------------------------------------------------- the numbers changed one at a time
# who must see a number: `runs`, if it is not here
SEEN_BY = dict(V4_RUNNING='states', V4_DRAINING='states', V4_R_CYCLE='cycle', V4_MAX_VCPL='vcpl', V4_MAX_Q='q', V4_MAX_ROWS='rows', V4_ROW='rows', V4_MAX_BATCHES='built',
               V4_MAX_LANES='built', V4_QUEUE_MARGIN='queue', V4_BATCH_CYCLES='deliver', V4_X_REREADS='rereads', V4_CL_ALL_ERRORS='cl', V4_R_ERRORS='errors', V4_R_RUN='number', V4_CL_CLOCK='clock', V4_CL_NO_CLOCK='clock',
               V4_CLOCK_THERE='clock', V4_CLOCK_LOST='clock', V4_CLOCK_SHIFT='clock',
               **dict.fromkeys(('V4_R_LANE', 'V4_CTL_LANE_LENGTHS', 'V4_LANE_REGISTERS', 'V4_LANE_SLOTS', 'V4_LANE_PORTS', 'V4_LANE_BANK'), 'lane'))
# not one more and one less: those that are not a number of the circuit, or that count by bits or by bytes
INSTEAD = dict(V4_THE_MACHINE=(0, 1 << 30), V4_CL_ALL_ERRORS=(0x0F, 0x1E, 0x20), V4_DMA_BYTES=(4, 16), V4_CLOCK_LOST=(1, 4),
               V4_X_REREADS=(21, 23, 24, 31), V4_DMA_MOST=(16384,))                                # how much the driver takes in one call: with less there are only more calls


def changes(name, v):
    if name in INSTEAD:
        return INSTEAD[name]
    step = 4 if name.startswith('V4_CL_') and name not in ('V4_CL_IDENTITY', 'V4_CL_VERSION_1') else 1
    return [x for x in (v - step, v + step) if x >= 0]


def changed(job):
    """(name, value, group, what happened, text)"""
    name, v, group = job
    d = os.path.join(WORK, f'{os.getpid()}-{name}_{v}_{group}', 'host-v4')
    shutil.rmtree(os.path.dirname(d), ignore_errors=True)
    for part in ('src', 'include', 'tests'):
        shutil.copytree(os.path.join(HOST, part), os.path.join(d, part), ignore=shutil.ignore_patterns('__pycache__'))
    for x in ('runtime-host', 'exchange-shell', 'scambio-pcim'):
        os.symlink(os.path.join(os.path.dirname(HOST), x), os.path.join(os.path.dirname(d), x))
    shutil.copy(os.path.join(HOST, 'Makefile'), d)
    path = os.path.join(d, HEADER)
    with open(path) as f:
        text = f.read()
    text, n = re.subn(rf'(\b{name}\s*=\s*|#define {name} +)(0x\w+|\d+)', lambda m: m[1] + str(v), text)
    with open(path, 'w') as f:
        f.write(text)
    if n != 1 or numbers(d)[name] != v:                             # `v` is the number of before when it is to see whether the test works
        return *job, 'not tried', f'{n} places in the header'
    r = subprocess.run(['make', '-s', 'build/tests.so', 'CFLAGS=-std=c11 -O2 -fPIC'], cwd=d, capture_output=True, text=True)
    if r.returncode:
        return *job, 'not tried', 'it does not compile: ' + r.stderr[-300:]
    env = dict(os.environ, HOST_V4_SOURCES=d, FNXRT_LIB=os.path.join(d, 'build', 'tests.so'), PYTHONDONTWRITEBYTECODE='1')
    p = subprocess.Popen([sys.executable, os.path.abspath(__file__), '--groups', group], env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, start_new_session=True)
    try:
        lines = p.communicate(timeout=480)[0].splitlines() or ['']
        why = [x for x in lines if x.startswith('DIFFERENT')]
        if any('does not build' in x for x in why):
            p.returncode = 2
        got = 'seen' if p.returncode == 1 and why or p.returncode < 0 else 'missed' if not p.returncode and lines[-1] == 'RIGHT' else 'the test has not worked'
        why = why or [f'killed by signal {-p.returncode}' if p.returncode < 0 else lines[-1]]
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)                            # it and its own processes
        p.wait()
        got, why = 'seen', ['it never ends']
    shutil.rmtree(os.path.dirname(d))
    return *job, got, why[0]


def all_changes(a):
    values = numbers(HOST)
    jobs = [(n, x, SEEN_BY.get(n, 'runs')) for n, v in values.items() for x in changes(n, v) if not a.only or n in a.only][a.part[0]::a.part[1]]
    import circuit
    if not circuit.two_clocks():
        jobs = [x for x in jobs if x[2] != 'clock']                 # nobody could see them
        print('this circuit has one clock only: the numbers of the clock of the cores are not tried')
    assert set(SEEN_BY) | set(INSTEAD) <= set(values), 'a name that the header does not have'
    bad = 0
    with concurrent.futures.ThreadPoolExecutor(a.processes) as pool:
        # first the numbers as they are: a test that fails anyway sees nothing
        for _name, _v, group, got, why in pool.map(changed, [('V4_ROW', values['V4_ROW'], g) for g in sorted({j[2] for j in jobs})]):
            print(f'{"right" if got == "missed" else "WRONG: " + got:6} nothing changed ({group}): {why[:170]}', flush=True)
            bad += got != 'missed'
        if bad:
            print('WRONG')
            return True
        for name, v, group, got, why in pool.map(changed, jobs):
            bad += got != 'seen'
            print(f'{got if got == "seen" else got.upper():6} {name} = {v}, not {values[name]} ({group}): {why[:170]}', flush=True)
    print(f'{len(values)} numbers; {len(jobs) - bad} of {len(jobs)} changes seen')
    print('WRONG' if bad or not jobs else 'RIGHT')
    return bool(bad or not jobs)


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--groups', nargs='*', default=list(GROUPS), choices=list(GROUPS))
    a.add_argument('--change', action='store_true')
    a.add_argument('--only', nargs='*', default=[])
    a.add_argument('--part', type=int, nargs=2, default=(0, 1), help='i n: with --change, one number in n, from the i-th')
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    if a.change:
        return all_changes(a)
    tools()
    bad = 0
    for g in a.groups:
        try:
            GROUPS[g]()
            print(f'right  {g}', flush=True)
        except Exception as e:                                      # noqa: BLE001
            bad += 1
            print(f'DIFFERENT: {g}: {type(e).__name__} {" ".join(str(e).split())[:600]}', flush=True)
    print('RIGHT' if not bad else f'WRONG: {bad}')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
