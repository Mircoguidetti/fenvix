"""P1 of docs/rtl-fpga/lr10-v4-run/PIANO.md: the engine `run_v4.cpp` on random circuits.

    python check_random.py [--count 300] [--from 0] [--processes 4]

Every circuit is compiled twice for the same FPGAs, without the lane and with it, by `multi-fpga/compile_multi.py`. Both programs run in the engine, and after
every cycle outputs, registers and memories are compared with the interpreter of the chip (`compare` of `multi-fpga/tests.py`); then from random registers with
`fast_multi.py`. After every cycle the marks of the two programs are the same, and a flipped bit changes them. Where there is a memory, an address outside of it, a write to a word of
no memory and a read of a word whose write is on its way have to stop the engine. Exit code 1 if anything is different, or if one of NEEDS happened too few times.
"""
import argparse
import collections
import concurrent.futures as cf
import ctypes
import multiprocessing
import os
import random
import re
import subprocess
import sys
import tempfile

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, '..', 'multi-fpga'), HERE]
import tests as multi  # noqa: E402  (of multi-fpga, and before anything else: lane.py puts in the path other folders with a tests.py)
import export  # noqa: E402
from tests import C, circuits, fast_multi, same  # noqa: E402

BUILT = os.environ.get('RUN_V4_LIBRARY', '/tmp/run_v4-library.so')
STOPS = ('an address outside the memory', 'a write to a word of no memory', 'a read of a word on its way')
NEEDS = {'8 FPGAs, without the lane': 20, '8 FPGAs, with the lane': 20, 'instructions in the lane': 1, 'the same marks with and without the lane': 200, **dict.fromkeys(STOPS, 1)}  # in 300 circuits


def build():
    subprocess.run(['g++', '-std=c++17', '-O2', '-Wall', '-Wextra', '-Werror', '-pthread', '-shared', '-fPIC', '-DLIBRARY', os.path.join(HERE, 'run_v4.cpp'), '-o', BUILT], check=True)


def library():
    so, P = ctypes.CDLL(BUILT), ctypes.c_void_p
    for name, result, arguments in (('run_new', P, [ctypes.c_char_p, ctypes.c_int]), ('run_said', ctypes.c_char_p, []), ('run_free', None, [P]), ('run_vcycle', ctypes.c_int, [P, P, P]),
                                    ('run_state', ctypes.c_long, [P, P]), ('run_put', None, [P, P]), ('run_mark', ctypes.c_uint64, [P, ctypes.c_int])):
        getattr(so, name).restype, getattr(so, name).argtypes = result, arguments
    return so


class Stopped(Exception):
    pass


