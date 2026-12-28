"""The drills: what a program does to one real FPGA among fakes, and what it must see. Each one has the names of the faults it must see (`sees`), what it asks of the
shape (`needs`) and one ingredient (`cut`): without it those faults must not be seen any more.

A drill touches only what a program on the board can touch: registers, the host port, the pages of the rings, time. Names:
  timing_...  needs a moment that the host cannot choose: it goes by attempts;
  bus_...     needs something that only the shell can do (SLVERR on a good address, a channel that stands still): on a real FPGA nobody can ask for it;
  clocks_...  needs a circuit whose cores have a slower clock than the exchange (CROSSING = 1), 4/5 of it, or 1/2 if the name says so: with one clock its faults do nothing.
Half of the runs (those that start from run 65527) read the registers as slowly as a real board: a drill cannot count on two reads close to each other."""
import functools
import hashlib
import json
import os
import random

import numpy as np

import board as B
import family
import shape
from board import HOST, REG
from party import MASK, Broken
from play import U32, Play, Seen

DRILLS = {}


@functools.lru_cache(None)
def Prog(**k):
    p = family.Program(shape.CONF, **k)
    p.how = k                                                          # drills_test.py makes it again, and compares it with the C++ model of the core
    return p



MEASURED = (288, 416, 55, 1, 0, 8, 1)                                  # the memory of the host as phase 3a has measured it on the board (scambio-pcim/bench/memory.h)
QUIET = (50, 150, 0, 1, 0, 8, 0)                                       # an easy memory: the drills that count cycles
C4, Z = B.C4, B.C4
ISA, TAB = B.real_cores.prove4.ISA, B.real_cores.prove4.TAB
FALSE_CLOCK = 3 * (1 << 18)                                            # error 6 comes after 2-3 times 2^18 cycles
SLOW_START = 65527
IMPOSSIBLE = 1 << 50                                                   # an address where there is nothing


def speed(name):
    """the clock of the cores of this drill, or None: the same as that of the exchange"""
    return None if not name.startswith('clocks_') else '1/2' if name.startswith('clocks_half_') else '4/5'


def drill(sees, needs, cut, F=3, long=False, nowhere=False, blind=()):
    """long: many cycles, and not in the crossed runs; nowhere: it gives addresses where there is nothing, and the referee of the bus says so; blind: the places of the real FPGA where the fault changes nothing"""
    def keep(f):
        f.sees, f.needs, f.cut, f.F, f.long, f.nowhere, f.blind = [sees] if isinstance(sees, str) else list(sees), needs, cut, F, long, nowhere, blind
        DRILLS[f.__name__] = f
        return f
    return keep


@functools.lru_cache(None)
def version():
    """of the drills, of the bench, of the circuit (also with slower cores) and of the faults: a saved run says something only about these"""
    sha = B.real_cores.motore4.sha
    ours = [os.path.join(B.HERE, n) for n in ('party.py', 'play.py', 'family.py', 'shape.py', 'drills.py', 'refute.py', 'storm.py')]
    circuit = sorted({*B.sources(None, B.BUILD), *(x for s in B.SPEEDS for x in B.sources(None, B.BUILD, s)), os.path.join(B.real_cores.RTL, 'fnxs_crc.svh')})
    faults = hashlib.sha256(json.dumps([[f, *B.FAULTS[f][1:]] for f in B.HIDDEN]).encode()).hexdigest()[:16]
    return f'{sha(*ours, *B.READ, os.path.join(B.HERE, "board.py"), *B.bench_files()[1], os.path.join(B.patches.EXCHANGE, "bench", "memory.h"))} {sha(*circuit)} {faults}'


def not_lit(e, want):
    """the kind of a wrong error register: somebody has been told something, or nobody has"""
    return 'mute' if want & ~e and not e & ~want else 'stops'


def missed(text):
    """the drill has not got to its moment: this says nothing about the circuit"""
    raise Seen('missed', text)


def expect(good, kind, text):
    if not good:
        raise Seen(kind, text)


class Trial:
    """one time of one drill: the circuit (fault), the place of the real FPGA, the seed of the times, the first run number; cut: without the ingredient; measured: as on the board, with its memory, whatever the drill asks for, and its slow registers"""

    def __init__(self, name, fault=None, real=0, seed=1, run=65527, cut=False, trace=False, measured=False):
        self.measured = measured
        self.trace, self.traces, self.programs = trace, [], []
        self.name, self.fault, self.real, self.seed, self.run, self.cut = name, fault, real, seed, run, cut
        self.run0 = run
        self.r = random.Random(f'{name} {seed} {real} {run}')
        self.b = None

    slow = property(lambda self: (self.measured or self.run0 == SLOW_START) and (bool(DRILLS[self.name].sees) or self.name.startswith('storm')))      # the stimuli of refute.py look at single cycles: never slow

    def play(self, prog, a=9, times=None, **k):
        if self.b:
            self.traces.append(self.b.trace())
            self.b.close()
        assert prog.F == DRILLS[self.name].F, f'{self.name}: a program of {prog.F} FPGAs in a drill of {DRILLS[self.name].F}'
        if prog.how not in self.programs:
            self.programs.append(prog.how)
        self.b = None                                                  # a board that does not even open is a mistake of the drill
        self.b = B.Board(shape.CONF, shape.W, shape.LIM, prog.F, self.real, self.r.getrandbits(40), MEASURED if self.measured else times or B.real_cores.random_times(self.r), a, self.fault, speed(self.name), self.slow)
        self.b.v.b_trace(self.b.b, int(self.trace))
        return Play(self.b, prog, **k)

    def next_run(self):
        self.run = (self.run + 1) & 0xFFFF
        return self.run


def run(name, **k):
    """(None or Seen, trial). A board that cannot go on is a bug of the drill with the right circuit, and a machine that stops with a broken one"""
    t = Trial(name, **k)
    try:
        DRILLS[name](t)
    except Seen as e:
        return e, t
    except Broken as e:
        return Seen('stops', str(e)), t
    except B.BoardFailure as e:
        if t.b is None:
            raise
        return Seen('stops', f'the board: {e}'), t
    return None, t


# ---------------------------------------------------------------------- small things that many drills do
def regs(b, *numbers):
    return [b.reg(n) for n in numbers]


def machine(b, n):
    return b.get(REG(n))


def inputs_of(pl):
    return [i for i in pl.theirs if pl.p.lots[i]['type'] == 'ingresso']


def loops(pl, cycles):
    """the others go on for this long, whatever happens"""
    end = pl.b.cycle + cycles
    pl.play(patience=1 << 60, until=lambda: pl.b.cycle >= end)


def calm(pl, quiet=6000, limit=3_000_000):
    """until nothing has moved for a while"""
    last = start = pl.b.cycle
    while pl.b.cycle - last < quiet:
        if pl.loop():
            last = pl.b.cycle
        if pl.b.cycle - start > limit:
            raise Seen('stops', 'it never calms down')


def departure(pl, i, lines=None, to=None, tag=None):
    """rewrites the line of the table of the departures for lot i (machine stopped)"""
    n = pl.p.lots[i]['at_from']
    words = [d for a, d in pl.car.scritture(pl.real, 0) if a in (C4.a_macchina(Z.Z_PARTENZE, 2 * n), C4.a_macchina(Z.Z_PARTENZE, 2 * n + 1))]
    if lines is not None:
        pl.b.put(C4.a_macchina(Z.Z_PARTENZE, 2 * n), words[0] & 0xFFFF | lines << 16)
    if to is not None or tag is not None:
        pl.b.put(C4.a_macchina(Z.Z_PARTENZE, 2 * n + 1), (words[1] & 0xFF if to is None else to) | (words[1] >> 8 if tag is None else tag) << 8)


def wait_stop(pl, patience=400):
    for _ in range(patience):
        if machine(pl.b, B.M_STATE) == 0:
            return
        pl.b.wait(50)
    raise Seen('stops', 'the machine does not stop')


ITSELF = 48                                                            # an arrival that no program has


def lots_for_itself(pl, lots, lines, steps=None):
    """the outputs `lots` of the real FPGA (with that many lines) go to itself instead: a lot that the machine takes, gives a credit for, and reads in no core unless its steps (one per line) start at `steps`"""
    b, size = pl.b, lines * pl.p.Q
    base = shape.LIM['NRIGHE'] - size * len(lots)                      # after the arrivals of the program
    assert len(lots) <= 64 - ITSELF, 'more arrivals than the machine has'
    for z, i in enumerate(lots):
        n = pl.p.lots[i]['at_from']
        departure(pl, i, to=pl.real, tag=ITSELF + z)
        b.put(C4.a_macchina(Z.Z_ARRIVI, 2 * (ITSELF + z)), 1 | base + z * size << 2 | lines << 18 | (0 if steps is None else steps + z * lines << 28 | lines << 44))      # an input
        b.put(C4.a_macchina(Z.Z_ARRIVI, 2 * (ITSELF + z) + 1), pl.real | n << 8)
        pl.skip.add(i)


def out_of(pl, i):
    return pl.b.get(C4.a_macchina(Z.Z_PARTENZE, 2 * pl.p.lots[i]['at_from']))


# ====================================================================== the host port of the machine
@drill(['core, host: comando vietato non segnalato', 'core, host: scrive i core in corsa', 'core, host: scrive i registri in corsa', 'core, host: lettura in corsa segnalata'],
       'any shape', 'the host gives no command while the machine runs')
def commands_while_running(t):
    pl = t.play(Prog())
    b = pl.b
    pl.load(t.run)
    pl.start(t.run, 12)
    pl.late = set(inputs_of(pl))                                       # the machine waits for its inputs: it runs, and stands still
    loops(pl, 3000)
    word = C4.a_core(0, C4.SP_PROG, 1)
    before = next(d for a, d in pl.image(t.run) if a == word)
    if not t.cut:
        expect(machine(b, B.M_STATE) == 2, 'mute', 'the machine waits for its inputs and does not say that it runs')
        for n in (B.M_T, B.M_J, B.M_N, B.M_RUN, B.M_ERR):
            machine(b, n)
        expect(machine(b, B.M_ERR) == 0, 'stops', 'a read of the registers of the machine, allowed at any time, lights an error')
        b.put(REG(B.M_N), 3)
        pl.known = (1, 0)
        expect(machine(b, B.M_ERR) == 1, 'mute', f'a write while it runs is not refused with error 0: errors {machine(b, B.M_ERR):#x}')
        expect(machine(b, B.M_N) == 12, 'mute', 'a write while it runs is told as refused, and it has been done')
        b.put(REG(B.M_ERR), 1)
        expect(machine(b, B.M_ERR) == 1, 'mute', 'the errors are cleared while it runs')
        b.put(word, 0)
    pl.late = set()
    pl.play()
    pl.finish()
    got = b.dump([word])[0]
    expect(got == before, 'mute', f'a write in a core while it runs is told as refused, and it has been done: {got:#x} instead of {before:#x}')
    if not t.cut:
        b.put(REG(B.M_ERR), 1)
        expect(machine(b, B.M_ERR) == 0, 'mute', 'error 0 does not go off')


BAD = {'x': 1, 'y': 2, 'arrivals': 3, 'empty': 4, 'long': 4, 'full': 5, 'dry': 6}


