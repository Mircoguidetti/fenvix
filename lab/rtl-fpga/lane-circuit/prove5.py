#!/usr/bin/env python3
"""Proofs of the machine with the lane in Verilator (docs/rtl-fpga/lane-circuit/PIANO.md §5): every write of cores and lane, every arrival and every lot against the
C++ model at every cycle; and the C++ model against the interpreter of the contract (`corsia-v4/modello_v5.py`), registers of the lane included.

    prove5.py [--quick] [--processes 4] [--json FILE] [proof ...]          rc 1 if a case fails
Every case is (function, arguments) and gives back its counts. The functions of the runs are those of `core-v4/prove4.py`."""
import argparse
import collections
import json
import multiprocessing
import os
import random
import subprocess
import sys
import tempfile
import time
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
sys.path[:0] = [HERE, os.path.join(HERE, '..', 'corsia-v4'), os.path.join(HERE, '..', 'core-v4')]
import rtl5  # noqa: E402  (first: it teaches the lane to the model)
import dense5  # noqa: E402
import genera_v5 as G  # noqa: E402
import loader5  # noqa: E402
import prove4 as P4  # noqa: E402
import prove_v5 as PV  # noqa: E402

V5, K, C4 = loader5.V5, loader5.K, loader5.C4
# shapes built: more registers on the crossing, a longer latency, few cores, cores that do not fill groups of 4 and clusters of 24, many registers in the machine
CONF = [dict(NX=4, NY=3, L=5, Lf=4, Sc=4, DP=3, DT=2, XF=256), dict(NX=3, NY=2, L=14, Lf=4, Sc=4, DP=2), dict(NX=5, NY=1, L=8, Lf=6, Sc=7, DP=3, DT=2),
        dict(NX=1, NY=1, L=5, Lf=4, Sc=5, DP=1, LPC=1024), dict(NX=9, NY=3, L=6, Lf=5, Sc=4, DP=12, DT=3)]
WIDE = dict(NX=10, NY=5, L=5, Lf=4, Sc=4, DP=3, DT=2, XF=256)     # 50 cores: three clusters
CHECK = True                                                    # `faults5.py` turns it off: the programs are always the same


def sizes(conf):
    return dict({k: v for k, v in conf.items() if k in C4.LIMITI or k == 'LPC'}, LF=conf['Lf'], SC=conf['Sc'])


def words_of(conf):
    """words of program of a slot of the lane"""
    return conf.get('LPC', loader5.SIZES['LPC'])


def machine(program, conf, seed, runs=2, **par):
    """the program in the circuit; before, a few Vcycles of the C++ model against the interpreter: outputs and every register"""
    if not isinstance(program, tuple):
        program.doc['Pc'] = words_of(conf)                      # of the machine (K1); the loader looks at the words that the program has
    car = loader5.lane(program, sizes(conf))
    if CHECK:
        a = P4.MV.Macchina(P4.MV.Programma(*program), seed) if isinstance(program, tuple) else V5.Macchina(car.p, seed)
        b, inputs = rtl5.Model(car, seed), P4.ingressi(a, seed)
        said = lambda m: {k: x for k, x in m.corsa(runs, inputs).items() if x}      # only one of the two says that a Vcycle has no outputs
        assert said(a) == said(b), 'the C++ model gives other outputs than the interpreter'
        for f, g in enumerate(a.fpga):
            for c in g.V:
                assert list(g.V[c]) == list(b.fpga[f].V[c]) and list(g.C[c]) == list(b.fpga[f].C[c]), f'FPGA {f} core {c}: C++ model and interpreter differ'
    return rtl5.Machine(car, seed, DP=conf['DP'], **par)


def done(m, **more):
    return dict(programs=1, **more, **m.conti)


def shape(conf):
    return {k: conf[k] for k in ('NX', 'NY', 'L', 'Lf', 'Sc')}


