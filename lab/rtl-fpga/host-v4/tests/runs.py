"""Test 2: random sequences of runs (held, streamed, reactive), deposits, snapshots, restores, loads, also of other programs, on 1-3 FPGAs that
are the model of `machines/model.cpp`. After every action the state by name, the outputs, the word of the conditions, and every physical
register, word of memory and mailbox are those of the reference.

Usage: python3 runs.py [--sequences 1000] [--first 0] [--steps 25] [--processes 4] [--one]     (--one: it stops at the first difference)"""
import argparse
import collections
import concurrent.futures
import ctypes as C
import glob
import multiprocessing
import os
import random
import re
import subprocess
import sys
import tempfile
import time
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import chip  # noqa: E402
from chip import L, Port, carica4, lib, u32, u64  # noqa: E402

NOW = os.path.join(chip.programs.BUILD, f'runs-{os.getpid()}-')
TROUBLES = {1: (lib.ETIMEOUT, 'nothing moves'), 2: (lib.EMACHINE, 'arrives twice'), 3: (lib.EMACHINE, 'it is of run'), 4: (lib.EMACHINE, 'not in the program'),
            5: (lib.EMACHINE, 'not in the program'), 6: (lib.EMACHINE, 'cannot be'), 7: (lib.EMACHINE, 'nobody has spent'), 8: (lib.EMACHINE, 'errors'),
            9: (lib.EMACHINE, 'the transport has an error'), 10: (lib.EMACHINE, 'cannot be'),
            11: (lib.EMACHINE, 'cannot be|goes on after|the run ends at|nothing moves'), 12: (lib.EMACHINE, 'nobody has spent'), 13: (lib.EMACHINE, 'errors')}


def model():
    so = C.CDLL(os.environ.get('HOST_V4_MODEL', os.path.join(HERE, '..', 'build', 'model.so')))
    V, I = C.c_void_p, C.c_int
    for name, returns, takes in (('new', V, [u32, V, u32, I, I, I]), ('free', None, [V]), ('port', None, [V, V]), ('program', I, [V, V, C.c_long, V, V]),
                                 ('wanted', None, [V, I, V, V, C.c_long]), ('trouble', None, [V, I, I, I]), ('fired', I, [V]), ('wrong', C.c_char_p, [V]),
                                 ('calls', u64, [V]), ('resets', I, [V]), ('lengths', C.c_long, [V, V, C.c_long]), ('same', I, [V, V, C.c_char_p, C.c_size_t]), ('core', I, [V, I, I, V, C.c_char_p, C.c_size_t]),
                                 ('pace', None, [V, I, I, I]), ('nap', None, [V, u32]), ('sizes', None, [V, V]), ('lane', None, [V, u64])):
        f = getattr(so, 'model_' + name)
        f.restype, f.argtypes = returns, takes
    return chip.motore4.tipi(so, chip.motore4.FUNZIONI)


SO = model()


class Lengths:
    def __init__(self, m):
        self.m = m

    def __iter__(self):
        b = (u32 * 1000)()
        return iter(b[:SO.model_lengths(self.m, b, 1000)])

    def clear(self):
        list(self)


class Machine:
    """the model behind the library, for one program after the other"""

    def __init__(self, r, fpgas, sizes, wait_ns=3000000):
        self.so, self.r = SO, r
        self.m = SO.model_new(fpgas, sizes, r.getrandbits(32), 1, 1, 1)
        self.new_pace()
        port = Port()
        SO.model_port(self.m, C.byref(port))
        self.v = C.c_void_p()
        assert L.fnx_v4_open(C.byref(self.v), C.byref(port), C.byref(chip.Options(wait_ns, r.choice([100, 1000, 20000])))) == 0
        self.backend = lib.Backend()
        L.fnx_v4_backend(self.v, C.byref(self.backend))
        self.lengths = Lengths(self.m)

    def new_pace(self):
        """journeys and speeds: from a machine that does nothing without the host to one that does much between two calls"""
        r = self.r
        SO.model_pace(self.m, r.choice([1, 5, 50, 400]), r.choice([0, 1, 1, 8, 100]), r.random() < .7)

    def program(self, p):
        b = [x - (1 << 64) if x >> 63 > 0 else x for x in p.car.blocco()]
        deadlines = [x.get('scadenza', 0) for x in p.doc['lotti']]
        assert SO.model_program(self.m, (C.c_int64 * len(b))(*b), len(b), (C.c_int * max(1, len(deadlines)))(*deadlines), p.sizes()) == 0, self.wrong()
        for f in range(p.p.F):
            w = [(a, d) for a, d in p.car.scritture(f) if (a >> 28 != 8 if a >> 31 else a >> 18 & 3 == 2 or a >> 18 & 3 == 3 and a & 0x3ffff < 8192)
                 or a >> 28 == 8 and a & 31 in (0, 12, 13, 14, 15, 16, 17)]
            SO.model_wanted(self.m, f, (u32 * len(w))(*(a for a, _ in w)), (u64 * len(w))(*(d for _, d in w)), len(w))

    def wrong(self):
        return SO.model_wrong(self.m).decode()

    def check(self):
        assert not self.wrong(), 'the machine: ' + self.wrong()

    @property
    def calls(self):
        return SO.model_calls(self.m)

    @property
    def resets(self):
        return SO.model_resets(self.m)

    def same(self, ref):
        t = C.create_string_buffer(300)
        return '' if SO.model_same(self.m, ref.m.m, t, 300) else t.value.decode()

    def trouble(self, kind, countdown):
        SO.model_trouble(self.m, kind, countdown, 0)

    def fired(self):
        return SO.model_fired(self.m)

    def close(self):
        self.check()
        L.fnx_v4_close(self.v)
        SO.model_free(self.m)


