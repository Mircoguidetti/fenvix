"""How long the status says `idle` while a bell is still to ring (fault "`idle` with a bell still to ring"), with the memory of the host as it was measured on the board: the reason of an
exception in check.py. Programs at random; the host, and often the others, free a full ring at last, and the status is read in every cycle that the bus allows, on the right circuit and on
the broken one. Usage: false_idle.py [programs, 160]"""
import concurrent.futures
import random
import sys

import board as B
from board import HOST
from drills import MEASURED, Prog, Trial, calm

FAULT = 'exchange, `idle` with a bell still to ring'


def status(seed, fault):
    r = random.Random(seed)
    F, words, outputs, vcycles = r.choice((2, 3, 3)), 32 * r.randrange(5, 37) - r.randrange(30), r.randrange(1, 7), r.choice((2, 3, 4, 6))
    t = Trial('idle_and_then_off' if F == 3 else 'idle_with_credits_waiting', fault=fault, seed=seed, run=32759)
    pl = t.play(Prog(F=F, state=F == 3 and words <= 600, inputs=0, words=words, outs=words, outputs=outputs, Q=4), times=MEASURED)
    pl.load(t.run)
    full = [pl.party[p] for p in pl.who if p == HOST or r.random() < 0.7]
    for x in full:
        x.cap = 0
    pl.start(t.run, vcycles)
    calm(pl)
    for x in full:
        x.cap = None
        x.read()
        x.ring()
    out, end = [], pl.b.cycle + 5000
    while pl.b.cycle < end:
        out.append((pl.b.cycle, pl.b.reg(B.STATUS) & B.IDLE))
    return out


def longest(seed):
    """cycles, counted up to the read after the last one that is wrong"""
    best, since, right = 0, None, status(seed, None)
    for (c, broken), (same, good) in zip(status(seed, FAULT), right):
        assert c == same
        if broken and not good:
            since = c if since is None else since
        elif since is not None:
            best, since = max(best, c - since), None
    return best


if __name__ == '__main__':
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 160
    with concurrent.futures.ProcessPoolExecutor(4) as e:
        found = sorted(e.map(longest, range(1, n + 1)), reverse=True)
    print(f'{n} programs: `idle` is false for at most {found[0]} cycles, and in {sum(x > 0 for x in found)} programs for at least one read')