class Engine:
    """the engine, with the names that `multi.compare` uses for a machine"""

    def __init__(self, m, threads):
        self.doc, self.so, self.fpga = m.doc, library(), []
        with tempfile.TemporaryDirectory() as d:
            export.write(m, os.path.join(d, 'p.run'))
            self.m = self.so.run_new(os.path.join(d, 'p.run').encode(), threads)
        if not self.m:
            raise Stopped(self.so.run_said().decode())
        self.size, self.k, self.now = self.so.run_state(self.m, None), 0, None

    def close(self):
        self.so.run_free(self.m)

    def vcycle(self, inputs):
        doc = self.doc
        a, b = (ctypes.c_uint64 * (n + 1) for n in (len(doc['ingressi']), len(doc['uscite'])))
        a, b = a(*(inputs[n] for n in doc['ingressi'])), b()
        self.now = None
        if self.so.run_vcycle(self.m, a, b):
            raise Stopped(self.so.run_said().decode())
        return dict(zip(doc['uscite'], b))

    def corsa(self, n, inputs):
        out = {}
        for k in range(self.k, self.k + n):
            u = self.vcycle(inputs(k))
            out[k] = {(x, q): v >> 16 * q & 0xFFFF for x, v in u.items() for q in range((self.doc['uscite'][x]['w'] + 15) // 16)}
        self.k += n
        return out

    def state(self):
        """{name: value or list of values}"""
        if self.now is None:
            words = np.zeros(self.size, np.uint16)
            self.so.run_state(self.m, words.ctypes.data)
            words, at, self.now = words.tolist(), 0, {}
            for n, x in self.doc['registri'].items():
                k = len(x['padrone'])
                self.now[n], at = sum(v << 16 * j for j, v in enumerate(words[at:at + k])), at + k
            for n, x in self.doc['memorie'].items():
                k = x['parole_per_voce']
                self.now[n] = [sum(v << 16 * j for j, v in enumerate(words[i:i + k])) for i in range(at, at + k * x['profondita'], k)]
                at += k * x['profondita']
            same('words of the state', at, self.size)
        return self.now

    def leggi_registro(self, n):
        return self.state()[n]

    leggi_memoria = leggi_registro

    def put(self, registers):
        words = [registers[n] >> 16 * j & 0xFFFF for n, x in self.doc['registri'].items() for j in range(len(x['padrone']))]
        self.so.run_put(self.m, np.array(words, np.uint16).ctypes.data)
        self.now = None

    def marks(self):
        return self.so.run_mark(self.m, 0), self.so.run_mark(self.m, 1)


def machine(p):
    return fast_multi.Machine(p.doc, p.words, p.data)


def stops(p, r, seen):
    """the things that the engine refuses, each put in a program on purpose"""
    N = fast_multi.NUMBER
    for what in STOPS:
        m = machine(p)
        W, L = p.doc['W'], p.doc['L']
        rows = [(f, i) for f, q in enumerate(m.programs) for i in np.flatnonzero(q[:, 1] == N['LST'])]
        if not rows:
            return
        f, i = r.choice(rows)
        q = m.programs[f]
        alone = (q[:, 1] != N['LST']) | (q[:, 7] // W != q[i, 7] // W) | (np.arange(len(q)) == i)      # the other writes of its core use the registers changed here too: one of them could stop first
        if what.startswith('an address'):
            q[i, 7] = q[i, 7] // W * W + W - 1                      # the last word of the memory of its core, as the base
            core = {v: n for n, v in m.memory_at.items()}[int(q[i, 7]) // W * W]
            m.V[int(q[i, 2])] = 1
            q = q[alone & ((q[:, 6] != q[i, 2]) | np.isin(q[:, 1], (N['LST'], N['XSEND'])))]     # and nobody writes the register of the address any more
            m.programs[f], want = q, f'FPGA {f} core .*: outside the memory, {W}$'
        elif what.startswith('a write'):
            core = {v: n for n, v in m.memory_at.items()}[int(q[i, 7]) // W * W]
            taken = {k for x in p.doc['memorie'].values() if (x['fpga'], x['core']) == core for k in range(x['base'], x['base'] + x['parole_per_voce'] * x['profondita'])}
            free = [k for k in range(1, W) if k not in taken]
            if not free:
                continue
            place, word = q[i, 4], r.choice(free)                   # the condition of the write is the address too: it is always 1
            q[i, 2], q[i, 7], m.V[int(place)] = place, q[i, 7] // W * W + word - 1, 1
            m.programs[f], want = q[alone & ((q[:, 6] != place) | np.isin(q[:, 1], (N['LST'], N['XSEND'])))], f'FPGA {f} core .*: writes a word of no memory, {word}$'
        else:
            first = export.STRIDE * 0 + min((m.at(*at, 0) for at in m.memory_at if m.at(*at, 0) <= q[i, 2]), key=lambda b: q[i, 2] - b)
            size = fast_multi.NORMAL
            busy = {int(x[0]) for x in q if first <= max(x[2], 0 if x[2] >= 0 else x[6]) < first + size}
            changed = min((int(x[0]) for x in q if x[6] == q[i, 2] and x[0] >= q[i, 0]), default=1 << 30)       # from here on the register of the address holds another one
            free = [t for t in range(int(q[i, 0]) + 1, min(changed + 1, int(q[i, 0]) + L)) if t not in busy]
            if not free:
                continue
            row = np.array([[free[0], N['LLD'], q[i, 2], -1, -1, -1, first + size - 1, q[i, 7], 0]], q.dtype)
            q = np.concatenate([q, row])
            m.programs[f], want = np.ascontiguousarray(q[np.argsort(q[:, 0], kind='stable')]), f'FPGA {f} core .* cycle {free[0]}: reads a word with a write on its way'
        e = Engine(m, 1)
        try:
            for _k in range(3):
                e.vcycle(dict.fromkeys(p.doc['ingressi'], 0))
        except Stopped as x:
            if not re.search(want, str(x)):
                raise multi.Different(f'{what}: it stopped with "{x}"') from None
            seen[what] += 1
        else:
            raise multi.Different(f'{what}: the engine went on')
        finally:
            e.close()


def case(seed):
    r, seen = random.Random(f'run_v4 {seed}'), collections.Counter()
    f, F = circuits.circuit(seed), r.choice([1, 2, 3, 4, 6, 8, 8])
    start, dead, threads, made = r.getstate(), r.random() < .7, r.choice([1, 2, 4]), []
    for with_lane in (False, True):
        r.setstate(start)
        try:
            made.append(C.compile_chip(f, F, multi.options(r, with_lane), keep_dead_state=dead))
        except C.CompileError as e:
            seen[f'refused: {re.sub("[0-9]+", "#", str(e))[:60]}'] += 1
    if any(p.doc['isa'] > 100 for p in made):
        return seen
    chips = []
    for p in made:
        with_lane = p.doc['isa'] == 5
        e = Engine(machine(p), threads)
        multi.compare(f, p, seed, e, (1,) * 8)                      # against the interpreter of the chip, from its first values
        m, x = machine(p), {n: r.getrandbits(v['w']) for n, v in p.doc['registri'].items()}
        for k in range(8):                                          # again, from the same memories and other registers, against the slow machine
            e.vcycle(v := {n: circuits.biased(random.Random(f'{seed} {k} {n}'), w['w']) for n, w in p.doc['ingressi'].items()})
            if k == 0:
                m.M[:] = 0
                for n, w in p.doc['memorie'].items():
                    a = m.memory_at[w['fpga'], w['core']] + w['base']
                    m.M[a:a + w['parole_per_voce'] * w['profondita']] = [y >> 16 * j & 0xFFFF for y in e.state()[n] for j in range(w['parole_per_voce'])]
                e.put(x)
                for n, y in x.items():
                    m.set_register(n, y)
                continue
            m.vcycle(v)
            same(f'cycle {k} from random registers', e.state(), {**m.registers(), **m.memories()})
        e.close()
        seen['programs'] += 1
        seen[f'{F} FPGAs, {"with" if with_lane else "without"} the lane'] += 1
        seen['instructions in the lane'] += sum(map(len, m.programs)) - sum(1 for q in p.words.values() for w in q if fast_multi.paths.ISA.decodifica(fast_multi.paths.TABLE4, w)[0] != 'NOP') if with_lane else 0
        stops(p, r, seen)
        if set(p.doc['registri']) == set(made[0].doc['registri']):
            chips.append(Engine(machine(p), threads))
    if len(chips) == 2:
        for k in range(8):
            v = {n: circuits.biased(random.Random(f'{seed} {k} {n}'), w['w']) for n, w in made[0].doc['ingressi'].items()}
            for e in chips:
                e.vcycle(v)
            same(f'cycle {k}: marks with the lane and without', chips[1].marks(), chips[0].marks())
        now = dict(chips[0].state())
        registers = {n: now[n] for n in made[0].doc['registri']}
        if registers:
            n = r.choice(sorted(registers))
            before = chips[0].marks()[0]
            chips[0].put(dict(registers, **{n: registers[n] ^ 1 << r.randrange(made[0].doc['registri'][n]['w'])}))
            if chips[0].marks()[0] == before:
                raise multi.Different('a flipped bit does not change the mark')
        seen['the same marks with and without the lane'] += 1
    for e in chips:
        e.close()
    return seen


def one(seed):
    try:
        return seed, case(seed), None
    except Exception as e:                                          # noqa: BLE001  (which circuit it was matters more)
        return seed, {}, f'{type(e).__name__}: {str(e)[:500]}'


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--count', type=int, default=300)
    a.add_argument('--from', type=int, default=0, dest='first')
    a.add_argument('--processes', type=int, default=4)
    x = a.parse_args()
    build()
    seen, wrong = collections.Counter(), 0
    with cf.ProcessPoolExecutor(x.processes, mp_context=multiprocessing.get_context('spawn')) as pool:
        for seed, s, error in pool.map(one, range(x.first, x.first + x.count)):
            seen.update(s)
            if error:
                wrong += 1
                print(f'circuit {seed}: {error}', flush=True)
    for n, k in sorted(seen.items()):
        print(f'{k:8d}  {n}')
    missing = [n for n, k in NEEDS.items() if seen[n] < min(k, max(1, k * x.count // 300))]      # a trial with a few circuits asks for less
    print(f'{x.count} circuits, {wrong} wrong' + (f'; too few times: {missing}' if missing else ''))
    return 1 if wrong or missing else 0


if __name__ == '__main__':
    sys.exit(main())
