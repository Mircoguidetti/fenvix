"""Programs, traffic and moments taken at random, always within the contract (but for the 1 ms between off and on, rule 7.3 of SCAMBIO.md, that here is much shorter): a search for faults that do worse than their own drill shows. Nobody chose these runs looking at a fault.

A storm goes on for a few rounds. In each one: a program of family.py of any shape, other times for the bus, another register 7, some of the others who do not free their ring for a while, or who
send messages without lots, and runs of any length one after the other. Then one of: more runs at once; the exchange turned off
when the status says that nothing is left; turned off in the middle. After these two it is on again, with the cores reset and another program on the same board.

Usage: storm.py results.jsonl [--seeds 6] [--processes 3] --out storms.jsonl: on the right circuit, and on every fault that in those results is never a wrong value in silence"""
import argparse
import concurrent.futures
import json
import random
import time

import board as B
import drills
import run_drills
from board import HOST
from drills import MASK, Play, Prog, calm, drill, expect, loops, machine, wait_stop

STORMS = {}
AT_LEAST = 6                                                          # seeds of each storm for each fault


def any_program(r, F):
    state = r.random() < 0.5 and F < 8
    words = r.choice((2, 3, 9, 33, 64, 200, 480) if state else (2, 9, 33, 200, 480, 1056, 1184))
    inputs = r.choice((0, 1, words // 2, words, words))
    split = r.choice([z for z in (1, 1, 2, 4, 8) if z <= max(1, inputs)])
    only_in = tuple(range(F)) if not state and inputs and r.random() < 0.2 else ()
    return dict(F=F, state=state, words=words, inputs=inputs, split=split if inputs else 1, outs=max(1, r.choice((1, words // 3, words))), outputs=r.choice((1, 1, 2, 4)), only_in=only_in, Q=r.choice((2, 3, 4) if state else (1, 2, 4)))


def any_times(r):
    near = r.choice((5, 50, 300))
    return near, near + r.randrange(1, 200), r.choice((0, 0, 100)), 1, 0, r.choice((8, 8, 4, 2)), 0


def empty(b, r, x):
    """messages without lots or credits, as many as the ring of the real one can take: when it has read a quarter of a ring it must say so"""
    x.look()
    for _ in range(min(r.choice((5, 126, 130, 300)), x.size - 1 - (x.tail - x.freed & MASK))):
        x.write(x.message(0, 0, 0, None))
        x.tail = x.tail + 1 & MASK
    x.ring()


def round_(t, r, F):
    prog = Prog(**any_program(r, F))
    pl = t.play(prog, times=any_times(r), a=r.choice((9, 9, 11)))
    b = pl.b
    pl.gap = r.choice((5, 20, 100, 400))
    b.set_reg(B.CADENCE, r.choice((1, 48, 48, 500)) | r.choice((1, 64, 64, 3000)) << 16)
    for part in range(r.choice((1, 2, 3))):
        if part == 0:
            pl.load(t.next_run())
        runs = r.choice((1, 2, 4))
        for i in range(runs):
            pl.start(t.run if i == 0 and part == 0 else t.next_run(), r.choice((1, 2, 3, 7, 20)))
            shut = [p for p in pl.who if r.random() < 0.3]             # they read, and do not say so
            for p in shut:
                pl.party[p].cap = r.choice((0, 0, 40))
            if shut:
                loops(pl, r.choice((2000, 10000, 30000)))
                for p in shut:
                    pl.party[p].cap = None
            for x in pl.party.values():
                if r.random() < 0.2:
                    empty(b, r, x)
            pl.play()
            wait_stop(pl)
        pl.finish()
        how = r.choice(('at once', 'idle', 'middle'))
        if how == 'at once':
            continue
        if how == 'idle':                                              # one more run: as soon as nothing is left, off. All that has left must have been announced
            n = r.choice((1, 2, 4))
            pl.start(t.next_run(), n)
            shut, flood = r.random() < 0.6, r.random() < 0.5
            if shut:
                pl.party[HOST].cap = 0
                calm(pl)
                for x in pl.party.values():
                    if flood:
                        empty(b, r, x)
                pl.party[HOST].cap = None
                pl.party[HOST].read()
                pl.party[HOST].ring()
                b.wait(r.randrange(300))
            for _ in range(3000):
                if machine(b, B.M_STATE) == 0 and b.reg(B.STATUS) & B.IDLE:
                    break
                if not pl.loop() and pl.b.cycle % 7 == 0:
                    b.wait(1)
            else:
                raise drills.Seen('stops', 'the status never says that nothing is left')
            b.off()
            b.wait(3000)
            for _ in range(4):
                pl.loop()
            lost = {i: pl.end - x for i, x in pl.arrived.items() if x < pl.end}
            expect(not lost, 'mute', f'the status said that nothing was left; turned off, and lots {lost} have never been announced')
        else:
            pl.start(t.next_run(), 7)
            loops(pl, r.randrange(100, 6000))
            b.off()
        b.reset_cores()
        b.on()
        prog = Prog(**any_program(r, F))
        t.programs += [prog.how] * (prog.how not in t.programs)
        pl, gap = Play(b, prog), pl.gap
        pl.gap = gap
        pl.load(t.next_run())


def storm(name, F):
    def one(t):
        r = random.Random(f'storm {t.seed} {F}')                       # the same storm for every fault
        for _ in range(3):
            round_(t, r, F)
    one.__name__ = name
    drill((), 'any shape', '', F=F)(one)
    STORMS[name] = one


storm('storm_two', 2)
storm('storm_three', 3)
storm('storm_eight', 8)


def jobs(faults, seeds):
    for f in (None, *faults):
        for name, s in STORMS.items():
            for seed in range(1, seeds + 1):
                yield 'storm', name, f, seed % s.F, seed, run_drills.STARTS[seed // s.F % 2]


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('results')
    p.add_argument('--seeds', type=int, default=AT_LEAST)
    p.add_argument('--processes', type=int, default=3)
    p.add_argument('--out', required=True)
    a = p.parse_args()
    with open(a.results, encoding='utf-8') as f:
        silent = {x['fault'] for x in map(json.loads, f) if x['kind'] == 'faults' and x['seen'] == 'silent'}
    begin = time.time()
    with concurrent.futures.ProcessPoolExecutor(a.processes) as e, open(a.out, 'w', encoding='utf-8') as out:
        for x in e.map(run_drills.one, jobs([f for f in B.HIDDEN if f not in silent], a.seeds)):
            out.write(json.dumps(x, ensure_ascii=False) + '\n')
            print('BAD' if not x['fault'] and (x['seen'] or x['referee']) else 'ok ', x['drill'], f'[{x["fault"]}] real {x["real"]} seed {x["seed"]} run {x["run"]}:', f'{x["seen"]}: {x["text"][:170]}' if x['seen'] else 'nothing seen',
                  x['referee'] or '' if not x['fault'] else '', f'({x["cycles"]} cycles, {x["seconds"]} s)', flush=True)
    print(f'{time.time() - begin:.0f} s')