def bad_program(pl, run, what):
    """programs that the loader would refuse (as caso_errori of core-v4/prove4.py): two Vcycles without lots"""
    b, L, nx = pl.b, shape.CONF['L'], shape.CONF['NX']
    pl.load(run)
    code = {c: [] for c in range(nx * shape.CONF['NY'])}
    send = lambda t, to: [ISA.codifica(TAB, 'NOP', n=x) for x in (t,) if x] + [ISA.codifica(TAB, 'SEND', core=to, rd=2000, a=1, u=0)]
    set_, vcpl, steps = lambda r: ISA.codifica(TAB, 'SET', rd=r, v=1, u=0), None, 0
    if what == 'x':                                                    # 0 -> 2 and 1 -> 2 on the same link in the same cycle, all in the first row of cores
        code[0], code[1] = send(0, 2), send(1, 2)
    elif what == 'y':
        code[0], code[nx] = send(0, 2 * nx), send(1, 2 * nx)
    elif what == 'arrivals':
        code[0], code[1] = send(0, 1), send(1, 1)
    elif what == 'empty':
        code[0], vcpl = [ISA.codifica(TAB, 'NOP', n=1)] * 40, 30
    elif what == 'long':                                               # the period ends inside a NOP
        code[0], vcpl = [set_(1), ISA.codifica(TAB, 'NOP', n=39), set_(2)], 30
    elif what == 'nothing':
        vcpl = 30
    elif what == 'full':
        code[0] = [ISA.codifica(TAB, 'XSEND', slot=0, a=0, u=0)] * (pl.car.lim['XF'] + 1)
    elif what == 'dry':
        steps = 1
        for k, w in enumerate(pl.car.parole_raccolta((0, 0, 0, False, [(0, True, 0)]))):
            b.put(C4.a_macchina(C4.Z_RACCOLTA, k), w)
    b.load([(C4.a_core(c, C4.SP_PROG, i), x) for c, w in code.items() for i, x in enumerate(w)] + [(C4.a_core(c, C4.SP_CTL, C4.CTL_PLEN), len(w)) for c, w in code.items()])
    for r, v in ((C4.M_NRACCOLTA, steps), (C4.M_NAGENDA, 0), (C4.M_NSTATO, 0), (C4.M_FERMATA, 0), (C4.M_VCPL, vcpl or max(map(len, code.values())) + L + 8), (B.M_N, 2), (B.M_STILL, 0), (B.M_MASK, 0)):
        b.put(REG(r), v)
    b.put(REG(B.M_START), run)


def bad(what, *sees):
    def one(t):
        pl = t.play(Prog())
        if t.cut:
            return pl.round(t.run, 2)
        bad_program(pl, t.run, what)
        pl.b.wait(200)
        wait_stop(pl)
        e = machine(pl.b, B.M_ERR)
        expect(e != 0, 'mute', f'a wrong program ({what}) lights no error')
        expect(e == 1 << BAD[what], 'stops', f'a wrong program ({what}) lights errors {e:#x} instead of {1 << BAD[what]:#x}')
    one.__name__ = 'bad_program_' + what
    drill(sees, 'at least 3 x 3 cores; the queue of the XSENDs shorter than the program memory', 'a good program')(one)


bad('x', 'core, host: errore x muto', 'core, host: errori della prima riga di core muti')
bad('y', 'core, host: errore y muto')
bad('arrivals', 'core, host: due arrivi muto', 'core, host: errori della prima riga di core muti')
bad('empty', 'core, host: coda vuota muto')
bad('long', 'core, NOP oltre la fine del periodo non segnalato', 'core, host: coda vuota muto')
bad('full', 'core, host: coda piena muto')
bad('dry', 'core, host: raccolta a vuoto muto')


@drill('core, host: gli errori si spengono tutti', 'at least 3 cores in a row', 'only one error is lit')
def errors_go_off_one_by_one(t):
    pl = t.play(Prog())
    bad_program(pl, t.run, 'x')
    if not t.cut:
        pl.b.put(REG(B.M_MASK), 0)                                     # refused: it runs
    pl.b.wait(300)
    wait_stop(pl)
    want = 2 if t.cut else 3
    expect(machine(pl.b, B.M_ERR) == want, 'mute', f'errors {machine(pl.b, B.M_ERR):#x} instead of {want:#x}')
    if not t.cut:
        pl.b.put(REG(B.M_ERR), 1)
    expect(machine(pl.b, B.M_ERR) == 2, 'mute', f'error 0 goes off, and with it also those that nobody has cleared: {machine(pl.b, B.M_ERR):#x} instead of 0x2')
    pl.b.put(REG(B.M_ERR), 2)
    expect(machine(pl.b, B.M_ERR) == 0, 'mute', 'error 1 does not go off')


@drill('core, host: lotto oltre Q muto', 'any shape', 'as many copies as the credits allow')
def lot_beyond_the_credits(t):
    pl = t.play(Prog())
    pl.load(t.run)                                                     # the run has not started: the lots of the next run wait in their places
    i = inputs_of(pl)[0]
    for k in range(pl.p.Q + (0 if t.cut else 1)):
        pl.party[HOST].send(pl.p.lots[i]['at_to'], t.run, k, pl.p.lot_words(i, k, None, 0))
    pl.b.wait(6000)
    e = machine(pl.b, B.M_ERR)
    expect(e == (0 if t.cut else 0x80), not_lit(e, 0 if t.cut else 0x80), f'{pl.p.Q + 1} copies of a lot with {pl.p.Q} credits: errors {e:#x} instead of 0x80')


@drill(['core, host: maschera riletta sbagliata', 'core, host: ingressi fermi riletti sbagliati', 'core, host: ciclo riletto sbagliato', 'core, host: riporto non scritto', 'core, core senza memoria che dice di averla'],
       'a core without memory, to see that it says so', 'nobody reads the registers back')
def registers_read_back(t):
    pl = t.play(Prog())
    b = pl.b
    pl.round(t.run, 3)
    if t.cut:
        return
    for n, v in ((B.M_MASK, 0xA5C3), (B.M_MASK, 0x5A3C), (B.M_STILL, 1), (B.M_STILL, 0), (B.M_N, 0x87654321), (B.M_RUN, 0x9ABC), (B.M_J, 0xFEDCBA98)):
        b.put(REG(n), v)
        expect(machine(b, n) == v, 'mute', f'register {n} of the machine is {machine(b, n):#x} after a write of {v:#x}')
    expect(machine(b, B.M_T) == 0, 'mute', f'the machine is stopped and says it is at cycle {machine(b, B.M_T)} of the period')
    for c in range(shape.CONF['NX'] * shape.CONF['NY']):
        r, v = C4.a_core(c, C4.SP_REG, 700), 0x1ABCD
        b.put(r, v)
        expect(b.get(r) == v, 'silent', f'a register of core {c} is {b.get(r):#x} after a write of {v:#x}: the carry is lost')
        m = b.get(C4.a_core(c, C4.SP_CTL, C4.CTL_MEM))
        want = 0 if shape.NO_MEMORY >> c & 1 else shape.W
        expect(m == want, 'mute', f'core {c} says it has {m} words of memory, it has {want}')


# ====================================================================== starts that are not from Vcycle 0, and lengths
def a_run(t, prog, vcycles, **k):
    ask, mask = k.pop('ask', None), k.pop('mask', 0)
    pl = t.play(prog, mask=mask, **k)
    pl.load(t.run)
    pl.start(t.run, vcycles, ask=ask)
    pl.play()
    pl.finish()
    return pl


@drill(['core, copie: parità di partenza', 'core, parità di partenza'], 'any shape', 'the first Vcycle is even')
def start_from_an_odd_vcycle(t):
    a_run(t, Prog(), 7, j0=0 if t.cut else 1)


@drill('core, consegna: k senza giro', 'any shape', 'the number of the Vcycle does not go over 2^32')
def vcycles_over_2_to_32(t):
    a_run(t, Prog(Q=4, deadline=600), 9, j0=0 if t.cut else U32 - 4)            # the inputs are read late: those of two Vcycles later are already there


@drill('core, N a 16 bit', 'a program that sends nothing, or whose lots nobody counts', 'N below 65,536', F=2, long=True)
def more_than_65536_vcycles_asked(t):
    """nothing is sent and nothing is waited for: the machine stops after 65,541 Vcycles, or after 5 and says nothing, with the registers of the fifth"""
    pl, n = t.play(Prog(F=2, state=False, inputs=0, words=9, outs=1, only_in=(0, 1)), times=QUIET), 100 if t.cut else 65541
    pl.load(t.run)
    pl.start(t.run, n)
    while machine(pl.b, B.M_STATE):
        pl.b.wait(20000)
    done, last = machine(pl.b, B.M_DONE), pl.b.dump([C4.a_core(0, C4.SP_REG, 11)])[0] & 0xFFFF       # the core counts its Vcycles
    expect(done == n and last == n & 0xFFFF and not pl.errors(), 'silent', f'{n} Vcycles asked for: it has stopped after {done}, the core has counted {last}, {pl.errors() or "no error"}')


@drill('core, parola della fermata non tenuta', 'a program with a stop word', 'the run ends where the word is like the one before')
def last_stop_word(t):
    n = 7 if t.cut else 8
    pl = a_run(t, Prog(stop=8), n, mask=1, ask=None if t.cut else 100)
    expect(machine(pl.b, B.M_WORD) == (n == 8), 'mute', f'the run ended for the stop word 1, and the register that keeps it says {machine(pl.b, B.M_WORD)}')


@drill('core, ingressi fermi aspettati', 'any shape', 'the inputs are sent')
def still_inputs(t):
    a_run(t, Prog(still=True), 6, still=not t.cut)


# ====================================================================== messages and bells that are wrong, with a right CRC
def wrong_message(what, sees, cut_text, **change):
    def one(t):
        pl = t.play(Prog())
        host, i = pl.party[HOST], inputs_of(pl)[0]
        pl.load(t.run)
        pl.start(t.run, 10)
        if not t.cut:
            wrong = pl.p.lot_words(i, 0, None, 0) ^ 0x55
            lines = host.message(pl.p.lots[i]['at_to'], t.run, pl.j0, wrong, **change)
            host.write(lines)
            host.ring(tail=host.tail + len(lines))
            pl.b.wait(6000)
            got, again = regs(pl.b, B.RECEIVED, B.REREADS)
            if not got:
                expect(again > 0, 'mute', f'a message with a wrong {what} is not read again, and nobody says so')
        pl.play()                                                      # the right one goes over the wrong one
        pl.finish()
    one.__name__ = 'message_with_a_wrong_' + what
    drill(sees, 'any shape', cut_text)(one)


wrong_message('magic', 'exchange, magic not checked', 'the magic is right', magic=0x1234)
wrong_message('sender', 'exchange, sender not checked', 'the sender is right', sender=6)
wrong_message('number_of_credits', 'exchange, more than 16 credits in a header', 'at most 16 credits', count=17)


@drill('exchange, message longer than the span', 'any shape', 'the bell tells the whole message')
def message_longer_than_the_bell_says(t):
    pl = t.play(Prog(words=40, inputs=40))
    host, i = pl.party[HOST], inputs_of(pl)[0]
    pl.load(t.run)
    pl.start(t.run, 6)
    if not t.cut:
        lines = host.message(pl.p.lots[i]['at_to'], t.run, pl.j0, pl.p.lot_words(i, 0, None, 0))
        host.write(lines)
        host.out[(host.tail + len(lines) - 1) & (host.size - 1)] = 0xEE
        host.ring(tail=host.tail + len(lines) - 1)                     # the last line is not there yet
        pl.b.wait(8000)
        got, again = regs(pl.b, B.RECEIVED, B.REREADS)
        expect(got == 0, 'silent', 'a message has been taken before its last line')
        expect(again > 0, 'mute', 'a message that goes beyond the bell is waited for in silence: no reread is counted, and error 6 would never come')
    pl.play()
    pl.finish()


