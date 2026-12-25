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
CONFS = [dict(NX=2, NY=2, L=4, DP=2, DT=2), dict(NX=2, NY=3, L=7, DP=3, CN=2, DT=2)]
SMALL = dict(NX=2, NY=1, L=3, DP=2, DT=2)
STUCK, WRITE_ERROR, READ_ERROR, COMMAND, CL_ERROR, DEAD, REFUSED, BELL = range(1, 9)
TROUBLES = {STUCK: (lib.ETIMEOUT, 'nothing moves'), WRITE_ERROR: (lib.EMACHINE, 'of the exchange'), READ_ERROR: (lib.EMACHINE, 'of the exchange'),
            COMMAND: (lib.EMACHINE, 'a command while it was running'), CL_ERROR: (lib.EMACHINE, 'errors 0x1 of the CL'),
            DEAD: (lib.EMACHINE, 'does not answer'), REFUSED: (lib.EBACKEND, 'cannot be'),
            BELL: (lib.EMACHINE, 'a bell that cannot be')}
ERR = 2048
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
                                 ('bench_drop', None, [V, I]), ('bench_half', None, [V, I]), ('bench_refuse', None, [V, I]), ('bench_fail', None, [V, I]), ('bench_error', None, [V, I]), ('bench_identity', None, [V, u32, u32]), ('bench_lost', None, [V, I]), ('bench_register', u32, [V, I, u32]), ('bench_poke', None, [V, I, u32, u32]),
                                 ('bench_fill', I, [V, C.c_int64]), ('bench_fill_at_start', None, [V, C.c_int64]), ('bench_filled', I, [V]), ('bench_die', None, [V, V]),
                                 ('fnx_cl_open', I, [V, V, C.c_char_p]), ('fnx_cl_port', None, [V, V]), ('fnx_cl_close', I, [V, V, C.c_char_p])):
        f = getattr(so, name)
        f.restype, f.argtypes = returns, takes
    return so


def sizes_of(car):
    """as the parameters of the circuit; a program does not say how deep the registers of the pipeline are"""
    d, m = car.p.doc, car.lim
    return dict({k: d[k] for k in ('NX', 'NY', 'L', 'W')}, DP=car.p.doc.get('DP', 2), **{k: m[k] for k in circuit.SIZES if k in m}, SENZA_MEM=m['SENZA_MEM'])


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
        self.new_pace()
        self.open()

    def open(self):
        c, err, port = Config(), C.create_string_buffer(ERR), Port()
        self.h, self.v = C.c_void_p(), C.c_void_p()
        self.cl.bench_config(self.b, C.byref(c))
        if self.r.random() < .3:                                    # the AFI of another program
            self.cl.bench_identity(self.b, *self.r.choice([(0x464E5832, 0), (0, 2)]))
            e = self.cl.fnx_cl_open(C.byref(self.h), C.byref(c), err)
            assert e == lib.EBACKEND and b'it is not the CL of this program' in err.value and not self.h, f'opening on another CL: {e} {err.value.decode()}'
            assert not self.cl.bench_count(self.b, 3), 'files of the DMA left open'
            self.cl.bench_identity(self.b, 0, 0)
        e = self.cl.fnx_cl_open(C.byref(self.h), C.byref(c), err)
        assert e == 0, f'opening: {e} {err.value.decode()} {self.wrong()}'
        self.cl.fnx_cl_port(self.h, C.byref(port))
        assert port.fpgas == self.used
        self.port = port
        assert L.fnx_v4_open(C.byref(self.v), C.byref(port), C.byref(chip.Options(self.wait_ns, self.r.choice([1000, 20000, 200000])))) == 0
        self.backend = lib.Backend()
        L.fnx_v4_backend(self.v, C.byref(self.backend))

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
        return n.value

    def shut(self):
        n, err = u64(), C.create_string_buffer(ERR)
        L.fnx_v4_close(self.v)
        e = self.cl.fnx_cl_close(self.h, C.byref(n), err)
        assert e == 0, f'closing: {e} {err.value.decode()} {self.wrong()}'
        self.rereads += n.value
        assert n.value < 1 << 31, f'{n.value} messages read again'
        assert not self.cl.bench_count(self.b, 3), 'files of the DMA left open'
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
            m.shut()
            if how == 'loads the AFI':
                m.cl.bench_load_afi(m.b)
        m.new_pace()
        m.open()
        m.check()
        self.tally['another program: the one before ' + how] += 1


def life(seed, r, conf):
    if conf is SMALL:
        name, doc, istr, _lim, cir = chip.life(seed, r, kinds=('small',))
        return name, dict(doc, W=max(doc['W'], 64)), istr, chip.programs.prove4.limiti(conf), cir
    return chip.life(seed, r, (conf,), ('circuit', 'ahead', 'dense', 'dense', 'silent', 'mute'))


def program(seed, r, conf):
    p = chip.Program(*life(seed, r, conf))
    return p, dict(sizes_of(p.car), DP=conf['DP'])


def dead_load(s):
    """a load on a card that has fallen off: it cannot even be stopped, and the text says which one it is"""
    m, dead = s.f, s.r.randrange(s.f.used)
    if s.broken:
        s.load()
    m.cl.bench_trouble(m.b, DEAD, 0, dead)
    m.cl.bench_relax(m.b)
    code, why = L.fnxrt_load(s.rt.r), L.fnxrt_error(s.rt.r).decode()
    assert code == lib.EMACHINE and f'load the AFI again: slot {m.lead + dead}' in why, f'a load on a dead card: {code} {why}'
    m.trouble(0, 0)
    s.tally['loads on a dead card'] += 1
    s.load()
    s.check_same()