# ---------------------------------------------------------------------------------------------------- proofs
def case_random(seed, conf, rounds=5):
    """T1: a circuit of `genera_v5.py`, 1 to 3 FPGAs, some without the lane, on a transport that delays and stops at random"""
    r = random.Random(f'random5 {seed}')
    try:
        doc, ist = G.compila(G.Circuito(seed), seed, **shape(conf))
    except G.NonSta:
        return dict(skipped=1)
    m = machine(V5.Programma(doc, *ist), conf, seed, **P4.trasporto(r))
    P4.corse(m, r, seed, rounds)
    q = doc['statistiche']
    return done(m, in_lane=q['corsia'], to_lane=q['verso'], from_lane=q['dalla'], xsend=q['xsend_corsia'], carries=q['riporti_corsia'],
                without=doc['F'] - q['corsie'])


def case_dense(seed, conf, rounds=4):
    """T2: 8 slots and 8 ports busy"""
    r = random.Random(f'dense {seed}')
    doc, ist, n = dense5.generate(seed, **shape(conf), full=r.choice([1, 1, .9, .6]))
    m = machine(V5.Programma(doc, *ist), conf, seed, **P4.trasporto(r))
    P4.corse(m, r, seed, rounds)
    return done(m, in_lane=sum(v for k, v in n.items() if k.isupper()), to_lane=n['to the lane'], from_lane=n['from the lane'], xsend=n['XSEND'],
                just_arrived=n['just arrived'])


def case_one_at_a_time(conf):
    """every core sends to every port and every slot sends to every core, one message at a time: a wire that is missing or swapped shows alone. No other proof
    says that each of the paths has been used"""
    n, L, Lf, Sc = conf['NX'] * conf['NY'], conf['L'], conf['Lf'], conf['Sc']
    core = {c: [(8 * c + j, 'SEND', dict(core=n, rd=256 * j + (c + 7 * j) % 256, a=j)) for j in range(8)] for c in range(n)}
    t0 = 8 * n + L + Sc + 1
    slots = {s: [(t0 + 8 * c + s, 'SEND', dict(core=c, rd=1792 + (c * 8 + s) % 256, a=256 * s + 255)) for c in range(n)] for s in range(8)}
    doc, ist, data = PV.a_mano(core, slots, t0 + 8 * n + Lf + Sc + 2, conf['NX'], conf['NY'], L=L, Lf=Lf, Sc=Sc, W=64, Cp=64,
                               init=[(256 * s + 255, 40000 + s) for s in range(8)], core_init={c: [[j, 1000 * c + j + 1] for j in range(8)] for c in range(n)})
    m = machine((V5.Programma(doc, ist, data)), conf, 1)
    m.corsa(3)
    m.confronta_n1()
    return done(m, to_lane=8 * n, from_lane=8 * n)


def case_reload(seed, conf):
    """T4: a load in the middle of the runs, and one after a reset in the middle of a run, bring back the first state"""
    r = random.Random(f'reload {seed}')
    doc, ist, _n = dense5.generate(seed, **shape(conf), cycles=60)
    m = machine(V5.Programma(doc, *ist), conf, seed, **P4.trasporto(r))
    first = m.corsa(4)
    m.ricarica()
    assert m.corsa(4) == first, 'after a load the outputs are different'
    m.azzera(r.randrange(3 * m.p.vcpl))
    assert m.corsa(4) == first, 'after a reset in the middle of a run and a load the outputs are different'
    m.svuota()
    m.confronta_n1()
    return done(m)


def plain(seed, conf, F=1):
    return P4.denso4.genera(seed, F=F, NX=conf['NX'], NY=conf['NY'], L=conf['L'])[:2]