@drill(['exchange, impossible `head` accepted', 'exchange, impossible `tail` accepted', 'exchange, bell of another session'], 'any shape', 'every bell is a good one')
def impossible_bells(t):
    pl = t.play(Prog())
    b, x = pl.b, pl.party[pl.who[0]]
    pl.round(t.run, 4)
    if t.cut:
        return
    for what, bell in (('tail', dict(tail=x.tail + x.size + 9)), ('head', dict(head=x.head + 9))):
        x.ring(**bell)
        b.wait(6000)
        e = b.reg(B.ERRORS)
        expect(e == 0x20, not_lit(e, 0x20), f'a bell with an impossible {what} (beyond the ring): errors {e:#x} instead of 0x20')
        x.told = x.head
        x.ring()
        b.wait(6000)
        b.set_reg(B.ERRORS, 0x7F)
        expect(b.reg(B.ERRORS) == 0, 'mute', 'error 5 does not go off')
    again = b.reg(B.REREADS)
    x.ring(tail=x.tail + 3, session=x.session - 1 & 0xFFFF)
    b.wait(6000)
    x.ring()
    e, more = regs(b, B.ERRORS, B.REREADS)
    expect(e == 0 and more == again, 'stops', f'a bell of the session before is taken for a new one: errors {e:#x}, {more - again} rereads of lines that nobody has written')
    pl.round(t.next_run(), 6, load=False)


# ====================================================================== registers of the exchange
@drill('exchange, registers written while on', 'any shape', 'nobody writes them')
def exchange_registers_written_while_on(t):
    pl = t.play(Prog())
    b = pl.b
    pl.load(t.run)
    pl.start(t.run, 12)
    pl.late = set(inputs_of(pl))
    loops(pl, 2000)
    for r in () if t.cut else (B.SESSION, B.NUMBER, B.BELL, B.word(HOST) + 6, B.word(pl.who[0]) + 4):
        v = b.reg(r)
        b.set_reg(r, v ^ 1)
        expect(b.reg(r) == v, 'mute', f'register {r} of the exchange, written while it is on, has changed')
        expect((e := b.reg(B.ERRORS)) == 1, not_lit(e, 1), f'register {r} of the exchange, written while it is on: errors {e:#x} instead of 0x1')
        b.set_reg(B.ERRORS, 1)
    pl.late = set()
    pl.play()
    pl.finish()


@drill('exchange, registers written while on', '3 FPGAs', 'the host writes nothing')
def the_ring_of_another_while_on(t):
    """the host writes, while the exchange is on, the address of the ring of one participant in the place of that of another: refused, and all the values stay right"""
    pl = t.play(Prog(words=480, inputs=0))
    b = pl.b
    pl.load(t.run)
    p, q = (B.word(x) for x in pl.who[:2])
    for r in () if t.cut else range(2):
        b.set_reg(q + r, b.reg(p + r))
    e = b.reg(B.ERRORS)
    b.set_reg(B.ERRORS, 1)
    pl.start(t.run, 4)
    pl.play()
    pl.finish()
    expect(e == (not t.cut), not_lit(e, 1), f'the address of a ring written while on: errors {e:#x} instead of 0x1')


@drill(['exchange, turning on before `stopped`', 'exchange, `stopped` with reads in flight'], 'any shape', 'the host waits for `stopped`')
def on_again_at_once(t):
    pl = t.play(Prog(), times=(300, 400, 0, 1, 0, 8, 0))                # as on the board: a read of the memory of the host lasts about 300 cycles (phase 3a)
    b = pl.b
    pl.round(t.run, 3)
    b.set_reg(B.CADENCE, 1 | 64 << 16)                                 # bells looked at without a pause: there is always a read in flight
    b.wait(2000)
    if t.cut:
        return b.off()
    for i in range(20):
        b.set_reg(B.COMMAND, 0)
        b.set_reg(B.COMMAND, 1)
        on, e = b.reg(B.STATUS) & B.ON, b.reg(B.ERRORS)
        expect(not on and e & 1, 'mute', f'turned on again with reads in flight, and it is not refused: on {on}, errors {e:#x}')
        b.off()
        b.on()
        b.wait(1000 + t.r.randrange(100))


@drill('exchange, `stopped` before the confirmations', 'any shape', 'the host waits 2,000 cycles between off and on', nowhere=True, long=True)
def timing_on_again_with_writes_in_flight(t):
    """The bells for the host go to an address where there is nothing: the shell answers SLVERR, error 1. Off and on again: either it is refused, or nothing was in flight, and
    then the errors, cleared by turning on, stay clear. One bell every 1,536 cycles at most: the moment is taken by attempts."""
    pl = t.play(Prog(), times=(50, 100, 0, 1, 0, 8, 0))
    b, bell = pl.b, B.word(HOST) + 4
    taken = 0
    b.off()
    for i in range(400):
        b.set_reg(bell + 1, IMPOSSIBLE >> 32)
        b.set_reg(B.CADENCE, 0xFFFF | 64 << 16)
        b.on()
        b.wait(1500 + t.r.randrange(600))
        b.set_reg(B.COMMAND, 0)
        if t.cut:
            b.wait(2000)
        b.set_reg(B.COMMAND, 1)
        on, e = b.reg(B.STATUS) & B.ON, b.reg(B.ERRORS)
        taken += not on
        expect(not on or e == 0, 'mute', f'attempt {i + 1}: `stopped` with a write in flight: turned on again without a refusal, and then errors {e:#x} of the session before')
        b.off()
    expect(t.cut or taken, 'mute', 'in 400 attempts it has never been refused')


@drill('exchange, errors and counters not cleared', 'any shape', 'it has done nothing before')
def errors_and_counters_start_again(t):
    pl = t.play(Prog())
    b = pl.b
    if not t.cut:
        pl.round(t.run, 5)
        b.set_reg(B.SESSION, 5)                                        # refused: error 0
        expect(b.reg(B.ERRORS) == 1 and b.reg(B.SENT) and b.reg(B.RECEIVED), 'mute', 'after a run the counters are at 0, or a refused write lights no error')
    b.off()
    before = b.cycle
    b.on()
    c = regs(b, B.ERRORS, B.SENT, B.LINES, B.CREDITS_ONLY, B.BELLS, B.RECEIVED, B.LINES_IN, B.REREADS, B.NO_ROOM)
    repeated = (b.cycle - before) // 512                               # bells repeated in the meantime: register 19 counts them
    expect(c[4] <= repeated and not any(c[:4] + c[5:]), 'mute', f'turned on again, errors and counters are {c} instead of 0 (at most {repeated} bells)')


def with_absent(t, prog, tables, words=None):
    """the exchange with registers for who is not there (number 5: its addresses are pages of guard) and for itself; tables(pl): the tables that name it"""
    pl = t.play(prog)
    b, guard, own = pl.b, 5, 6
    b.off()
    put = lambda r, v: (b.set_reg(r, v & U32), b.set_reg(r + 1, v >> 32))
    for r in (0, 4):
        put(B.word(guard) + r, b.phys[guard])
        put(B.word(b.real) + r, b.phys[own])
    put(B.word(guard) + 2, b.phys[b.real])
    b.set_reg(B.word(b.real) + 6, 1)                                   # its own bit: the contract says it is ignored (rule 6)
    b.on()
    for x in pl.party.values():
        x.start()
    pl.load(t.run)
    tables(pl)
    for p in (guard, own):
        b.pages[p][:] = 0
    return pl, lambda: [p for p in (guard, own) if b.pages[p].any()]


@drill('exchange, lines for a participant that is off', 'any shape', 'no lot goes there')
def lot_for_who_is_not_there(t):
    pl, dirty = with_absent(t, Prog(), lambda pl: None if t.cut else departure(pl, pl.mine[-1], to=5))
    pl.start(t.run, 2)
    loops(pl, 12000)
    e = pl.b.reg(B.ERRORS)
    expect(not dirty(), 'silent', f'pages of nobody written: {dirty()}, errors {e:#x}')
    expect(e == (0 if t.cut else 8), not_lit(e, 0 if t.cut else 8), f'a lot for an FPGA that is not there: errors {e:#x} instead of 0x8')


@drill('exchange, credits for a participant that is off', 'any shape', 'no credit goes there')
def credit_for_who_is_not_there(t):
    def tables(pl):
        n = pl.p.lots[inputs_of(pl)[0]]['at_to']
        if not t.cut:
            pl.b.put(C4.a_macchina(C4.Z_ARRIVI, 2 * n + 1), 5 | 7 << 8)
    pl, dirty = with_absent(t, Prog(), tables)
    pl.start(t.run, 2)
    loops(pl, 12000)
    e = pl.b.reg(B.ERRORS)
    expect(not dirty(), 'silent', f'pages of nobody written: {dirty()}, errors {e:#x}')
    expect(e == (0 if t.cut else 8), not_lit(e, 0 if t.cut else 8), f'a credit for an FPGA that is not there: errors {e:#x} instead of 0x8')


@drill(['exchange, bells repeated also to who is not there', 'exchange, myself like any other participant'], 'fewer than 8 FPGAs', 'the exchange is off')
def bells_only_for_who_is_there(t):
    pl, dirty = with_absent(t, Prog(), lambda pl: None)
    if t.cut:
        pl.b.off()
        pl.b.wait(3000)
        for p in (5, 6):
            pl.b.pages[p][:] = 0
    pl.b.wait(12000)
    expect(not dirty(), 'silent', f'a bell written in a page of nobody (5: an FPGA that is not there, 6: the address that the registers give for itself): {dirty()}')


@drill('exchange, BRESP ignored', 'any shape', 'the address is good', nowhere=True)
def write_where_there_is_nothing(t):
    pl = t.play(Prog())
    b = pl.b
    b.off()
    if not t.cut:
        b.set_reg(B.word(HOST) + 5, IMPOSSIBLE >> 32)
    b.on()
    b.wait(12000)
    e = b.reg(B.ERRORS)
    expect(e == (0 if t.cut else 2), not_lit(e, 0 if t.cut else 2), f'bells written where there is nothing (the shell answers SLVERR): errors {e:#x} instead of 0x2')


@drill('exchange, RRESP ignored', 'any shape', 'the address is good', nowhere=True)
def read_where_there_is_nothing(t):
    pl = t.play(Prog())
    b = pl.b
    b.off()
    if not t.cut:
        b.set_reg(B.BELL + 1, IMPOSSIBLE >> 32)
    b.on()
    b.wait(6000)
    e = b.reg(B.ERRORS)
    expect(e == (0 if t.cut else 4), not_lit(e, 0 if t.cut else 4), f'bells read where there is nothing (the shell answers SLVERR): errors {e:#x} instead of 0x4')


@drill('exchange, error 6 never', 'any shape', 'the message is good', long=True)
def message_that_never_comes_good(t):
    pl = t.play(Prog())
    x = pl.party[HOST]
    lines = x.message(0, t.run, 0, None).copy()
    if not t.cut:
        lines[0][20] ^= 1                                              # the CRC
    x.write(lines)
    x.ring(tail=x.tail + 1)
    pl.b.wait(20000 if t.cut else FALSE_CLOCK + 20000)
    e = pl.b.reg(B.ERRORS)
    expect(e == (0 if t.cut else 0x40), not_lit(e, 0 if t.cut else 0x40), f'a message that is wrong for more than {FALSE_CLOCK} cycles: errors {e:#x} instead of 0x40, {pl.b.reg(B.REREADS)} rereads')