def dead_state(s):
    """a card that falls off with the engine stopped: whoever reads the state has the right value or an error, never one made of ones"""
    m, r, c, one = s.f, s.r, s.c, s.r.random() < .4                 # one: a DMA that fails once, on a card that is well
    if s.broken:
        s.load()
    if one:
        m.cl.bench_fail(m.b, 1)
    else:
        m.cl.bench_trouble(m.b, DEAD, 0, r.randrange(m.p.p.F))      # one of the program
        m.cl.bench_relax(m.b)
    names = [(lib.STATE, n, 1, lambda n=n: s.ref.register(n)) for n in c.registers]
    names += [(lib.STATE, n, x['profondita'], lambda n=n: s.ref.it.M[s.ref.id_mem[n]]) for n, x in c.memories.items()]
    names += [(lib.OUTPUT, n, 1, lambda n=n: s.ref.outputs[n]) for n in c.outputs if s.ref.j]
    names.append(('snapshot', '', 0, None))
    r.shuffle(names)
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
    s.tally[('a read gone wrong once: ' if one else 'a dead card does not give ') + {lib.STATE: 'a register or a memory', lib.OUTPUT: 'an output'}.get(scope, scope)] += 1
    s.load()
    s.check_same()


def not_written(s, n):
    """a register of the exchange that cannot be written while it is turned on, in n loads in a row: at a reset, so there must be one"""
    s.f.cl.bench_error(s.f.b, 0)
    s.f.cl.bench_refuse(s.f.b, n)
    code, why = L.fnxrt_load(s.rt.r), L.fnxrt_error(s.rt.r).decode()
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


def sequence(seed, steps):
    r, tally, machine, before = random.Random(f'cl {seed}'), collections.Counter(), None, lib.live.value
    title, i, t0 = '', None, time.time()
    conf = [*CONFS, *CONFS, SMALL][seed % 5]
    with tempfile.TemporaryDirectory(prefix='host-v4-') as folder:
        try:
            how_many = r.choice([1, 2])
            chosen = [program(seed * 10 + n, r, conf) for n in range(how_many)]
            most = max(p.p.F for p, _ in chosen)
            W = max(s['W'] for _, s in chosen)
            for n, (p, sizes) in enumerate(chosen):
                title = p.title
                if sizes['W'] != W:                                 # the machine is one: its memory is that of the program that wants more
                    p = chip.Program(p.title, dict(p.doc, W=W), p.instructions, chip.programs.prove4.limiti(conf), p.circuit)
                    sizes['W'] = W
                if machine is None:
                    machine = Machine(r, r.randint(most, 3) if r.random() < .3 else most, sizes)
                i = 'opening'
                s = Scenario(seed * 10 + n, r, p, machine, folder)
                try:
                    s.check_same()
                    tally['programs'] += 1
                    tally[f'programs with {p.p.F} FPGAs'] += 1
                    tally['programs ' + title.split()[0]] += 1
                    if r.random() < .15:
                        s.run()
                        if not s.broken:
                            s.far(r.choice([1 << 32, 1 << 16]) - r.randint(1, 12))
                    for i in range(steps):
                        machine.new_pace()
                        x = r.random()
                        if OFTEN and x < .3:
                            globals()[OFTEN[0]](*(s, r)[:1 + (OFTEN[0] == 'bad_loads')])
                        elif x < .12:
                            kind = ONLY[0] if ONLY else r.choice([k for k in TROUBLES if k != STUCK or p.doc['lotti']])
                            s.trouble(kind, r.randint(1, 12) if kind in (WRITE_ERROR, READ_ERROR) else r.randint(1, 1500) if kind == STUCK else r.randint(1, 8),
                                      {TROUBLES[kind][0]}, TROUBLES[kind][1])
                        elif x < .17:
                            bad_loads(s, r)
                        elif x < .18:
                            dead_load(s)
                        elif x < .22:
                            dead_state(s)
                        elif x < .28:
                            s.bench_errors()
                        else:
                            s.step()
                    if r.random() < .5:
                        how = r.choice(['dies', 'dies', 'closes', 'loads the AFI', 'falls off'])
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
    i, steps = x
    with open(f'{NOW}{os.getpid()}', 'w') as f:                     # if the library kills the process, this says with what
        f.write(f'sequence {i}')
    try:
        return sequence(i, steps), None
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


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--sequences', type=int, default=200)
    a.add_argument('--first', type=int, default=0)
    a.add_argument('--steps', type=int, default=10)
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--often', choices=['dead_state', 'bad_loads', 'dead_load'])
    a.add_argument('--trouble', type=int, choices=list(TROUBLES))
    a.add_argument('--one', action='store_true')
    a = a.parse_args()
    OFTEN[:] = [a.often] if a.often else []
    ONLY[:] = [a.trouble] if a.trouble else []
    t0 = time.time()
    chip.motore4.libreria()                                         # built once, before the processes
    return tell(*all_of([(i, a.steps) for i in range(a.first, a.first + a.sequences)], many, a), t0)


if __name__ == '__main__':
    sys.exit(main())