def case_after_a_lane(seed, conf, reset):
    """T4: a program with the lane and then an isa 4 one in the same machine: the lane must not go on with the old program. The machine is that of the new
    program; the old one is written in it first, straight on the host port, and makes a run without comparison"""
    doc, ist, _n = dense5.generate(seed, **shape(conf), cycles=60, xsend=False)
    old = loader5.lane(V5.Programma(doc, *ist), sizes(conf))
    m = machine(plain(seed, conf), conf, seed)
    m.scrivi_host(0, old.scritture(0))
    m.solo_rtl(2)
    lengths = [C4.a_core(conf['NX'] * conf['NY'], 3, loader5.CTL_LENGTH + s) for s in range(8)]
    assert all(m.leggi_host(0, a) for a in lengths), 'the old program is not there'
    if reset:
        m.azzera(m.p.vcpl // 2)                                 # and then a whole load, like the other branch
        assert m.leggi_host(0, C4.a_macchina(0, C4.M_ERRORI)) == 0
    else:
        m.ricarica()
    assert not any(m.leggi_host(0, a) for a in lengths), 'the program of before is still in the lane'
    errors = m.leggi_host(0, C4.a_macchina(0, C4.M_ERRORI))
    m.scrivi_host(0, [(C4.a_macchina(0, C4.M_ERRORI), 0xFF)])
    assert errors == 0, f'errors {errors:#x} of the run before'
    m.corsa(5, P4.ingressi(m, seed))
    m.svuota()
    m.confronta_n1()
    return done(m)


def case_reset_stops_the_lane(conf):
    """T4: after a reset the eight lengths are 0: a machine loaded only by `carica4.py`, which knows no lane, works after a reset"""
    doc, ist, _n = dense5.generate(5, **shape(conf), cycles=60)
    m = machine(V5.Programma(doc, *ist), conf, 5)
    lengths = [C4.a_core(conf['NX'] * conf['NY'], 3, loader5.CTL_LENGTH + s) for s in range(8)]
    assert all(m.leggi_host(0, a) for a in lengths)
    m._bene(m.so.b4_azzera(m.b, 30))
    assert not any(m.leggi_host(0, a) for a in lengths), 'the lane keeps its program after a reset'
    return done(m)


def case_same_cycles(seed, conf):
    """an isa 4 program takes the same cycles in the machine with the lane and in the one without, when the shortest pause is the same"""
    doc, istr = plain(seed, conf, F=2)
    r = random.Random(f'same {seed}')
    par, out = P4.trasporto(r), []
    lim = {k: v for k, v in conf.items() if k in C4.LIMITI}
    for m in (machine((doc, istr), conf, seed, **par), P4.rtl4.Macchina(P4.carica4.Caricatore(doc, istr, dict(lim, HR=1)), seed, DP=conf['DP'], **par)):
        m.scrivi_ingressi_fermi(P4.ingressi(m, seed)(0))
        m.corsa(12)
        m.svuota()
        out.append(m.conti)
    assert out[0] == out[1], f'with the lane {out[0]}, without {out[1]}'
    return done(m)


def case_host(seed, conf):
    """T4: the whole lane read back through the port, half words of the program too; register 21; commands with the engine running do nothing"""
    doc, ist, _n = dense5.generate(seed, **shape(conf), cycles=60)
    m = machine(V5.Programma(doc, *ist), conf, seed)
    base, r = conf['NX'] * conf['NY'], random.Random(f'host {seed}')
    at = lambda space, off: C4.a_core(base, space, off)
    lane = m.car.lanes[0]
    assert m.leggi_host(0, C4.a_macchina(0, 21)) == conf['Lf'] | conf['Sc'] << 8 | words_of(conf) << 16

    def programs():
        for s, words in enumerate(lane['posti']):
            got = [m.leggi_host(0, at(2, loader5.a_program(s, i, 0))) | m.leggi_host(0, at(2, loader5.a_program(s, i, 1))) << 64 for i in range(len(words))]
            assert got == words, f'slot {s}: the program read back is different'
            assert m.leggi_host(0, at(3, 32 + s)) == len(words)
        assert [m.leggi_host(0, at(3, i)) for i in range(32)] == lane['tabella']
    programs()
    m.corsa(3)
    m.errori_ammessi(True)
    when = 6
    for space, off, d in ((0, r.randrange(4096), 0x1ABCD), (2, 0, 0), (2, 1, 0), (3, 3, 0x1234), (3, 32 + r.randrange(8), 1)):
        m.comando(0, when, 1, at(space, off), d)
        when += r.randint(1, 3)
    read = m.comando(0, when, 0, at(0, 4000))
    m.corsa(6 + when // m.p.vcpl)
    assert m.letto(read) is not None
    assert m.leggi_host(0, C4.a_macchina(0, C4.M_ERRORI)) == 1, 'a forbidden command does not light bit 0'
    m.scrivi_host(0, [(C4.a_macchina(0, C4.M_ERRORI), 1)])
    m.errori_ammessi(False)
    programs()
    m.confronta_n1()
    m._scrivi_reg(0, base, 18, 0x1FFFF)                         # an address of the machine that has the number of the lane where a core would have its own
    assert m.leggi_host(0, C4.a_macchina(0, 18) | base << 20) == m.leggi_host(0, C4.a_macchina(0, 18))
    for off in (65536, 65537, 131072):                          # places that are not there
        assert m.leggi_host(0, at(2, off)) == 0, off
    assert m.leggi_host(0, at(3, 40)) == 0 and m.leggi_host(0, at(1, 0)) == 0
    for x in range(0, 4096, 5):                                 # value and carry of every bank, deposited by the host
        m._scrivi_reg(0, base, x, r.getrandbits(17))
    m.confronta_n1()
    for x in range(4096):                                       # every register set, so that none answers 0 for a place that is not there
        m._scrivi_reg(0, base, x, 0x1FFFF)
    for off in (4096, 4096 + 0xFFF, 8192 + 77, 65536, 262143):
        assert m.leggi_host(0, at(0, off)) == 0, off
    end = [at(2, loader5.a_program(3, words_of(conf) - 1, h)) for h in (0, 1)]
    m.scrivi_host(0, [(end[0], 0x0123456789ABCDEF), (end[1], 0xA5)])
    assert (m.leggi_host(0, end[0]), m.leggi_host(0, end[1])) == (0x0123456789ABCDEF, 0xA5)
    return done(m)


def case_first_read(conf, half):
    """T4: the host reads the lane as soon as the engine says that it is stopped, when the first instruction of the next period is already in the heads: here the
    eight of them read the register 0xF0 of eight banks, and the host 0x0F. Nothing leaves the FPGA, so the bench has nothing to wait for before the read"""
    L, Sc = conf['L'], conf['Sc']
    slots = {s: [(0, 'ADD', dict(rd=256 * (8 + s) + 9, a=256 * (s + 8 * half) + 0xF0, b=256 * (s + 8 * half) + 0xF0))] for s in range(8)}
    init = [(256 * b + x, 4096 * b + x) for b in range(16) for x in (0x0F, 0xF0, 0xFF)]
    doc, ist, data = PV.a_mano({}, slots, L + Sc + 9, conf['NX'], conf['NY'], L=L, Lf=conf['Lf'], Sc=Sc, W=64, Cp=64, init=init)
    m = machine(V5.Programma(doc, ist, data), conf, 1)
    for k in range(64):                                         # half of the runs end on a cycle in which the bench looks at the machine first
        b = 8 * half + k % 8
        m.corsa(1 + k // 8 % 2)
        got = m.leggi_host(0, C4.a_core(conf['NX'] * conf['NY'], 0, 256 * b + 0x0F))
        assert got == 4096 * b + 0x0F, f'the first read after the end: register {256 * b + 0x0F} is {got:#x}'
    return done(m)


def case_pictures(seed, conf):
    """T4: deposit by name, picture and restore, with states that live in the lane"""
    doc, ist = G.compila(G.Circuito(seed), seed, **shape(conf), quota=0.8, F=2, corsie={0, 1})
    m = machine(V5.Programma(doc, *ist), conf, seed)
    inputs = P4.ingressi(m, seed)
    m.corsa(3, inputs)
    m.svuota()
    picture = m.fotografia()
    after = m.corsa(4, inputs)
    m.svuota()
    m.ripristina(picture)
    assert m.fotografia() == picture and m.corsa(4, inputs) == after, 'after the restore the run is different'
    m.svuota()
    m.confronta_n1()
    return done(m, in_lane_states=doc['statistiche']['stato_corsia'])


def case_limits(conf, which):
    """long programs: 4,096 words in a slot; a NOP of many cycles that crosses its two halves; a slot with one word; a program that lasts the whole period"""
    n, L, Lf, Sc = conf['NX'] * conf['NY'], conf['L'], conf['Lf'], conf['Sc']
    send = {0: [(0, 'SEND', dict(core=n, rd=5, a=0))]}
    if which == 'words':
        slots = {0: [(t, 'ADD', dict(rd=2048 + t % 200, a=2048 + 210, b=2048 + (t - Lf) % 200 if t >= 200 + Lf else 2048 + 211)) for t in range(4096)],
                 7: [(4095, 'SET', dict(rd=3840, v=7))]}
        vcpl, init = 4096 + Lf, [(2048 + 210, 3), (2048 + 211, 9)]
    elif which == 'nops':                                       # the count has 16 bits in two fields of 8
        slots = {s: [(t, 'SET', dict(rd=256 * (8 + s) + i, v=1000 * s + i)) for i, t in enumerate((0, 1, 3, 3 + 255 + s, 3 + 255 + 256 + 2 * s, 5000 + s, 20000 + 300 * s))]
                 for s in range(8)}
        vcpl, init = 25000, []
    else:                                                       # `short`: the period is as long as the crossing allows, and programs of one word start it
        slots = {s: [(0, 'SET', dict(rd=256 * (8 + s), v=s))] for s in range(8)}
        vcpl, init = L + Sc + 1, []
    doc, ist, data = PV.a_mano(send, slots, vcpl, conf['NX'], conf['NY'], L=L, Lf=Lf, Sc=Sc, W=64, Cp=64, init=init, core_init={0: [[0, 77]]})
    m = machine(V5.Programma(doc, ist, data), conf, 1)
    for k in (1, 3, 40 if which == 'short' else 2):
        m.corsa(k)
    assert m.conti['pause'] == 0, 'a pause in a program that waits for nothing'
    m.confronta_n1()
    return done(m)


def case_errors(conf, which, pair=(0, 5), port=6):
    """each error lights its bit, and no other: a wrong program is written on purpose. `pair`: the two slots of a double message; `port`: of the lane"""
    n, L, Lf, Sc = conf['NX'] * conf['NY'], conf['L'], conf['Lf'], conf['Sc']
    doc, ist, data = PV.a_mano({}, {}, 60 + L + Sc, conf['NX'], conf['NY'], L=L, Lf=Lf, Sc=Sc, W=64, Cp=64)
    m = machine(V5.Programma(doc, ist, data), conf, 1)
    xf, base = m.car.lim['XF'], n
    core, slots, more, bit, vcpl = {}, {}, [], 3, m.p.vcpl
    if which == 'port':                                         # two cores of the same group of four, on the same port in the same cycle
        core = {c: [(3, 'SEND', dict(core=n, rd=256 * port + c, a=0))] for c in (0, 1)}
    elif which == 'port, two groups':
        core = {c: [(3, 'SEND', dict(core=n, rd=256 * 6 + c, a=0))] for c in (0, 4)}
    elif which == 'port, two clusters':
        core = {c: [(3, 'SEND', dict(core=n, rd=256 * 6 + c, a=0))] for c in (0, 24)}
    elif which == 'core':                                       # two slots to the same core
        slots = {s: [(3, 'SEND', dict(core=(pair[1] * (pair[1] - 1) // 2 + pair[0]) % n, rd=2000 + s, a=0))] for s in pair}
    elif which == 'torus and lane':                             # core 0 to core 1 in one hop, and the lane in the same cycle
        first = max(0, Lf + Sc - L - 1)
        core, slots = {0: [(first, 'SEND', dict(core=1, rd=1800, a=0))]}, {4: [(first + L + 1 - Lf - Sc, 'SEND', dict(core=1, rd=1900, a=0))]}
    elif which == 'two XSENDs':
        slots = {s: [(3, 'XSEND', dict(slot=s, a=0))] for s in pair}
    elif which == 'empty':                                      # more words than cycles
        slots, bit, vcpl = {6: [(t, 'SET', dict(rd=3700, v=1)) for t in range(40)]}, 4, 30
    elif which == 'long':                                       # the period ends in the middle of a NOP
        slots, bit, vcpl = {1: [(0, 'SET', dict(rd=2400, v=1)), (40, 'SET', dict(rd=2401, v=1))]}, 4, 30
    elif which == 'full':
        slots, bit, vcpl = {3: [(t, 'XSEND', dict(slot=0, a=0)) for t in range(xf + 1)]}, 5, xf + 30
    elif which == 'dry':
        bit = 6
        more = [(C4.a_macchina(2, k), w) for k, w in enumerate(m.car.parole_raccolta((0, 0, 0, False, [(base, True, 0)])))] + [(C4.a_macchina(0, C4.M_NRACCOLTA), 1)]
    for c, x in core.items():
        w = PV.parole(x, False)
        more += [(C4.a_core(c, 2, i), y) for i, y in enumerate(w)] + [(C4.a_core(c, 3, 32), len(w))]
    for s, x in slots.items():
        w = PV.parole(x, True)
        more += [(C4.a_core(base, 2, loader5.a_program(s, i, h)), y >> 64 * h & (1 << 64) - 1) for i, y in enumerate(w) for h in (0, 1)]
        more += [(C4.a_core(base, 3, 32 + s), len(w))]
    m.scrivi_host(0, more + [(C4.a_macchina(0, C4.M_VCPL), vcpl)])
    m.errori_ammessi(True)
    m.solo_rtl(1)
    e = m.leggi_host(0, C4.a_macchina(0, C4.M_ERRORI))
    assert e == 1 << bit, f'{which}: errors {e:#x}, expected bit {bit}'
    return done(m)


def case_refused(conf):
    """a program made for other sizes is refused before it is loaded, and one that fits is not"""
    doc, ist, _n = dense5.generate(1, **shape(conf), cycles=60)
    p = V5.Programma(doc, *ist)
    m = machine(p, conf, 1)
    longest = max(len(x) for x in m.car.lanes[0]['posti'])
    good = lambda a: m.leggi_host(0, a)
    reg = good(C4.a_macchina(0, 21))
    m.car.controlla_misure(good)

    def refused(car, read):
        try:
            car.controlla_misure(read)
        except (C4.NonAdatto, V5.Errore):
            return True
        return False
    other = lambda v: lambda a: v if a == C4.a_macchina(0, 21) else good(a)
    for v in (0, reg + 1, reg - 1, reg + 256, reg - 256, reg & 0xFFFF | longest - 1 << 16):
        assert refused(m.car, other(v)), f'accepted register 21 = {v:#x}'
    four = loader5.lane(plain(1, conf), sizes(conf))
    four.controlla_misure(good)
    assert refused(four, other(0)), 'an isa 4 program made for a machine with the lane goes in one without'
    without = P4.carica4.Caricatore(*plain(1, conf), {k: v for k, v in conf.items() if k in C4.LIMITI})
    assert rtl5.rtl4.Macchina(without, DP=conf['DP']).leggi_host(0, C4.a_macchina(0, 21)) == 0, 'register 21 of a machine without the lane'
    try:
        loader5.lane(p, dict(sizes(conf), SC=conf['Sc'] + 1))
        raise AssertionError('accepted a program for another crossing')
    except C4.NonAdatto:
        pass
    return done(m)


def _bench(top, sources, **par):
    """a bench of `bench/`, with modules of the circuit and no machine around them -> what it saw"""
    def path(x):
        near = os.path.join(rtl5.rtl4.RTL, x)                       # a planted fault is there
        return near if os.path.exists(near) else os.path.join(HERE, 'rtl', x)
    with tempfile.TemporaryDirectory(dir=os.environ.get('FNX4_TMP')) as d:
        rtl5.rtl4._esegui(['verilator', '--binary', '-j', '1', '-CFLAGS', '-O0', '-Wno-fatal', '-Wno-lint', '--Mdir', d, *(f'-G{k}={v}' for k, v in par.items()), '--top-module', top,
                           path('fnx4.vlt'), rtl5.rtl4.FUORI[0], *map(path, sources), os.path.join(HERE, 'bench', top + '.sv'), '-o', 'bench'])
        text = subprocess.run([os.path.join(d, 'bench')], capture_output=True, text=True, timeout=600).stdout
    assert ' seen, 0 wrong' in text and 'BENCH WRONG' not in text, text[:300]
    return dict(programs=1, messages=int(text.split(' seen, 0 wrong')[0].split()[-2]))


def case_numbers(NX, Lf, step):
    """column and row of every core that a torus with NX columns can have, up to 2,047: the machines above have few cores. The lane alone"""
    return _bench('numbers_tb', ['fnx5_lane.sv'], NX=NX, LF=Lf, STEP=step)


def case_crossings(NX, NY, Sc):
    """the two crossings of a machine with up to 2,047 cores, with random messages in every cycle"""
    return _bench('crossings_tb', ['fnx5_crossing.sv'], NX=NX, NY=NY, SC=Sc)


def case_core_sends(lane):
    """a core of a machine whose lane has this number: of the SENDs to every number up to 2,047 only that one goes to the lane"""
    return _bench('core_tb', ['fnx4_alu.sv', 'fnx4_core.sv'], LANE=lane)


ERRORS = ('port', 'core', 'torus and lane', 'two XSENDs', 'empty', 'long', 'full', 'dry')


def proofs(f=1.0):
    n = lambda x: max(2, int(x * f))
    each = lambda s: CONF[s % len(CONF)]
    P = collections.OrderedDict()
    P['random'] = [(case_random, (s, each(s))) for s in range(n(1000))]
    P['dense'] = [(case_dense, (s, each(s))) for s in range(n(300))]
    P['wide'] = [(case_dense, (9000 + s, WIDE, 2)) for s in range(n(20))] + [(case_random, (9000 + s, WIDE, 2)) for s in range(n(20))]
    P['one at a time'] = [(case_one_at_a_time, (c,)) for c in (*CONF, WIDE)]
    P['reload'] = [(case_reload, (s, each(s))) for s in range(n(20))]
    P['after a lane'] = [(case_after_a_lane, (s, each(s), bool(s // len(CONF) % 2))) for s in range(max(10, n(20)))]
    P['reset'] = [(case_reset_stops_the_lane, (c,)) for c in CONF]
    P['same cycles'] = [(case_same_cycles, (s, CONF[0])) for s in range(n(20))]
    P['host'] = [(case_host, (s, each(s))) for s in range(max(5, n(15)))]
    P['first read'] = [(case_first_read, (c, h)) for c in CONF for h in (0, 1)]
    P['pictures'] = [(case_pictures, (s, each(s))) for s in range(n(30)) if s % 5 != 3]
    P['limits'] = [(case_limits, (c, w)) for c in (CONF[0], CONF[2]) for w in ('words', 'nops', 'short')]
    P['errors'] = [(case_errors, (c, w)) for c in (CONF[0], CONF[1], CONF[2]) for w in ERRORS] + \
        [(case_errors, (CONF[4], 'port, two groups')), (case_errors, (CONF[4], 'port, two clusters')), (case_errors, (WIDE, 'port, two clusters'))]
    pairs = [(a, b) for b in range(8) for a in range(b)]
    P['errors'] += [(case_errors, (CONF[0], w, x)) for w in ('core', 'two XSENDs') for x in pairs] + [(case_errors, (CONF[0], 'port', pairs[0], x)) for x in range(8)]
    P['refused'] = [(case_refused, (c,)) for c in CONF]
    P['core numbers'] = [(case_numbers, x) for x in ((18, 4, 1), (17, 5, 3), (1, 4, 1), (3, 4, 5), (7, 6, 1), (22, 4, 7), (100, 4, 1), (255, 7, 11))]
    P['many cores'] = [(case_crossings, x) for x in ((18, 17, 4), (18, 17, 7), (23, 89, 4), (255, 2, 5), (7, 1, 6))] + [(case_core_sends, (x,)) for x in (1, 306, 1024, 2047)]
    return P


MAXIMA = ('scambio_max', 'pausa_max')


def _one(x):
    name, f, arg = x
    try:
        return name, arg, f(*arg), None
    except Exception as e:
        return name, arg, None, f'{type(e).__name__}: {e}\n{traceback.format_exc()[-700:]}'


def _build(conf):
    lim = dict(C4.LIMITI, **loader5.SIZES)
    lim.update(sizes(conf))
    rtl5.rtl4.libreria(conf['NX'], conf['NY'], conf['L'], 64, conf['DP'], lim)


def run(which=None, fraction=1.0, processes=4, first_error=False, order=None, part=(1, 1)):
    P = proofs(fraction)
    work = [(n, *x) for n in (order or P) for x in P[n] if not which or n in which][part[0] - 1::part[1]]
    counts, errors = {n: collections.Counter() for n, *_ in work}, []
    with multiprocessing.get_context('fork').Pool(processes) as pool:
        pool.map(_build, [c for c in (WIDE, *CONF[::-1]) if any(c in x[2] for x in work)], chunksize=1)
        for name, arg, r, e in pool.imap_unordered(_one, work):
            counts[name]['cases'] += 1
            if e:
                errors.append((name, arg, e))
                if first_error:
                    pool.terminate()
                    break
                continue
            for k, v in r.items():
                counts[name][k] = max(counts[name][k], v) if k in MAXIMA else counts[name][k] + v
    return counts, errors


def main():
    a = argparse.ArgumentParser()
    a.add_argument('proofs', nargs='*')
    a.add_argument('--quick', action='store_true', help='a tenth of the cases')
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--part', default='1/1', help='I/N: the I-th of N parts of the cases')
    a.add_argument('--json')
    a = a.parse_args()
    t0 = time.time()
    counts, errors = run(a.proofs, .1 if a.quick else 1.0, a.processes, part=tuple(map(int, a.part.split('/'))))
    for n, c in counts.items():
        print(f'{n}: ' + ', '.join(f'{k} {v}' for k, v in c.items()))
    seen = collections.Counter()
    for n, arg, e in errors:                                    # two for each proof are enough to start
        seen[n] += 1
        if seen[n] <= 2:
            print(f'WRONG in {n} {arg}: {e}')
    print(f'{sum(c["cases"] for c in counts.values())} cases, {len(errors)} wrong, {time.time() - t0:.0f} s')
    if a.json:
        with open(a.json, 'w', encoding='utf-8') as f:
            json.dump(dict(counts=counts, wrong=len(errors), seconds=round(time.time() - t0)), f, indent=1)
    sys.exit(bool(errors))


if __name__ == '__main__':
    main()