@drill('exchange, false error 6: who went ahead stays marked', 'any shape', 'no message has been read again', long=True)
def message_repaired_and_then_silence(t):
    pl = t.play(Prog())
    x = pl.party[HOST]
    lines = x.message(0, t.run, 0, None).copy()
    if not t.cut:
        x.write(lines ^ 1)
        x.ring(tail=x.tail + 1)
        pl.b.wait(3000)
        expect(pl.b.reg(B.REREADS) > 0, 'mute', 'a wrong message is not read again')
    x.write(lines)
    x.tail += 1
    x.ring()
    pl.b.wait(FALSE_CLOCK + 20000)
    e = pl.b.reg(B.ERRORS)
    expect(e == 0, 'stops', f'the message was repaired at once, and after a long silence there are errors {e:#x}')


# ====================================================================== a ring that is full, a lot that stops halfway
WIDE = dict(F=2, state=False, words=1184, outs=1184, outputs=4, Q=4)    # four lots of 37 lines each Vcycle: 7 Vcycles are more than the ring (512) and the buffer (508) can hold


def stuck_halfway(t, vcycles=7, **k):
    """the host does not free the ring: it fills, then the buffer of the exchange, and the machine, that has finished its run, keeps lines to send, in the middle of a lot"""
    pl = t.play(Prog(**{**WIDE, **k}))
    pl.load(t.run)
    pl.party[HOST].cap = 0
    pl.start(t.run, vcycles)
    calm(pl)
    wait_stop(pl)
    pl.halfway = sum(pl.arrived.values()) + 510 // max(pl.p.lines)      # its number, in the order in which they leave
    return pl


def that_lot(pl):
    """the lot that has stopped halfway: (which of the table, Vcycle)"""
    order = [i for i in pl.mine if pl.p.lots[i]['type'] == 'uscita']
    return order[pl.halfway % len(order)], pl.halfway // len(order)


def what_comes(pl, cycles=30000):
    """the messages that come out of a machine whose lots do not follow the program any more: [(to, message)]. All good ones: who reads throws the others away"""
    out, last = [], pl.b.cycle
    pl.party[HOST].cap = None
    while pl.b.cycle - last < cycles:
        for p, x in pl.party.items():
            got = [m for m in x.read() if m.lines]
            out += [(p, m) for m in got]
            if got:
                last = pl.b.cycle
            x.got.clear()
            x.ring()
        pl.b.wait(20)
    return out


@drill('exchange, outgoing buffer without margin', 'the lots in flight of one FPGA (Q copies) are more than a ring of 512 lines and the buffer of the exchange', 'the ring has always room', F=2)
def everything_full_and_then_free(t):
    pl = stuck_halfway(t) if not t.cut else t.play(Prog(**WIDE))
    if t.cut:
        pl.load(t.run)
        pl.start(t.run, 7)
    pl.party[HOST].cap = None
    pl.play()
    pl.finish()


@drill(['exchange, lot number that changes halfway', 'exchange, destination that changes in the middle of a lot'], 'as everything_full_and_then_free', 'the table changes for a lot that has not begun', F=2)
def table_rewritten_in_the_middle_of_a_lot(t):
    for what in ('number', 'destination'):
        pl = stuck_halfway(t)
        i, k = that_lot(pl)
        other = next(p for p in pl.who if p != HOST)
        if t.cut:                                                      # the one before is already in the buffer: nobody is halfway there
            i = pl.mine[pl.mine.index(i) - 1]
        departure(pl, i, **(dict(tag=60) if what == 'number' else dict(to=other)))
        got = what_comes(pl)
        e = pl.b.reg(B.ERRORS)
        mixed = [(p, m.lot, m.k) for p, m in got if m.k == k and (m.lot == 60 or p == other)]
        expect(not mixed, 'silent', f'a lot has changed {what} halfway, and it arrives as a good one: {mixed}; errors {e:#x}')
        expect(e == (0 if t.cut else 0x10), not_lit(e, 0 if t.cut else 0x10), f'a lot changes {what} halfway: errors {e:#x} instead of 0x10')


@drill(['exchange, a lot that does not start from line 0', 'exchange, a wrong lot starts again halfway'], 'as everything_full_and_then_free', 'the cores are reset too, as the contract says', F=2)
def exchange_off_and_on_in_the_middle_of_a_lot(t):
    pl = stuck_halfway(t)
    b = pl.b
    i, k = that_lot(pl)
    b.off()
    if t.cut:
        b.reset_cores()
    b.on()
    for x in pl.party.values():
        x.start()
    got = what_comes(pl)
    e, again = regs(b, B.ERRORS, B.REREADS)
    left = 4 * 7 - pl.halfway - 1
    stuck = [p for p, x in pl.party.items() if x.head != x.seen]
    expect(e == (0 if t.cut else 0x10), not_lit(e, 0 if t.cut else 0x10), f'the rest of a lot, without its beginning: errors {e:#x} instead of 0x10')
    expect(not stuck, 'stops', f'the rest of a lot, without its beginning, has been sent: {stuck} cannot read it, and stays there')
    expect(len(got) == (0 if t.cut else left), 'stops', f'{len(got)} lots after that one instead of {left}')
    for p, m in got:
        i = pl.by_number[p, m.lot]
        words = pl.p.lot_words(i, m.k, *pl.at(m.k))
        expect((m.data[:len(words)] == words).all(), 'silent', f'lot {i} of Vcycle {m.k} has wrong words')