def life(seed, r):
    return chip.Program(*chip.life(seed, r))


def sequence(seed, steps, life=life, most=3):
    r, tally, machine, before = random.Random(f'runs {seed}'), collections.Counter(), None, lib.live.value
    title, i = '', None
    with tempfile.TemporaryDirectory(prefix='host-v4-') as folder:
        try:
            programs = r.choice([1, 1, 2, 3])
            for n in range(programs):             # one program after the other, on the same machines
                p = life(seed * 10 + n, r)
                title = name = p.title
                if machine is None:
                    machine = Machine(r, r.randint(p.p.F, most) if programs == 1 else most, p.sizes())
                else:
                    SO.model_sizes(machine.m, p.sizes())
                SO.model_lane(machine.m, p.lane)
                i = 'opening'
                s = chip.Scenario(seed * 10 + n, r, p, machine, folder)
                try:
                    s.check_same()
                    tally['programs'] += 1
                    tally[f'programs with {p.p.F} FPGAs'] += 1
                    tally['programs ' + name.split(':' if ':' in name else None)[0]] += 1
                    if r.random() < .25:
                        s.run()
                        if not s.broken:
                            s.far(r.choice([1 << 32, 1 << 32, 1 << 40, 1 << 16, (1 << 64) - 5000]) - r.randint(1, 12))
                    for i in range(steps):
                        if r.random() < .2:
                            machine.new_pace()
                        if not p.streams and not s.broken and r.random() < .1:
                            s.run(r.randint(100, 200), chip.sequences.STREAMING)          # nothing but the host itself limits the groups
                        if i % 6 == 5 and r.random() < .5:
                            s.bench_errors()
                        if r.random() < .04:
                            kind = r.choice([k for k in TROUBLES if (k != 7 or p.streams) and (k != 11 or p.p.ferma)])
                            s.trouble(kind, r.randint(1, 12), {TROUBLES[kind][0], *([lib.ETIMEOUT] if kind == 11 else [])}, TROUBLES[kind][1], (1 << len(p.conditions)) - 1 if kind == 11 else 0)
                        else:
                            SO.model_nap(machine.m, 30 if r.random() < .1 else 0)          # longer than the longest wait: nothing must change
                            s.step()
                            SO.model_nap(machine.m, 0)
                    if n + 1 < programs and r.random() < .5:                              # the next program finds the machine as an error leaves it
                        kind = r.choice([k for k in TROUBLES if (k != 7 or p.streams) and k != 11])
                        s.trouble(kind, r.randint(1, 12), {TROUBLES[kind][0]}, TROUBLES[kind][1], load=False)
                        s.tally['another program after an error, without a load'] += 1
                    tally.update(s.tally)
                finally:
                    s.close()
        except BaseException as e:
            raise AssertionError(f'sequence {seed}, {title}, step {i}: {type(e).__name__} {e} at {" < ".join(f"{os.path.basename(x.filename)}:{x.lineno}" for x in reversed(traceback.extract_tb(e.__traceback__)[-4:]))}') from e
        finally:
            if machine and not sys.exc_info()[0]:
                machine.close()
    assert lib.live.value == before, f'sequence {seed}: memory not given back'
    tally['sequences'] += 1
    return tally


def many(x, life=life, most=3):
    first, n, steps = x
    out, bad = collections.Counter(), []
    for i in range(first, first + n):
        with open(f'{NOW}{os.getpid()}', 'w') as f:             # if the library kills the process, this says with what
            f.write(f'sequence {i}')
        try:
            out += sequence(i, steps, life, most)
        except AssertionError as e:
            bad.append(str(e))
    return out, bad


def main(many=many, wanted=()):
    """`wanted`: pieces of the lines of the tally that must be there, or the test has not seen what it is for"""
    a = argparse.ArgumentParser()
    a.add_argument('--sequences', type=int, default=1000)
    a.add_argument('--first', type=int, default=0)
    a.add_argument('--steps', type=int, default=25)
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--one', action='store_true')
    a = a.parse_args()
    t0, tally, bad = time.time(), collections.Counter(), []
    chip.motore4.libreria()                                     # built once, before the processes
    with concurrent.futures.ProcessPoolExecutor(a.processes, multiprocessing.get_context('fork')) as pool:
        waiting = [pool.submit(many, (i, min(5, a.first + a.sequences - i), a.steps)) for i in range(a.first, a.first + a.sequences, 5)]
        try:
            for w in concurrent.futures.as_completed(waiting):
                t, b = w.result()
                tally += t
                bad += b
                if bad and a.one:
                    pool.shutdown(wait=True, cancel_futures=True)
                    break
        except concurrent.futures.process.BrokenProcessPool:
            bad.append('a process has died; they were at: ' + '; '.join(open(x).read() for x in glob.glob(NOW + '*')))
    for x in glob.glob(NOW + '*'):
        os.remove(x)
    bad += [f'never seen: {x}' for x in wanted if not any(re.search(x, str(k)) for k in tally)]
    for k in sorted(tally, key=str):
        print(f'{tally[k]:8} {k}')
    print(f'{time.time() - t0:.0f} s')
    for e in bad[:10]:
        print('DIFFERENT:', e[:600])
    print('RIGHT' if not bad else f'WRONG: {len(bad)}')
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
