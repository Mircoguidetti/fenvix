#!/usr/bin/env python3
"""T5 of docs/rtl-fpga/lane-circuit/PIANO.md §5: the whole CL with the lane, reached only from the ports of the F2 shell (OCL, PCIS, PCIM): the programs are
loaded and read through the bridge, and the FPGAs exchange their words through `exchange_shell`.

    cl5.py [--count 40] [--from 0] [--processes 2]                       rc 1 if a case fails

The bench is that of `cl-v4-exchange` (`bench/cl_cores.py`), with one file changed: `fnx4_sizes.vh` says LANE 1, as a synthesis would. So Lf = Sc = 4."""
import argparse
import collections
import ctypes
import multiprocessing
import os
import random
import re
import sys
import time
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..'))
sys.dont_write_bytecode = True
BUILD = os.environ.setdefault('XCL_BUILD', '/tmp/lane-cl')
SIZES = os.path.join(BUILD, 'sizes')
os.makedirs(SIZES, exist_ok=True)
with open(os.path.join(LAB, 'core-v4-shell', 'rtl', 'fnx4_sizes.vh'), encoding='utf-8') as _f:
    _text, _n = re.subn(r'^`define FNX4_LANE 0$', '`define FNX4_LANE 1', _f.read(), flags=re.M)
assert _n == 1, 'fnx4_sizes.vh does not say FNX4_LANE 0'
_part = os.path.join(SIZES, f'fnx4_sizes.vh.{os.getpid()}')
with open(_part, 'w', encoding='utf-8') as _f:
    _f.write(_text)
os.replace(_part, os.path.join(SIZES, 'fnx4_sizes.vh'))
os.environ['XCL_RTL'] = SIZES
sys.path[:0] = [os.path.join(LAB, 'cl-v4-exchange', 'bench')]
import cl_cores  # noqa: E402  (first: it says where everything is built)
sys.path[:0] = [HERE]
import prove5 as P  # noqa: E402

real, C4, loader5, rtl5, V5 = cl_cores.real_cores, P.C4, P.loader5, P.rtl5, P.V5
CONF = [dict(NX=4, NY=3, L=5, Lf=4, Sc=4, DP=3, DT=2), dict(NX=3, NY=2, L=14, Lf=4, Sc=4, DP=3, DT=2)]        # DP and DT are those of the CL
OF_THE_LANE = ('HR', 'LANE', 'LF', 'SC', 'LPC')                        # the top takes them from fnx4_sizes.vh, or has them already
_library = cl_cores.library
real.library = lambda conf, W, lim: _library(conf, W, {k: v for k, v in lim.items() if k not in OF_THE_LANE})


class Machine(rtl5.Lane, real.Machine):
    def confronta_n1(self):
        """registers and memories of the cores, then the registers of the lane, through the host port"""
        p = self.p
        base, cores, lanes = p.NX * p.NY, p.core, getattr(p, 'corsie', {})
        p.core = {k: x for k, x in cores.items() if k[1] != base}
        try:
            super().confronta_n1()
        finally:
            p.core = cores
        n = P.K.RC
        for f in lanes:
            got = (ctypes.c_uint64 * n)()
            self._bene(self.v.v_read_many(self.b, f, (ctypes.c_uint32 * n)(*[C4.a_core(base, C4.SP_REG, r) for r in range(n)]), got, n))
            for r in range(n):
                if got[r] != self._reg(f, base, r):
                    raise real.Difference(f'different state, FPGA {f} lane, register {r}: machine {got[r]}, model {self._reg(f, base, r)}')


def machine(program, conf, seed):
    car = loader5.lane(program, P.sizes(conf))
    r = random.Random(f'cl5 {seed}')
    return Machine(car, seed, conf, real.random_times(r), r.choice([9, 9, 10]), r.choice([5, 100, 800]), r.choice([0, 0, 500]), 0)


def programs_read_back(m):
    """the program of the lane, its lengths and its table, as the bridge gives them back"""
    base = m.p.NX * m.p.NY
    for f, lane in m.car.lanes.items():
        a = [(C4.a_core(base, 2, loader5.a_program(s, i, h)), w >> 64 * h & (1 << 64) - 1) for s, x in enumerate(lane['posti']) for i, w in enumerate(x) for h in (0, 1)]
        a += [(C4.a_core(base, 3, 32 + s), len(x)) for s, x in enumerate(lane['posti'])] + list(zip((C4.a_core(base, 3, i) for i in range(32)), lane['tabella']))
        got = (ctypes.c_uint64 * len(a))()
        m._bene(m.v.v_read_many(m.b, f, (ctypes.c_uint32 * len(a))(*[x for x, _w in a]), got, len(a)))
        wrong = [hex(x) for (x, w), g in zip(a, got) if w != g]
        assert not wrong, f'FPGA {f}: the program of the lane read back is different at {wrong[:4]}'


def case(seed):
    """one in four a dense program on one FPGA, one in four an isa 4 one, the others circuits on 1 to 3 FPGAs; one in three with a crash of the host and a new load"""
    r, conf = random.Random(f'cl {seed}'), CONF[seed // 4 % 2]
    if seed % 4 == 1:
        doc, ist, _n = P.dense5.generate(seed, **P.shape(conf))
        program = V5.Programma(doc, *ist)
    elif seed % 4 == 3:
        program = P.plain(seed, conf, F=2)
    else:
        try:
            doc, ist = P.G.compila(P.G.Circuito(seed), seed, **P.shape(conf))
        except P.G.NonSta:
            return dict(skipped=1)
        program = V5.Programma(doc, *ist)
    m = machine(program, conf, seed)
    programs_read_back(m)
    P.P4.corse(m, r, seed, 3)
    if seed % 3 == 0:
        m.azzera(r.randrange(2000))
        P.P4.corse(m, r, seed, 2)
    m.confronta_n1()
    return dict(programs=1, crashes=int(seed % 3 == 0), with_the_lane=int(bool(m.car.lanes)), FPGAs=m.p.F, **m.conti)


def _one(seed):
    try:
        return seed, case(seed), None
    except Exception as e:
        return seed, {}, f'{type(e).__name__}: {str(e)[:300]}\n{traceback.format_exc()[-600:]}'


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--count', type=int, default=40)
    a.add_argument('--from', type=int, default=0, dest='first')
    a.add_argument('--processes', type=int, default=2)
    a = a.parse_args()
    t0, seen, wrong = time.time(), collections.Counter(), 0
    with multiprocessing.get_context('fork').Pool(a.processes) as pool:
        for seed, s, error in pool.imap_unordered(_one, range(a.first, a.first + a.count)):
            seen.update(s)
            if error:
                wrong += 1
                print(f'WRONG seed {seed}: {error}', flush=True)
    print(', '.join(f'{k} {v}' for k, v in seen.items()))
    print(f'{a.count} cases, {wrong} wrong; {time.time() - t0:.0f} s')
    sys.exit(bool(wrong))


if __name__ == '__main__':
    main()