@drill('exchange, a lot that does not start from line 0', 'a lot for itself of many lines', 'the cores are reset too', F=2)
def timing_off_and_on_in_a_lot_for_itself(t):
    """the same, and the lot is for the FPGA itself: no CRC, and the machine looks only at the last line. Without error 4 of the exchange nobody knows that its first lines are old"""
    pl = t.play(Prog(F=2, state=False, words=504, inputs=504, outs=504, still=True), times=QUIET, still=True)
    b, i, n = pl.b, pl.mine[0], 8
    b.off()
    b.set_reg(B.CADENCE, 0xFFFF | 64 << 16)                            # nobody writes to it: no bells to look at, and no read in flight when it is turned off, whatever the memory
    b.on()
    for x in pl.party.values():
        x.start()
    lines, steps, last = pl.p.lines[i], len(pl.car.consegna[pl.real]), shape.LIM['CP'] - 1
    place = [(line, line % 9, last - line // 9) for line in range(lines)]                                # line, core, mailbox: nobody else uses it
    for d in range(12, 40):
        pl.load(t.run)
        lots_for_itself(pl, [i], lines, steps)
        for line, core, post in place:
            for part in range(4):
                b.put(C4.a_macchina(Z.Z_CONSEGNA, 4 * (steps + line) + part), 0 if part else line | (1 | core << 1 | post << 12) << 10)
        for r, v in ((B.M_STILL, 1), (B.M_N, n), (B.M_START, t.run)):
            b.put(REG(r), v)
        b.wait((n - 1) * pl.p.V + d)
        b.set_reg(B.COMMAND, 0)                                        # only posted writes from here: the machine goes on in the meantime, and must still want that lot
        b.wait(100)
        if t.cut:
            b.reset_cores()
        b.on(b.session % 0xFFFF + 1)
        for x in pl.party.values():
            x.start()
        b.wait(4000)
        for copy in (0, 1):
            got = [int(x) & 0xFFFF for x in b.dump([C4.a_core(core, C4.SP_CTL, C4.CTL_CAS + 2 * post + copy) for _, core, post in place])]
            of = [next((k for k in range(n) if int(pl.p.lot_words(i, k, *pl.at(k))[32 * line]) == g), None) for line, g in enumerate(got)]
            expect(len(set(of)) == 1 or pl.errors() or out_of(pl, i), 'silent', f'off and on in the middle of a lot for itself: its credit is back, no error, and its lines are of the Vcycles {of}')
        b.reset_cores()


@drill('exchange, `idle` in the middle of a lot', 'as everything_full_and_then_free', 'the cores are not reset', F=2)
def idle_with_half_a_lot(t):
    """the cores are reset with a lot halfway: the exchange has lines that it will never be able to send, and must not say that there is nothing left"""
    pl = stuck_halfway(t)
    if not t.cut:
        pl.b.reset_cores()
        what_comes(pl)
    s = pl.b.reg(B.STATUS)
    expect(not s & B.IDLE, 'mute', f'half a lot is still in the exchange, and the status says that there is nothing to send: {s:#x}')


def false_credits(pl, upto):
    """the host gives back copies that it has not read: the machine goes on, and its queue of lots goes all the way round"""
    given, x = 0, pl.party[HOST]
    begin = pl.b.cycle
    while True:
        done = machine(pl.b, B.M_DONE) - pl.done_before
        while given < min(done - 1, upto):
            x.send(0, 0, 0, None, [pl.p.lots[i]['at_from'] for i in pl.mine])
            given += 1
        if done >= pl.end and machine(pl.b, B.M_STATE) == 0:
            return
        expect(pl.b.cycle - begin < 2_000_000, 'stops', 'the machine does not go on with its credits')
        pl.b.wait(200)


@drill(['exchange, k that changes halfway', 'exchange, run that changes halfway'], 'as everything_full_and_then_free, and lots per Vcycle that divide the queue of the lots (256)',
       'no credit is false', long=True, F=2)
def queue_of_lots_that_goes_round(t):
    """A host that lies about its credits. The queue of the lots to send (256 places) is written over while the first one is halfway: the second half has the Vcycle, or the run, of
    another. The exchange is the last one that can say so."""
    each = 4
    for what in ('k', 'run'):
        pl = t.play(Prog(**{**WIDE, 'inputs': 1184, 'still': True}), j0=200, still=True)      # inputs that nobody sends: the values change in every Vcycle
        pl.load(t.run)
        x = pl.party[HOST]
        x.cap = 0
        first = 13 + 510 // 37                                         # 13 messages fill the ring, then the buffer
        k = first // each
        more = 0 if t.cut else 256 // each
        if what == 'k':
            pl.start(t.run, 7 if t.cut else k + more + 1)
            if t.cut:
                calm(pl)
            else:
                false_credits(pl, 1 << 30)
        else:
            pl.start(t.run, 7)
            calm(pl)
            wait_stop(pl)
            if not t.cut:
                other = t.next_run()
                x.send(0, 0, 0, None, [pl.p.lots[i]['at_from'] for i in pl.mine])
                begun = pl.b.get(REG(B.M_DONE))
                back = 7 - (k + more) + k                               # the Vcycle from which the new run starts, so that its lot number first + 256 has the same k
                pl.b.put(REG(B.M_J), pl.j0 + back)
                pl.b.load([(a, d) for a, d in pl.image(other) if a == REG(B.M_RUN)])
                pl.done_before, pl.end, pl.runs = begun, k + more + 1 - 7, []
                pl.b.put(REG(B.M_N), pl.end)
                pl.b.put(REG(B.M_START), other)
                for _ in range(2):
                    x.send(0, 0, 0, None, [pl.p.lots[i]['at_from'] for i in pl.mine])
                false_credits(pl, 1 << 30)
        x.cap, mixed = None, ''
        for _ in range(3000):
            for m in x.read():
                if m.lines and not mixed:
                    i = pl.by_number[HOST, m.lot]
                    whole = np.array([pl.p.lot_words(i, n, *pl.at(n)) for n in range(100)])       # the Vcycles from the start, whatever their number
                    of = [np.flatnonzero((whole[:, z:z + 32] == m.data[z:z + 32]).all(1)) for z in range(0, len(m.data), 32)]
                    if len({tuple(n) for n in of}) > 1:
                        first, last = (f'Vcycle {200 + n[0]}' if len(n) else 'no Vcycle' for n in (of[0], of[-1]))
                        mixed = f'run {m.run}, Vcycle {m.k}, lot {i} with a good CRC: its first line has the values of {first}, the last one of {last}'
            x.ring()
            pl.b.wait(20)
        e = pl.b.reg(B.ERRORS)
        expect(not mixed, 'silent', f'{mixed}; errors {e:#x}')
        expect(e == (0 if t.cut else 0x10), not_lit(e, 0 if t.cut else 0x10), f'a lot with lines of two different {"Vcycles" if what == "k" else "runs"}: errors {e:#x} instead of 0x10')


@drill(['exchange, a lot of 256 lines goes through', 'exchange, the lines of a discarded lot stay in the buffer'], 'any shape', 'the lot has its lines')
def lot_of_no_lines(t):
    """a line of the table of the departures with 0 lines: the machine counts 256 of them, and the exchange throws them away, and says so. The other lots go on"""
    pl = t.play(Prog(outputs=2, Q=2))
    pl.load(t.run)
    i = [i for i in pl.mine if pl.p.lots[i]['type'] == 'uscita'][0]
    if not t.cut:
        departure(pl, i, lines=0)
        pl.skip, pl.known = {i}, (0, 0x10)
    pl.start(t.run, 2)
    pl.play()
    pl.finish()
    e = pl.b.reg(B.ERRORS)
    expect(e == (0 if t.cut else 0x10), not_lit(e, 0 if t.cut else 0x10), f'a lot of 256 lines: errors {e:#x} instead of 0x10')


def lot_of_256_lines_for_itself(t, wrong=True, to_host=False):
    """the same, and the lot is for the FPGA itself: its last line must not come in, so the machine must not get a whole lot, nor give a credit for it"""
    pl = t.play(Prog())
    pl.load(t.run)
    i = [i for i in pl.mine if pl.p.lots[i]['type'] == 'uscita'][0]
    theirs = inputs_of(pl)[0]
    departure(pl, i, lines=0 if wrong else None, **({} if to_host else dict(to=pl.real, tag=pl.p.lots[theirs]['at_to'])))
    pl.skip, pl.known = {i} if wrong else set(), (0, 0x10)
    pl.start(t.run, 1)
    pl.play()
    pl.finish(state=False)
    loops(pl, 6000)                                                    # a credit too many is seen here
    e = pl.b.reg(B.ERRORS)
    expect(e == (0x10 if wrong else 0), not_lit(e, 0x10 if wrong else 0), f'a lot of 256 lines: errors {e:#x} instead of {0x10 if wrong else 0:#x}')


@drill('exchange, a wrong line for itself goes through', 'any shape', 'the lot goes to the host')
def wrong_lot_for_itself(t):
    lot_of_256_lines_for_itself(t, to_host=t.cut)


@drill('exchange, a lot of 256 lines goes through', 'any shape', 'the lot has its lines, and goes to the host')
def too_long_a_lot_for_itself(t):
    lot_of_256_lines_for_itself(t, wrong=not t.cut, to_host=t.cut)


@drill(['exchange, message without room in the ring', 'exchange, register 23: one cycle out of four', 'exchange, register 19 always 0'],
       'as everything_full_and_then_free', 'the host reads', F=2)
def host_that_does_not_read(t):
    pl = t.play(Prog(**WIDE), times=QUIET)
    host = pl.party[HOST]
    pl.load(t.run)
    host.deaf = not t.cut
    pl.start(t.run, 4)
    for _ in range(0 if t.cut else 1500):
        pl.loop()
        host.look()                                                    # it raises Broken if the bell goes beyond the ring
    if not t.cut:
        a = pl.b.reg(B.NO_ROOM)
        begin = pl.b.cycle
        pl.b.wait(8000)
        b, cycles = pl.b.reg(B.NO_ROOM), pl.b.cycle - begin
        expect((b - a) > 0.9 * cycles, 'mute', f'a message without room for {cycles} cycles, and register 23 has counted {b - a} of them')
        expect(pl.b.reg(B.BELLS) > 0, 'mute', 'the bells have rung, and register 19 has counted none')
    host.deaf = False
    pl.play()
    pl.finish()


@drill('core, raccolta: copie oltre Q', '64 output lots; the exchange that takes at most about 60 of them in advance', 'the host always reads', F=2)
def copies_beyond_q(t):
    """Q = 2. The ring fills just after lot 0 of Vcycle 3: lot 0 gets its credits and goes on, and lot 1, the last one to leave, is still in the memory of the machine two Vcycles
    later. A copy of lot 0 beyond the second place is written over it."""
    pl = t.play(Prog(F=2, state=False, inputs=0, words=40, outs=40, outputs=64, order=(0, *range(2, 64), 1)), times=QUIET)
    pl.load(t.run)
    host = pl.party[HOST]
    if not t.cut:
        host.cap = 3 * (64 * 3 + 1) - host.size                        # 3 lines each message
    pl.start(t.run, 7)
    calm(pl)
    host.cap = None
    pl.play()
    pl.finish()


@drill('exchange, one credit more than 16', '5 input lots for one FPGA, Q = 4', 'the host always gives the ring back', F=2)
def more_than_16_credits_waiting(t):
    """16 lines each message and credits that travel only with them: the ring fills to the last line, and the credits stay inside"""
    pl = t.play(Prog(F=2, state=False, words=480, inputs=10, split=5, outs=480, Q=4))
    pl.b.set_reg(B.CADENCE, 48 | 8000 << 16)
    pl.load(t.run)
    pl.start(t.run, 70)
    if not t.cut:
        pl.party[HOST].cap = 0
        calm(pl)
    pl.party[HOST].cap = None
    pl.play()
    pl.finish()


@drill('exchange, one credit more than 16', '8 input lots for one FPGA, Q = 4: 32 credits', 'the host always gives the ring back', F=2)
def a_full_ring_and_32_credits_waiting(t):
    """the count of the credits has 5 bits: 32 of them that wait for the ring are 0, if nothing stops the count at 16"""
    for _ in range(4):                                                 # all 32 must be waiting when the ring is full
        pl = t.play(Prog(F=2, state=False, words=480, inputs=16, split=8, outs=480, Q=4), times=QUIET)
        pl.b.set_reg(B.CADENCE, 48 | 64 << 16)
        pl.load(t.run)
        pl.start(t.run, 36)
        if not t.cut:
            pl.party[HOST].cap = 0
            calm(pl)
        pl.party[HOST].cap = None
        loops(pl, 40000)
        out, s = sum(pl.flying.values()), pl.b.reg(B.STATUS)
        expect(not (out and s & B.IDLE), 'mute', f'{out} credits have never left, and the status says that there is nothing to send: {s:#x}, {pl.errors()}')
        pl.play()
        pl.finish()


@drill(['exchange, the credits alone leave only when there are no lots', 'exchange, the credits for who has no room stop the others'], '3 FPGAs', 'every ring has room')
def one_ring_full_and_credits_for_the_others(t):
    """the first of the fakes does not free its ring. The lots stop (they are in one queue), but the credits of the lots already used must still get to the others.
    16 lines each message, and credits that travel only with them as long as there are any: the ring fills to the last line, and credits for the first stay inside"""
    pl = t.play(Prog(words=480, inputs=2, outs=2))
    first = pl.who[0]
    pl.b.set_reg(B.CADENCE, 48 | 5000 << 16)
    pl.load(t.run)
    others = {i for i in pl.theirs if pl.p.lots[i]['frm'] != first}

    def then_the_others_wait():                                        # with the ring full they keep back their next lots: the credits for the first are the only ones left, and find it full
        if pl.party[first].head > pl.party[first].size - 17:
            pl.late = others
    if not t.cut:
        pl.party[first].cap, pl.before_loop = 0, then_the_others_wait
    pl.start(t.run, 90)
    if t.cut:
        pl.play()
        return pl.finish()
    def owed(i):                                                       # the lots of the Vcycles before that of the machine have been used
        return pl.flying[i] - max(0, pl.next[i] - machine(pl.b, B.M_J))
    calm(pl, 15000)                                                    # the machine goes on for a few Vcycles more, unseen, and then the credits wait 5,000 cycles
    pl.before_loop = None
    for _ in range(8):                                                 # one Vcycle more, until there are credits for the first that cannot leave
        stuck = any(owed(i) > 0 for i in pl.theirs if i not in others)
        k = min(pl.next[i] for i in others)
        pl.late, pl.max_ahead = set(), lambda: k
        calm(pl, 15000)                                                # now the credits for the others come, behind those that cannot leave
        for i in others:
            expect(owed(i) <= 0, 'stops', f'the ring of {first} is full, and {owed(i)} credits for {pl.p.lots[i]["frm"]} do not leave: it would wait for them for ever')
        if stuck:
            break
    else:
        missed('there have never been credits for the full ring')
    pl.max_ahead = None
    pl.party[first].cap = None
    pl.play()
    pl.finish()


# ====================================================================== one run after the other
def hammer(pl, run, vcycles, gap, wait=0):
    """the next run is asked for before the machine has stopped, again and again: the first start that is not refused is the one in the first cycles in which it can be. (On the board the
    host cannot choose the cycle: a start is one posted write.) The refused ones light error 0. N is the same, so it is not written. wait: cycles before
    the first one, by chance: where a read takes hundreds of cycles, the starts would always come at the same distance from the end"""
    pl.known = (1, 0)
    pl.plan(run, vcycles)
    begin = pl.b.cycle
    pl.b.wait(wait)
    while True:
        pl.b.posts([(REG(B.M_START), run & 0xFFFF)] * (pl.p.V * vcycles // gap), gap)   # shorter than a run: a start after its end would be one run more
        keep, pl.gap = pl.gap, 1
        pl.loop()
        pl.gap = keep
        if machine(pl.b, B.M_RUN) == run & 0xFFFF:                     # after the lots have left: it may be a slow read
            break
        expect(pl.b.cycle - begin < 200_000, 'stops', f'the machine never takes the start of run {run}: {pl.waiting()}')


def many_starts(t, prog, starts, vcycles, stray=0, spread=1, **k):
    """stray: how many inputs of each run are for Vcycles that will not be; spread: they leave up to so many cycles after the start"""
    pl = t.play(prog, **k)
    pl.load(t.run)
    pl.start(t.run, vcycles)
    for i in range(starts):
        if t.cut and not stray:                                        # the ingredient is the start at once
            pl.play()
            wait_stop(pl)
            pl.b.wait(200)
        if stray:
            pl.play(until=lambda: all(pl.next[i] == pl.end for i in inputs_of(pl)))
            pl.b.wait(t.r.randrange(spread))
            pl.strays(0 if t.cut else stray)
        hammer(pl, t.next_run(), vcycles, t.r.choice([1, 1, 2, 3]), t.r.randrange(900) if pl.b.slow else 0)
    pl.play()
    pl.finish()


@drill(['core, consegna: ferma a metà dei passi', 'core, scolo: non aspetta la consegna'], 'an input lot that takes more steps than the drain of the machine (DP + L + the longest way + 4)',
       'the host sends nothing after the end', F=2)
def timing_start_while_an_old_input_goes_in(t):
    """a run that ends with a stop word: the host has already sent inputs for Vcycles that will not be. The next run has others for the same Vcycles"""
    many_starts(t, Prog(F=2, words=360, inputs=360, outs=4, Q=3), 150, 1, stray=2, spread=300, times=QUIET)


@drill(['core, consegna: prende la corsa vecchia', 'core, consegna: decide coi confronti di prima (stato, corsa)'], 'any shape', 'the host sends nothing after the end', F=2)
def timing_old_inputs_at_the_start(t):
    many_starts(t, Prog(F=2, words=4, inputs=4, outs=2, Q=4), 1200, 1, stray=3, spread=150, times=QUIET)


@drill('core, scolo: non aspetta la raccolta', 'outputs of so many words that the collection stays behind the cores for more than the drain',
       'the host waits for the end before it starts again', F=2)
def timing_start_with_lots_to_collect(t):
    many_starts(t, Prog(F=2, state=False, words=1056, inputs=4, outs=1056), 12, 1)


@drill('core, host: scrive i registri in corsa', 'any shape', 'the host waits for the end before it starts again', F=2)
def start_refused_and_done(t):
    """a start that comes too early is refused, with error 0; but the number of the run has changed, and the lots of the run that is still going on leave with the new one"""
    pl = t.play(Prog(F=2, state=False, inputs=0, words=4, outs=2, Q=4), times=QUIET)      # it waits for nothing: with the wrong run it would only refuse its inputs, and stop
    pl.load(t.run)
    pl.start(t.run, 6)
    if t.cut:
        pl.play()
        wait_stop(pl)
    else:
        pl.play(until=lambda: max(pl.arrived.values()) >= 2)
    pl.b.put(REG(B.M_START), t.next_run())
    pl.known = (1, 0)                                                  # that error the host knows: it has been too early, and will ask again
    if t.cut:
        pl.plan(t.run, 6)
    pl.play()
    pl.finish()


@drill('core, scolo: non aspetta la pipeline', 'any shape', 'the FPGA has something to send', F=2)
def run_after_run_of_who_only_listens(t):
    pl = t.play(Prog(F=2, state=False, only_in=() if t.cut else (0, 1)))
    pl.round(t.run, 5)
    for _ in range(3):
        pl.round(t.next_run(), 5, load=False)


@drill('core, scolo: non aspetta la pipeline', 'the shortest period (L = 4 cycles), and starts that do not wait for the state', 'the host waits 200 cycles', F=2)
def timing_start_right_after_a_short_run(t):
    """three runs of one Vcycle, asked for one after the other at every distance: a start is refused, with error 0, or it is good. Never a lot with the number of the run that follows"""
    prog = Prog(F=2, state=False, inputs=0, words=1, outs=1, Q=4, period=4)
    for gap in (200,) if t.cut else (40, *range(30, 11, -2), 13, 15, 17):
        pl = t.play(prog, times=QUIET)
        pl.load(t.run)
        pl.start(t.run, 1, write=False)
        pl.done_before, starts = 0, [(REG(B.M_START), t.run)]
        for _ in range(2):
            pl.plan(t.next_run(), 1)
            starts.append((REG(B.M_START), t.run))
        pl.b.put(REG(B.M_N), 1)
        pl.b.posts(starts, gap)
        pl.b.wait(300)
        if not machine(pl.b, B.M_ERR) & 1:
            pl.play()
            pl.finish()


@drill('core, copie in viaggio perse all\'avvio', 'any shape', 'the credits come back before the next run')
def next_run_with_copies_still_out(t):
    pl = t.play(Prog())
    pl.keep_credits = set() if t.cut else {HOST}
    pl.load(t.run)
    pl.start(t.run, 2)
    pl.play(until=lambda: all(n == 2 for n in pl.arrived.values()))
    calm(pl)
    wait_stop(pl)
    pl.start(t.next_run(), 2)
    calm(pl)
    pl.release()
    pl.play()
    pl.finish()


@drill('core, copie in viaggio perse all\'avvio', '64 output lots, Q = 2, that need more lines than the ring and the buffer of the exchange have', 'the ring is freed before the second run', F=2)
def registers_written_between_two_runs(t):
    """The host reads late, and the last lots of a run are still inside when the machine stops. The host writes the state again and starts another run: the first lots must keep the values
    of the first run, because nobody has yet given back their credits"""
    p = Prog(F=2, state=False, inputs=0, words=40, outs=40, outputs=64)
    pl = t.play(p, times=QUIET)
    b, host, lines = pl.b, pl.party[HOST], p.lines[pl.mine[0]] + 1
    pl.load(t.run)
    host.cap = None if t.cut else 3 * (64 * lines - 8) - host.size       # room for less than three Vcycles of lots
    pl.start(t.run, 4)
    calm(pl)
    wait_stop(pl)
    first = t.run
    for q in range(p.words):
        b.put(C4.a_core(q % 9, C4.SP_REG, 20 + q // 9), 5000 + q)
    b.put(REG(B.M_N), 2)
    b.put(REG(B.M_START), t.next_run())
    b.wait(8000)
    host.cap, lots, last = None, sum(pl.arrived.values()), b.cycle
    while b.cycle - last < 20000:
        for m in host.read():
            last = b.cycle
            if m.lines:
                i = pl.by_number[HOST, m.lot]
                host.owed.append(p.lots[i]['at_from'])
                lots += 1
                if m.run == first:
                    expect((m.data[:p.words] == p.lot_words(i, m.k, *pl.at(m.k))).all(), 'silent', f'lot {i} of the first run, Vcycle {m.k}, arrives with the values of the second, a good CRC and {pl.errors() or "no error"}')
        host.flush()
        b.wait(20)
    expect(lots == 6 * len(pl.mine), 'stops', f'{lots} lots out of {6 * len(pl.mine)}')


@drill(['core, copie: attivo un ciclo dopo', 'core, host: comando vietato non segnalato'], 'any shape', 'the host writes 200 cycles after the stop')
def timing_write_when_it_stops(t):
    """one write in a core, at every moment around the stop: either it is refused, with error 0, or it is done. Never lost in silence"""
    pl = t.play(Prog())
    b = pl.b
    bad_program(pl, t.run, 'nothing')
    b.wait(300)
    wait_stop(pl)
    done = refused = 0
    for d in range(40, 130):
        a, v = C4.a_core(t.r.randrange(shape.CONF['NX'] * shape.CONF['NY']), C4.SP_REG, 700 + d), d + 1
        b.put(REG(B.M_ERR), 1)
        b.put(REG(B.M_START), t.next_run())
        b.wait(d + 300 if t.cut else d)
        b.put(a, v)
        b.wait(300)
        e, got = machine(b, B.M_ERR), b.get(a) == v
        done, refused = done + got, refused + (not got)
        expect(got != bool(e & 1), 'silent' if not e else 'mute', f'a write in a core {d} cycles after the start of a run: done {got}, error 0 {bool(e & 1)}')
    expect(t.cut or (done and refused), 'mute', f'{done} writes done and {refused} refused: the stop was not in the middle')


# ====================================================================== short periods, coincidences, programs that wait for nothing
@drill('core, consegna: apre gli ingressi un periodo dopo', 'Q of 2 at least', 'the machine goes on', F=2)
def inputs_of_the_next_vcycle(t):
    """the machine is in Vcycle 0 and waits for nothing but the state lots of the others: the input of Vcycle 1 must already go in, and its credit come back"""
    pl = t.play(Prog(F=2, words=2, inputs=2, outs=1, Q=3, deadline=400), times=QUIET)
    pl.load(t.run)
    pl.late = set() if t.cut else {i for i in pl.theirs if pl.p.lots[i]['type'] == 'stato'}
    pl.start(t.run, 3)
    loops(pl, 5000)
    n = pl.flying[inputs_of(pl)[0]]                                    # stopped in Vcycle 1, which wants the state of Vcycle 0: the input of Vcycle 2 is in
    expect(n == 0, 'times', f'the machine waits in Vcycle {machine(pl.b, B.M_J)}, and {n} inputs of the next Vcycle are still outside')


@drill('core, raccolta: fine del periodo e ultimo passo insieme', 'a program whose collection stays behind the cores by at least L cycles', 'the period is 100 cycles longer', F=2, long=True)
def end_of_the_period_at_every_distance(t):
    for slack in range(12):
        pl = t.play(Prog(F=2, state=False, words=504, inputs=2, outs=504, slack=slack + (100 if t.cut else 0)), times=QUIET)
        pl.round(t.run, 5)


@drill('core, agenda: due periodi avanti', 'Q = 4', 'the inputs are not still', F=2)
def program_that_waits_for_nothing(t):
    a_run(t, Prog(F=2, state=False, still=True, Q=4), 40, still=not t.cut)


@drill('ours, 16 bits of the position in the ring', 'any shape', 'fewer than 65,536 lines', F=2, long=True)
def more_than_65536_lines(t):
    a_run(t, Prog(**WIDE), 100 if t.cut else 460, times=QUIET, a=11)


# ====================================================================== floods
@drill('exchange, queue towards the delivery that overflows', '64 output lots, Q = 4', 'the credits come back as they are due', F=2)
def all_the_credits_at_once(t):
    """the messages all have the same length: the queue is written over with the same numbers, and in the end some are missing. 64 lots with 4 copies out: 256 credits, all legitimate, in 52 messages behind one bell only"""
    pl = t.play(Prog(F=2, state=False, inputs=0, words=8, outs=8, outputs=64, Q=4))                      # 5 credits each: they are read three times faster than they are handed over
    host = pl.party[HOST]
    pl.load(t.run)
    pl.keep_credits = set() if t.cut else {HOST}
    pl.start(t.run, 12)
    if not t.cut:
        for _ in range(2):
            pl.play(until=lambda: len(pl.kept[HOST]) == 256)
            calm(pl)
            kept, pl.kept[HOST] = pl.kept[HOST], []
            for z in range(0, 256, 5):
                lines = host.message(0, 0, 0, None, kept[z:z + 5])
                host.write(lines)
                host.tail = host.tail + 1 & MASK
            host.ring()
            pl.play(until=lambda: len(pl.kept[HOST]) >= 1)
    pl.release()
    pl.play()
    pl.finish()


@drill('exchange, queue towards the delivery that overflows', '48 output lots, Q = 4, and an input', 'the credits come back as they are due', F=2)
def credits_all_late_and_inputs_among_them(t):
    """192 credits, all legitimate, in 39 messages behind one bell, and two inputs among those: the lengths are different, and the one that is lost takes an input with it.
    The input was good when its CRC was looked at, and nobody looks again"""
    pl = t.play(Prog(F=2, state=False, inputs=32, words=32, outs=8, outputs=48, Q=4), times=QUIET)
    host, i, ahead = pl.party[HOST], inputs_of(pl)[0], [1 << 30 if t.cut else 3]
    pl.load(t.run)
    pl.max_ahead = lambda: ahead[0]
    pl.keep_credits = set() if t.cut else {HOST}
    pl.start(t.run, 6)
    if not t.cut:
        pl.play(until=lambda: len(pl.kept[HOST]) == 192)               # Vcycles 0-3 are out
        calm(pl)
        kept, pl.kept[HOST] = pl.kept[HOST], []
        behind = [(0, 0, 0, None, kept[z:z + 5]) for z in range(0, 192, 5)]
        for k, place in ((5, 39), (4, 12)):
            behind.insert(place, (pl.p.lots[i]['at_to'], t.run, pl.j0 + k, pl.p.lot_words(i, k, *pl.at(k)), ()))
        for m in behind:
            lines = host.message(*m)
            host.write(lines)
            host.tail = host.tail + len(lines) & MASK
        ahead[0] = 5
        pl.next[i] += 2
        pl.flying[i] += 2
        host.ring()
    pl.release()
    pl.play()
    pl.finish()


@drill('exchange, the reader does not go round the participants', '3 FPGAs', 'nobody floods')
def one_that_floods_the_others(t):
    """the first of the fakes keeps its ring full of messages (without credits): the others must be read all the same"""
    pl = t.play(Prog(), gap=10, times=QUIET, a=11)
    x = pl.party[pl.who[0]]

    def flood():
        x.look()
        room = max(0, x.room - 8)                                      # it leaves room for its own lots
        if room:
            for _ in range(room):
                x.write(x.message(0, 0, 0, None))
                x.tail = x.tail + 1 & MASK
            x.ring()
    pl.load(t.run)
    if not t.cut:
        flood()
        pl.b.wait(500)
        pl.before_loop = flood
    pl.start(t.run, 6)
    pl.play(patience=30000)
    pl.finish()


# ====================================================================== nothing to send, turned off
@drill('exchange, `idle` with credits still to send', 'any shape', 'the credits do not wait', F=2)
def idle_with_credits_waiting(t):
    """who only listens: its credits have no message to travel on, and wait for as long as register 7 says"""
    pl = t.play(Prog(F=2, state=False, only_in=(0, 1)))
    pl.b.set_reg(B.CADENCE, 48 | (64 if t.cut else 65535) << 16)
    pl.load(t.run)
    pl.start(t.run, 2)
    loops(pl, 8000)
    s, out = pl.b.reg(B.STATUS), sum(pl.flying.values())
    expect(bool(out) != t.cut, 'times', f'register 7 says to wait, and {out} credits have not come back')
    expect(not (out and s & B.IDLE), 'mute', f'{out} credits have not left, and the status says that there is nothing to send: {s:#x}')
    pl.b.set_reg(B.CADENCE, 48 | 64 << 16)
    pl.play()
    pl.finish()


@drill('exchange, `idle` with a bell still to ring', '8 FPGAs, and lots of more than 64 lines for the host', 'the host waits 2,000 cycles before turning off', F=8, long=True)
def timing_off_when_many_bells_wait_for_the_lines(t):
    """The host frees a full ring at last, and the lines leave all together: eight bursts wait for their data, and each bell waits for one of them to be over. In the same moment every other FPGA
    has got to a quarter of its ring, and a bell for each of them goes before the last one for the host. Turned off as soon as the status says that nothing is left, every lot must have been
    announced. The quarter is reached a moment before the ring is freed: which moment is a matter of cycles, and it goes by attempts"""
    for z in range(16):
        pl = t.play(Prog(F=8, state=False, inputs=0, words=4064, outs=4064, Q=4), times=MEASURED)
        b, host = pl.b, pl.party[HOST]
        pl.load(t.run)
        host.cap = 0
        pl.start(t.run, 8)
        calm(pl, 3000)
        others = [x for p, x in pl.party.items() if p != HOST]

        def empty(x, n):
            """messages without lots or credits"""
            for _ in range(n):
                x.write(x.message(0, 0, 0, None))
                x.tail = x.tail + 1 & MASK
            if n:
                x.ring()
        end = b.cycle + 3000 + t.r.randrange(1000)
        while b.cycle < end:                                           # one line less than a quarter that the real one has read and not given back
            for x in others:
                x.look()
                empty(x, max(0, x.size // 4 - 1 - (x.tail - x.freed & MASK)))
            b.wait(50)
        few = t.r.randrange(1, 6)
        for x in others:
            empty(x, few)
        b.wait(t.r.randrange(160, 330))
        host.cap = None
        host.read()
        host.ring()
        b.wait(t.r.randrange(240))
        for _ in range(5000):
            if b.reg(B.STATUS) & B.IDLE:
                break
        else:
            raise Seen('stops', f'attempt {z + 1}: the ring is free, and the status never says that nothing is left')
        b.wait(2000 if t.cut else 0)
        b.off()
        b.wait(4000)
        for _ in range(4):
            pl.loop()
        lost = {i: pl.end - x for i, x in pl.arrived.items() if x < pl.end}
        expect(not lost, 'mute', f'attempt {z + 1}: nothing left to send, said the status; turned off, and lots {lost} have never been announced: {pl.errors() or "no error"}')


@drill('exchange, message without a bell right after', 'any shape', 'the host waits for the repetition too')
def idle_and_then_off(t):
    """when the status says that there is nothing left to send the host turns off: everything must have been announced"""
    for _ in range(6):
        pl = t.play(Prog(), times=(50, 300, 200, 1, 0, 8, 0))            # what one FPGA writes is seen in the order in which it left
        b = pl.b
        pl.load(t.run)
        pl.start(t.run, 3)
        pl.play(until=lambda: all(n == 3 for n in pl.next.values()) and machine(b, B.M_STATE) == 0)
        b.wait(300)                                                    # the last credits get to the exchange
        for _ in range(4000):
            if b.reg(B.STATUS) & B.IDLE:
                break
            b.wait(1)
        else:
            raise Seen('mute', 'the machine has stopped and the exchange always has something to send')
        if t.cut:
            b.wait(6000)
        b.off()
        b.wait(3000)
        for _ in range(4):
            pl.loop()
        expect(pl.over(), 'mute', f'the status said that there was nothing left to send, and it was turned off: {pl.waiting()} never came')


@drill('exchange, turned off with messages in the queue: header of another one', 'any shape', 'there is no traffic', F=2, long=True)
def timing_off_in_the_middle_of_the_traffic(t):
    """at any moment: the messages already announced must be good (contract: the addresses already given get their data, the right ones)"""
    pl = t.play(Prog(F=2, state=False, inputs=0, words=8, outs=8, outputs=32, Q=2), times=(20, 60, 0, 1, 0, 4, 0))
    b = pl.b
    for _ in range(60):
        pl.load(t.run)
        pl.start(t.run, 2)
        b.wait(6000 if t.cut else 60 + t.r.randrange(500))
        b.off()
        b.wait(1000)
        for p, x in pl.party.items():
            x.read()
            expect(x.head == x.seen, 'stops', f'turned off, and one of the messages already announced to {p} is not good: it reads it again for ever')
        b.reset_cores()
        b.on()
        for x in pl.party.values():
            x.start()


@drill('exchange, turned off with messages in the queue: header of another one', '3 FPGAs: the header does not say for whom it is', 'the traffic is over', long=True)
def timing_off_while_a_state_goes_to_two(t):
    """the same words go to the two others, often at the same position of their rings: the header of the message for one of them is good for the other too, and says another number of lot"""
    pl = t.play(Prog(words=480, inputs=0), times=(20, 60, 0, 1, 0, 8, 0))
    b, bad = pl.b, None
    for d in range(430, 520):
        pl.load(t.run)
        pl.start(t.run, 1)
        b.wait(6000 if t.cut else d)
        b.off()
        b.wait(1000)
        for p, x in pl.party.items():
            for m in x.read():
                i = pl.by_number.get((p, m.lot))
                if m.lines:
                    expect(i is not None and (m.data[:pl.p.lots[i]['entries']] == pl.p.lot_words(i, 0, *pl.at(0))).all(), 'silent',
                           f'off {d} cycles after the start: {p} takes a good message for its lot number {m.lot}, that is not from {t.real}; {pl.errors() or "no error"}')
            if x.head != x.seen:
                bad = p
        b.reset_cores()
        b.on()
        for x in pl.party.values():
            x.start()
    expect(bad is None, 'stops', f'turned off, and one of the messages already announced to {bad} is not good')


@drill('exchange, credits taken while off', 'fewer than 41 lots leave from one FPGA', 'the exchange is on')
def credit_for_itself_while_off(t):
    """a line of the table of the arrivals that says that an input comes from this same FPGA: the only credit that does not go through the bus. The exchange is off when it is due: the
    machine must keep it until it is on again. Lot 40 does not exist: its count goes from 0 to -1"""
    pl = t.play(Prog())
    b, n = pl.b, pl.p.lots[inputs_of(pl)[0]]['at_to']
    pl.load(t.run)
    b.put(C4.a_macchina(C4.Z_ARRIVI, 2 * n + 1), pl.real | 40 << 8)
    pl.party[HOST].send(n, t.run, pl.j0, pl.p.lot_words(inputs_of(pl)[0], 0, None, 0))
    b.wait(3000)
    if not t.cut:
        b.off()
    pl.start(t.run, 1)
    b.wait(2000)
    if not t.cut:
        b.on()
    b.wait(1000)
    out = b.get(C4.a_macchina(C4.Z_PARTENZE, 2 * 40))
    expect(out == 7, 'mute', f'a credit given while the exchange was off is lost: the count of lot 40 is {out} instead of 7')


# ====================================================================== what only the shell can do
def bus_error_believed(what, sees):
    def one(t):
        pl = t.play(Prog(), times=(5, 105, 0, 1, 0, 8, 0))
        x, i = pl.party[HOST], inputs_of(pl)[0]
        pl.load(t.run)
        if what == 'line':                                             # the header at the end of 4 KB, the line after it: two reads
            for _ in range(63):
                x.send(0, 0, 0, None)
            pl.b.wait(4000)
        if not t.cut:
            pl.b.lie({'poll': 'polls', 'header': 'lines', 'line': 'lines at 4 KB'}[what])
        pl.b.wait(1000)
        before = pl.b.reg(B.RECEIVED)
        x.send(*((0, 0, 0, None) if what != 'line' else (pl.p.lots[i]['at_to'], t.run, pl.j0, pl.p.lot_words(i, 0, None, 0))))
        pl.b.wait(3000)
        got, e = pl.b.reg(B.RECEIVED) - before, pl.b.reg(B.ERRORS)
        expect(t.cut or e == 4, not_lit(e, 4), f'SLVERR on the reads: errors {e:#x} instead of 0x4')
        expect(got == t.cut, 'mute', f'a {what} that came with SLVERR has been believed: {got} messages taken')
    one.__name__ = f'bus_{what}_with_an_error'
    drill(sees, 'any shape', 'the bus gives no error')(one)


bus_error_believed('poll', 'exchange, a poll with SLVERR believed')
bus_error_believed('header', 'exchange, a header with SLVERR believed')
bus_error_believed('line', 'exchange, a line with SLVERR believed')


@drill('exchange, `idle` with a bell still to ring', 'any shape', 'the shell takes the addresses', F=2, long=True)
def bus_idle_with_a_bell_that_cannot_leave(t):
    """the shell stops taking addresses. If the status says that there is nothing left, everything has been given to the bus: turned off, and with the shell awake again, it must get there"""
    for z in range(40):
        n = z % 4 + 1
        pl = t.play(Prog(F=2, state=False, only_in=(0, 1), Q=4), times=(5, 60, 0, 1, 0, 8, 0))
        b = pl.b
        b.set_reg(B.CADENCE, 48 | 1 << 16)                             # each credit leaves alone
        pl.load(t.run)
        pl.start(t.run, n)
        b.wait(1000 + t.r.randrange(500))
        b.bus(aw_shut=int(not t.cut))
        pl.loop()
        b.wait(300)
        if machine(b, B.M_DONE) == n and b.reg(B.STATUS) & B.IDLE:
            b.set_reg(B.COMMAND, 0)
            b.bus(aw_shut=0)
            b.wait(2000)
            pl.party[HOST].read()
            back = pl.next[pl.theirs[0]] - pl.flying[pl.theirs[0]] + len(pl.party[HOST].got)
            expect(back == n, 'mute', f'nothing left to send, said the status, but the bus was still: turned off, {n - back} credits out of {n} never came')


@drill('exchange, WLAST out of place', 'any shape', 'the exchange is off: not even the bells are sent')
def bursts_that_the_shell_refuses(t):
    """a burst whose last beat is not where the length says: the AWS shell answers SLVERR (AXI4 Error Handling)"""
    pl = t.play(Prog(words=100, outs=100))
    if t.cut:                                                          # the bells are bursts too, and the shell refuses them
        pl.b.off()
        pl.b.wait(5000)
        return expect(not pl.errors(), 'stops', pl.errors())
    pl.round(t.run, 4)


@drill('exchange, the polls always go before the lines', 'any shape', 'the shell takes 32 reads at once')
def bus_few_reads_at_once(t):
    """the shell takes 2 reads at once, fewer than the polls can be, and the host asks for polls without a pause: the reads of lines must have their turn"""
    pl = t.play(Prog(), times=(100, 200, 0, 1, 0, 8, 0))
    pl.b.set_reg(B.CADENCE, 1 | 64 << 16)
    pl.b.wait(1000)
    pl.b.bus(reads=32 if t.cut else 2)
    pl.round(t.run, 8)


@drill('exchange, more than 8 polls', 'any shape', 'a look every 500 cycles')
def bus_bells_looked_at_without_a_pause(t):
    """the bells looked at in every cycle, and a memory that takes 200 cycles: 9 reads would be in flight. The IDs of the polls are 8, and the AWS shell does not support two reads in flight
    with one ID (AWS_Shell_ERRATA.md). What it does then is not written: this memory answers only one of the two, and `stopped` never comes"""
    pl = t.play(Prog(), times=(100, 200, 0, 1, 0, 8, 0))
    pl.b.set_reg(B.CADENCE, (500 if t.cut else 1) | 64 << 16)
    pl.round(t.run, 20)
    pl.b.set_reg(B.COMMAND, 0)
    pl.b.wait(20000)
    s, (n, text) = pl.b.reg(B.STATUS), pl.b.referee()
    expect(s & B.STOPPED and not n, 'stops', f'20,000 cycles after off the status is {s:#x}; the referee of the bus: {text}')


@drill('exchange, writes in flight without a limit', '64 output lots, Q = 4', 'the shell confirms the writes within 100 cycles', F=2, long=True)
def bus_confirmations_that_wait(t):
    """the shell takes every write and confirms them after 2,500 cycles. The counter of the writes in flight has 6 bits: with 64 in flight it says 0, and `stopped` comes too early. Which
    write is the last one before off is a matter of cycles: it goes by attempts"""
    for z in range(80):
        pl = t.play(Prog(F=2, state=False, inputs=0, words=8, outs=8, outputs=64, Q=4), times=(50, 100, 0, 1, 0, 8, 0))
        b, answer = pl.b, 100 if t.cut else 2500
        b.bus(answer=answer)
        pl.load(t.run)
        pl.start(t.run, 4)
        b.wait(250 + 2 * z)                                              # a write every 2 or 3 cycles: these are 64 in a row
        b.set_reg(B.COMMAND, 0)
        end = b.cycle + answer + 500
        b.wait(100)
        if b.reg(B.STATUS) & B.STOPPED:
            while b.cycle < end:
                expect(b.reg(B.STATUS) & B.STOPPED, 'mute', f'attempt {z + 1}: the status says `stopped`, and then that writes are in flight')


@drill('exchange, address of the bell aligned to 64 bytes', 'any shape, and the real FPGA not number 0', 'no bell is rung, or the real FPGA is number 0', blind=(0,))
def bus_address_of_the_bell(t):
    """the AWS shell wants the address of the first byte written (AWS_Shell_ERRATA.md). What it does with another one is not written: here it refuses it, SLVERR"""
    pl = t.play(Prog())
    if not t.cut or t.real == 0:
        pl.round(t.run, 4)


@drill('exchange, `rx_pronto` ignored at the output', 'CROSSING = 1; input lots of 248 lines in all (Q copies), more than what the queue of the crossing can hold while it empties', 'one copy at a time', F=2)
def clocks_more_lines_than_the_queue_holds(t):
    """the lines of the inputs come out of the exchange one per cycle, and the cores take 4 in 5 cycles: the queue between them fills, and the exchange must wait"""
    pl = t.play(Prog(F=2, state=False, words=270, outs=270, inputs=1980, Q=4), times=(5, 10, 0, 1, 0, 8, 0))
    i, limit = inputs_of(pl)[0], [0]

    def four_at_a_time():                                              # when the last four have been used, all together
        if not pl.flying[i]:
            limit[0] = pl.next[i] + 3
        return pl.arrived[pl.mine[0]] if t.cut else limit[0]
    pl.max_ahead = four_at_a_time
    pl.round(t.run, 48)


@drill('exchange, queue towards itself without margin', 'CROSSING = 1 with the cores at half the clock of the exchange; lots for itself behind outputs that wait for a full ring, and 186 lines of inputs',
       'the ring has always room', F=2)
def clocks_half_lots_for_itself_behind_a_full_ring(t):
    """The ring of the host is full, and behind the lots for the host wait those for itself, up to the queue of the crossing. Then the inputs come, faster than the cores take them, and the
    ring is freed: the lines for itself come out one per cycle, and have to wait. With the cores at 4/5 the queue gets to its 16 places, and no more: nothing happens.
    One word of each of those lines goes in a mailbox that no core reads, and the host looks at it at the end: the machine does not check that a lot has all its lines"""
    for wait in range(350, 951, 100):                                  # how long the inputs take to fill the queue towards the cores depends on the memory: 400 cycles with a quick one, 650 with that of the board
        pl = t.play(Prog(F=2, state=False, words=352, outs=352, inputs=1980, outputs=31, Q=3), times=(5, 10, 0, 1, 0, 8, 0))
        b, host, lines = pl.b, pl.party[HOST], pl.p.lines[pl.mine[0]]
        mine = pl.mine[12:17]                                              # the ring and the buffers fill with 89 lots for the host: three Vcycles of 26, and 11
        pl.load(t.run)
        steps, last = len(pl.car.consegna[pl.real]), shape.LIM['CP'] - 1
        lots_for_itself(pl, mine, lines, steps)
        place = [(i, line, n % 9, last - n // 9) for n, (i, line) in enumerate((i, line) for i in mine for line in range(lines))]       # lot, line, core, mailbox
        for n, (_, line, core, post) in enumerate(place):
            for part in range(4):                                          # one step: word 0 of the line
                b.put(C4.a_macchina(Z.Z_CONSEGNA, 4 * (steps + n) + part), 0 if part else line | (1 | core << 1 | post << 12) << 10)
        host.cap = None if t.cut else 0
        pl.start(t.run, 5)
        calm(pl)
        pl.strays(3)                                                       # three copies of an input, and nobody takes them
        b.wait(wait)
        host.cap = None
        pl.play()
        pl.finish()
        b.wait(3000)
        k = 3                                                              # the Vcycle in which it has stopped; its mailboxes are not written again
        got = b.dump([C4.a_core(core, C4.SP_CTL, C4.CTL_CAS + 2 * post + k % 2) for _, _, core, post in place])
        bad = [f'lot {i}, line {line}: {int(x) & 0xFFFF} instead of {want}' for x, (i, line, _, _) in zip(got, place) if int(x) & 0xFFFF != (want := int(pl.p.lot_words(i, k, *pl.at(k))[32 * line]))]
        if bad:
            pl.wrong(f'every lot for the host is right, the machine has stopped where it must and lights no error, but in the lots to itself of Vcycle {k} {len(bad)} words are wrong: {"; ".join(bad[:3])}')
        out = [out_of(pl, i) for i in mine]
        expect(not any(out), 'stops', f'credits for lots to itself that are missing: {out}, {pl.errors()}')

# ====================================================================== things that only change when something happens
@drill('exchange, bells repeated every 256 cycles and not 512', 'any shape', 'nobody waits')
def bells_repeated_every_512_cycles(t):
    pl = t.play(Prog())
    a, c = pl.b.reg(B.BELLS), pl.b.cycle
    pl.b.wait(0 if t.cut else 51200)
    n, c = pl.b.reg(B.BELLS) - a, pl.b.cycle - c
    expect(abs(n - c / 512) <= 2, 'times', f'{n} bells in {c} cycles without traffic, one every 512 is {c // 512}')


@drill('exchange, cadence of register 7 ignored', 'any shape', 'the cadence is 48')
def bells_looked_at_every_65535_cycles(t):
    pl = t.play(Prog(), times=QUIET)
    pl.b.set_reg(B.CADENCE, 65535 | 64 << 16)
    pl.b.wait(1000)
    if t.cut:
        pl.b.off()
        pl.b.set_reg(B.CADENCE, 48 | 64 << 16)
        pl.b.on()
        for x in pl.party.values():
            x.start()
    pl.party[HOST].send(0, 0, 0, None)
    pl.b.wait(3000)
    n = pl.b.reg(B.RECEIVED)
    expect(n == t.cut, 'times', f'register 7 says one look every 65,535 cycles, and a message has been taken within 3,000')


@drill('exchange, wait of register 7 ignored', 'any shape', 'the wait is 64', F=2)
def credits_that_wait_65535_cycles(t):
    pl = t.play(Prog(F=2, state=False, only_in=(0, 1)), times=QUIET)
    pl.b.set_reg(B.CADENCE, 48 | (64 if t.cut else 65535) << 16)
    pl.load(t.run)
    pl.start(t.run, 2)
    loops(pl, 8000)
    out = sum(pl.flying.values())
    expect(out == (0 if t.cut else 2), 'times', f'register 7 says that a credit waits 65,535 cycles for a message, and {2 - out} of 2 are back within 8,000')


@drill(['exchange, `head` given back at half a ring and not at a quarter', 'exchange, `head` given back only with the repetition'], 'any shape', 'the host sends less than a quarter of a ring')
def ring_given_back_at_a_quarter(t):
    """a quarter of a ring of messages: `head` must come back at once, and not with one of the repeated bells (one every 1,536 cycles for each participant)"""
    pl = t.play(Prog(), times=(20, 40, 0, 1, 0, 8, 0))
    x, waits = pl.party[HOST], []
    for _ in range(41):
        x.look()
        base = x.freed
        for _ in range(x.size // 4 - (1 if t.cut else 0)):
            x.write(x.message(0, 0, 0, None))
            x.tail = x.tail + 1 & MASK
        x.ring()
        begin = pl.b.cycle
        while (x.freed - base) & MASK < x.size // 4 and not t.cut:
            pl.b.wait(20)
            x.look()
            expect(pl.b.cycle - begin < 20000, 'stops', 'the ring never comes back')
        waits.append(pl.b.cycle - begin)
        pl.b.wait(t.r.randrange(1500))
        x.read()
    middle = sorted(waits)[len(waits) // 2]                            # a repeated bell in the middle takes a part, and then the rest waits for the next one
    more = middle - min(waits)                                         # the least is what the memory takes, whatever memory it is
    expect(more < 350, 'times', f'`head` given back {middle} cycles after a quarter of the ring, half of the times more than that, and {more} more than the quickest')
