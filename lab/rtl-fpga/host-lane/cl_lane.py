"""Proof 4 of docs/rtl-fpga/host-lane/PIANO.md: the sequences of `host-v4/tests/cl.py` on the whole CL in Verilator with the lane on, reached only through the
ports of the shell. The programs of a sequence, up to three one after the other on the same machine, have the lane on all, some or none of the FPGAs, or are of
isa 4. After each load of the first one an old lane is written through the port, which works at every cycle, with all its registers full; the next load, without
a reset, must leave nothing of it.

Usage: python3 cl_lane.py [--sequences 100] [--first 0] [--steps 10] [--processes 4] [--one]"""
import os
import random
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import chip5  # noqa: E402
import cl  # noqa: E402  (of host-v4/tests)
from programs5 import K, V5  # noqa: E402

# the lane that is built has Lf = Sc = 4 (fnx4_sizes.vh), the bridge counts on DT = 2
CONFS = [dict(NX=4, NY=3, L=5, Lf=4, Sc=4, DP=3, DT=2), dict(NX=3, NY=2, L=7, Lf=4, Sc=4, DP=3, DT=2, CN=2, XF=256), dict(NX=2, NY=2, L=14, Lf=4, Sc=4, DP=2, DT=2)]
OLD = 16                                                        # words of each slot of the old lane


def program(seed, r, conf):
    return cl.with_sizes(chip5.life(seed, r, [conf]), conf)


def old_lane(s):
    """the lane of a program before, where there has been no reset"""
    p, m = s.c.p, s.f
    base = p.NX * p.NY << 20
    for f in range(p.F):
        for slot in range(8):
            words = [K.codifica(V5.TAB, 'SET', rd=2048 + 256 * slot + i, v=0xA500 + i, u=0) for i in range(OLD)]
            m.write(f, base | 2 << 18 | slot << 13, [w >> 64 * h & (1 << 64) - 1 for w in words for h in (0, 1)])
        m.write(f, base, [1 << 16 | 0x5A5A] * 4096)
        m.write(f, base | 3 << 18 | 32, [OLD] * 8)
        assert m.read(f, base | 2 << 18, 1)[0] and list(m.read(f, base | 3 << 18 | 32, 8)) == [OLD] * 8 and m.read(f, base | 4095, 1)[0] == 1 << 16 | 0x5A5A, 'the old lane is not there'
    before = m.resets
    s.load()
    assert m.resets == before, 'a reset, and the old lane would have gone away by itself'
    s.check_same()
    s.run(3)
    s.check_same()
    assert not (t := m.same(s.ref, always=True)), t
    s.tally['an old lane under a program ' + ('with the lane' if getattr(s.c.car, 'lanes', None) else 'of isa 5 without lanes' if s.c.doc['isa'] == 5 else 'of isa 4')] += 1


def limits(registers, slots):
    """the lane of the circuit has so many registers and so many lengths, each a place of its own, and not one more"""
    conf, r = CONFS[2], random.Random(1)
    p, sizes = program(1, r, conf)
    m = cl.Machine(r, p.p.F, sizes, all_=p.p.F, lead=0)
    base = conf['NX'] * conf['NY'] << 20
    with tempfile.TemporaryDirectory(prefix='host-v4-') as folder:
        s = cl.Scenario(1, r, p, m, folder)

        def own(a, n):
            values = [i + 1 for i in range(n)]
            m.write(0, a, values)
            return list(m.read(0, a, n)) == values
        for what, a, n in ('registers', base, registers), ('slots', base | 3 << 18 | 32, slots):
            assert own(a, n), f'the lane has not {n} {what}'
            assert not own(a, n + 1), f'the lane has more than {n} {what}'
        s.close()
        m.close()


def sequence(seed, steps):
    return cl.sequence(seed, steps, program, CONFS, 3, old_lane)


if __name__ == '__main__':
    sys.exit(cl.main(sequence))
