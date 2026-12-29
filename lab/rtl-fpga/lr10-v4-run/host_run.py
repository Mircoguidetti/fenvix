"""P4 of docs/rtl-fpga/lr10-v4-run/PIANO.md: a program without the lane, loaded and run by the real host program (`host-v4/`, with its loader in C) on the machines of
`host-v4/machines/model.cpp`: 8 FPGAs, each one at its own pace, batches and credits with random delays.

    python host_run.py NAME WORDS.hex TRACE STATE --cycles N [--seed 1] [--piece 1000]

NAME: the files of `multi-fpga/compile_multi.py`. TRACE and STATE: written by `run_v4 --cycles N` for the same program. The chip is FnxTop: WORDS.hex goes in through its
load port, one batch of inputs for each cycle. The outputs have to be those of TRACE at every cycle, the state by name after N cycles that of STATE. The machine
compares what the loader has written with `core-v4/modello/carica4.py` before the first run. The outputs are looked at one piece after the other: a wrong one says its cycle.
"""
import argparse
import os
import random
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'host-v4', 'tests'))
import chip  # noqa: E402
import runs  # noqa: E402
from chip import lib  # noqa: E402

sys.path.insert(0, HERE)
from common import read_program, state_of, stimulus  # noqa: E402

PACES = ((1, 1, 1), (50, 8, 1), (400, 8, 0), (400, 100, 1))              # journeys (at most), steps between two calls of the host, does an FPGA go on up to the appointment that is missing


class Bench:
    def __init__(self, info, inputs, trace):
        places = lambda scope: [(x['name'], x['place'], lib.words(x['w'])) for x in info if x['scope'] == scope]
        self.ins, self.outs, self.inputs, self.trace, self.next, self.error = places(lib.INPUT), places(lib.OUTPUT), inputs, trace, 0, None
        self.names = next(trace).split()[2:]
        assert sorted(self.names) == sorted(n for n, _p, _w in self.outs), 'the trace has other outputs'
        self.F = lib.F_GROUP(self.guarded(self.put)), lib.F_BENCH_OUTPUTS(self.guarded(self.get))
        self.struct = lib.Bench(x=None, inputs=self.F[0], outputs=self.F[1], reactive=0)

    def guarded(self, fn):
        def g(_x, *a):
            try:
                fn(*a)
                return 0
            except BaseException as e:                          # noqa: BLE001  (an exception does not cross C)
                self.error = self.error or f'{type(e).__name__}: {e}'
                return 1
        return g

    def put(self, k, val):
        v = self.inputs(k)
        for n, p, w in self.ins:
            for i in range(w):
                val[p + i] = v[n] >> 32 * i & 0xffffffff

    def get(self, k, val):
        assert k == self.next, f'outputs of cycle {k}, not {self.next}'
        self.next += 1
        row = next(self.trace).split()
        want = dict(zip(self.names, (int(x, 16) for x in row[2:]), strict=True))
        assert int(row[0]) == k, f'the trace has cycle {row[0]}, not {k}'
        got = {n: sum(val[p + i] << 32 * i for i in range(w)) for n, p, w in self.outs}
        assert got == want, f'DIFFERENT, cycle {k}: {[(n, hex(got[n]), hex(want[n])) for n in want if got[n] != want[n]][:4]}'


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for n in ('name', 'words', 'trace', 'state'):
        a.add_argument(n)
    a.add_argument('--cycles', type=int, required=True)
    a.add_argument('--seed', type=int, default=1)
    a.add_argument('--piece', type=int, default=1000)
    x = a.parse_args()
    t0, r = time.time(), random.Random(f'host {x.seed}')
    say = lambda s: print(f'{time.time() - t0:6.0f} s  {s}', flush=True)
    doc, words = read_program(x.name)
    p = chip.Program('FnxTop', doc, words, {})
    say(f'{doc["F"]} FPGAs, {doc["vcpl"]} cycles, accepted by the loader in Python')
    m = runs.Machine(r, doc['F'], p.sizes(), 3600 * 10 ** 9)
    rt = lib.Rt(x.name, m.backend)
    m.program(p)
    rt.load()
    m.check()
    say('loaded by the host program')
    with open(x.trace, encoding='ascii') as trace:
        b, seen = Bench(rt.info, stimulus(x.words), trace), []
        while rt.cycle() < x.cycles:
            pace = PACES[len(seen) % len(PACES)]
            runs.SO.model_pace(m.m, *pace)                      # the pace of each FPGA is new too
            n = min(x.piece, x.cycles - rt.cycle())
            code, done, *_ = rt.run(n, 0, b.struct)
            if b.error or (code, done) != (0, n):
                sys.exit(f'{b.error or ""} code {code}, {done} cycles of {n}: {lib.L.fnxrt_error(rt.r).decode()} {m.wrong()}')
            m.check()
            seen.append(pace)
            if len(seen) % 10 == 1:
                say(f'{rt.cycle()} cycles')
    assert b.next == x.cycles
    registers, memories = state_of(doc, x.state)
    wrong = [n for n, v in registers.items() if rt.read(lib.STATE, n) != v]
    for n, v in memories.items():
        got = rt.read(lib.STATE, n, 0, len(v))
        wrong += [n] * ((got if isinstance(got, list) else [got]) != v)
    if wrong:
        sys.exit(f'DIFFERENT after {x.cycles} cycles: {len(wrong)} registers and memories, for example {wrong[:4]}')
    rt.close()
    m.close()
    say(f'EQUAL: outputs at every one of {x.cycles} cycles, then {len(registers)} registers and {len(memories)} memories by name ({sum(map(bool, registers.values()))} and '
        f'{sum(map(any, memories.values()))} not zero); {len(seen)} runs, delays with seed {x.seed}')


if __name__ == '__main__':
    main()
