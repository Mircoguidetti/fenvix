#!/usr/bin/env python3
"""Bits 71:64 of a word of program on their way from the host (docs/rtl-fpga/rich-instructions/CONTRATTO.md §4): they are written first, at the address of the word with bit 17,
and wait in the core for the other 64. They must go into that word only, and into none if the load breaks off in between. The whole machine in Verilator, with the lane.
   high_bits.py [--processes 4]           rc 1 if a word is not the one that was written, or a fault is not seen"""
import argparse
import multiprocessing
import os
import random
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.dont_write_bytecode = True
sys.path[:0] = [os.path.join(LAB, 'lane-circuit')]
import prove5 as P  # noqa: E402

C4, rtl4 = P.C4, P.rtl5.rtl4
CORE, MACHINE = 'fnx4_core.sv', 'fnx4_macchina.sv'
FAULTS = {
    'the reset leaves the bits': (MACHINE, "d_core <= rst ? '1 : va_core;", "d_core <= rst ? '0 : va_core;"),
    'the reset writes': (MACHINE, 'd_we <= h_we && !rst;', "d_we <= h_we || rst;"),
    'another access leaves the bits': (CORE, "? h_wd[7:0] : 8'd0;", '? h_wd[7:0] : high;'),
    'a read of the high bits is a write of them': (CORE, "(SPLIT && h_we && h_sp == 2'd2 && h_off[17])", "(SPLIT && h_sp == 2'd2 && h_off[17])"),
    'a write in another space': (CORE, "(SPLIT && h_we && h_sp == 2'd2 && h_off[17])", '(SPLIT && h_we && h_off[17])'),
    'the high bits are written into the word too': (CORE, "h_sp == 2'd2 && !(SPLIT && h_off[17])) im[", "h_sp == 2'd2) im["),
    'the high bits are never read': (CORE, 'q_high <= SPLIT && h_off[17];', "q_high <= 1'b0;"),
}


def proof(conf, seed=1):
    """what is wrong first, or None"""
    r = random.Random(f'high bits {seed}')
    doc, ist, _n = P.dense5.generate(seed, **P.shape(conf), cycles=60)
    m = P.machine(P.V5.Programma(doc, *ist), conf, seed)
    n = conf['NX'] * conf['NY']
    low, high = (lambda c, i: C4.a_core(c, C4.SP_PROG, i)), (lambda c, i: C4.a_core(c, C4.SP_PROG, i | 1 << 17))
    wide = conf['L'] >= 5

    def wrong(what, c, i, word, top):
        got = m.leggi_host(0, high(c, i)), m.leggi_host(0, low(c, i))
        return None if got == (top if wide else 0, word) else f'{what}: core {c} word {i}: {got[0]:x} {got[1]:x}, not {top:x} {word:x}'
    for c in range(n):
        i, j = r.sample(range(4096), 2)
        a, b, d = (r.getrandbits(64) for _ in range(3))
        x, y = r.randrange(1, 256), r.randrange(1, 256)
        other = (c + 1) % n
        m.scrivi_host(0, [(high(c, i), x | r.getrandbits(56) << 8), (low(c, i), a), (low(c, j), b)])
        said = wrong('both halves', c, i, a, x) or wrong('the low half alone, right after', c, j, b, 0)
        m.scrivi_host(0, [(high(c, j), y)])                 # the word that was there does not change
        said = said or (None if m.leggi_host(0, low(c, j)) == b else f'the high half alone changes the word: core {c} word {j}')
        m.scrivi_host(0, [(low(c, j), d)])                  # the read came in between
        said = said or wrong('a read between the halves', c, j, d, 0)
        m.scrivi_host(0, [(high(c, i), x), (C4.a_core(c, C4.SP_REG, 300), 5), (low(c, i), d)])
        said = said or wrong('a write of a register between the halves', c, i, d, 0)
        m.scrivi_host(0, [(C4.a_core(c, C4.SP_REG, 300) | 1 << 17, 0xFF), (low(c, i), a)])
        said = said or wrong('a write in another space, with bit 17', c, i, a, 0)
        m.scrivi_host(0, [(high(c, i), x), (high(other, j), y), (low(c, i), b), (low(other, j), a)] if n > 1 else [(high(c, i), x), (low(c, i), b)])
        said = said or wrong('two cores, one inside the other', c, i, b, x) or (n > 1 and wrong('two cores, one inside the other', other, j, a, y) or None)
        m.leggi_host(0, high(c, i))
        m.scrivi_host(0, [(low(c, i), d)])
        said = said or wrong('a read of the high half before the low one', c, i, d, 0)
        if said:
            return said
    words = [(c, r.randrange(4096), r.getrandbits(64)) for c in range(n)]
    registers = [(C4.a_core(c, C4.SP_REG, x), r.getrandbits(17)) for c in range(n) for x in range(32)]      # a write in the reset would go to the place of the last command
    m.scrivi_host(0, registers)
    for c, i, w in words:                                    # a load that breaks off in every core, then a reset, then the program of somebody else
        m.scrivi_host(0, [(high(c, i), 0), (low(c, i), w), (high(c, i), 0xFF)])
    m._bene(m.so.b4_azzera(m.b, 1))
    for c, i, w in words:
        said = None if m.leggi_host(0, low(c, i)) == w else f'the reset changes core {c} word {i}'
        if said:
            return said
    for at, v in registers:
        if m.leggi_host(0, at) != v:
            return f'the reset changes the register at {at:x}'
    for c, i, w in words:
        m.scrivi_host(0, [(high(c, i), 0xFF)])
    m._bene(m.so.b4_azzera(m.b, 1))
    for c, i, w in words:
        m.scrivi_host(0, [(low(c, i), w ^ 1)])
    for c, i, w in words:
        said = wrong('a reset between the halves', c, i, w ^ 1, 0)
        if said:
            return said
    m.ricarica()                                             # and a program of today, loaded after all this, still works
    P.P4.corse(m, r, seed, 3)
    return None


def one(job):
    name, conf = job
    with tempfile.TemporaryDirectory() as d:
        if name:
            rtl4.RTL, rtl4.motore4.CARTELLA = os.path.join(d, 'rtl'), os.path.join(d, 'built')
            shutil.copytree(os.path.join(LAB, 'core-v4', 'rtl'), rtl4.RTL)
            file, old, new = FAULTS[name]
            path = os.path.join(rtl4.RTL, file)
            with open(path, encoding='utf-8') as f:
                text = f.read()
            assert text.count(old) == 1, (name, text.count(old))
            with open(path, 'w', encoding='utf-8') as f:
                f.write(text.replace(old, new))
        try:
            return name, conf, proof(conf)
        except (rtl4.DifferenzaRTL, AssertionError) as e:
            return name, conf, f'{type(e).__name__}: {str(e)[:200]}'


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--processes', type=int, default=4)
    a = a.parse_args()
    small = P.CONF[0]
    bad = 0
    with multiprocessing.get_context('spawn').Pool(a.processes, maxtasksperchild=1) as pool:
        for name, conf, said in pool.imap_unordered(one, [(None, c) for c in P.CONF[:3]] + [(f, small) for f in FAULTS], chunksize=1):
            good = bool(said) == bool(name)
            bad += not good
            print('ok   ' if good else 'WRONG', f'{name}: {said or "not seen"}' if name else f'{conf["NX"]} x {conf["NY"]} cores, {conf["L"]} stages: {said or "every word is the one written"}', flush=True)
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main())
