"""How many cycles lr10 needs with richer instructions: the schedule of `../multi-fpga`, used from outside, on the program after `fuse`.

    python measure.py CHIP.fnx --partition SPLIT.json --torus 18x17 --lane --seed 1 --work FOLDER [--exchange 1919 2700] [--processes 3] [--only plain rich]

Kinds: `plain`, the instructions of today (the cycles have to be those of `multi-fpga/github/results/`); `rich`, the new ones everywhere; with the lane also
`rich-cores`, the new ones only in the normal cores. Placement, deadlines, schedule, registers and batches are those of `compile_multi.py`. The words
of the program are written without what is new in them, only to pass through the loader, which checks registers, times, lengths and batches. Each finished schedule goes through `rich.check_schedule`, and each fused
program is compared with the one before on random values. One line RESULT for each kind and exchange.
"""
import argparse
import collections
import json
import os
import sys
import time

import rich  # first: the folders
import fuse as F
import compila4
import compile_multi as CM
import work_folder as WF
from multi_graph import Behind
from placement import Placed, Search

SEEDS_OF_VALUES = range(12)
ENCODED = CM.emit_multi.Part


def without_steps(W):
    """the same registers in the instructions of today: what `fuse` adds is left out. Good to know registers, batches and lengths, not values"""
    out = rich.F.copy.copy(W)
    out.istr = [{k: v for k, v in ({**d, 'nome': 'SHR', 'k': 0} if d['nome'] == 'FLD' else d).items() if k not in ('fld', 'bit')} for d in W.istr]
    return out


class Measured(ENCODED):
    """the part of the program of an FPGA, written without the steps, and what this measure wants to know of its schedule"""

    def __init__(self, graph, result, values, memory_words, first):
        self.followed = rich.check_schedule(graph, result)
        lane_nodes = [z for z in graph.nodes if z.core == graph.lane]
        self.kinds = dict(collections.Counter(z.tipo for z in graph.nodes))
        self.in_lane = len(lane_nodes)
        self.rich_in_lane = sum(z.k is not None and rich.rich(graph.W.istr[z.k]) for z in lane_nodes if z.tipo == 'op')
        work = collections.Counter(z.core for z in graph.nodes if z.core != graph.lane)
        self.busiest, self.nodes = max(work.values(), default=0), len(graph.nodes)
        graph.W = without_steps(graph.W)
        super().__init__(graph, result, values, memory_words, first)


CM.emit_multi.Part = Measured                               # `compile_multi.finish` looks for it by name, in every process that loads this file


def finish_here(*a):
    """`compile_multi.finish` for the processes of `Team`: they load this file because this function is here"""
    return FINISH(*a)


FINISH, CM.finish = CM.finish, finish_here


def make(part, name, how):
    """the FPGA with its program after `rich.fused` or `rich.joined`, in a file -> ((name, hash), numbers)"""
    W2, n = getattr(rich, how)(part.W)
    if not F.same(part.W, W2, SEEDS_OF_VALUES):
        raise rich.Wrong(f'FPGA {part.p}: the fused program does not compute the same')
    part.W = W2
    return (name, WF._write(name, part)), dict(n)


def cores_only(part, o, placed, name, plain):
    """the FPGA of `make_rich`, already placed, with the instructions of today in the lane -> ((name, hash), Placed)"""
    today, before = WF.read_part(plain), compila4.senza_non_lette(part)
    old = rich.normal(compila4.senza_non_lette(today))                   # the same input words as `before`: `same` gives them random values in order
    W3, div, fast = rich.plain_lane(old, before, placed.div, placed.fast)
    if not F.same(old, W3, SEEDS_OF_VALUES) or any(rich.rich(W3.istr[k]) for k in fast):
        raise rich.Wrong(f'FPGA {part.p}: the lane of today, wrong program')
    part.W = W3
    s = Search(part, compila4.senza_non_lette(part), div, o, 0, {})
    try:
        best = s.attempt(fast, o.rounds)
    except CM.DOES_NOT_FIT as e:
        return None, f'seed {placed.seed}: {type(e).__name__}: {e}'
    graph = s.graph(best.instructions)
    graph.X = o.exchange
    return (name, WF._write(name, part)), Placed(placed.seed, div, best.instructions, best.vcpl, Behind(graph))


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('chip')
    a.add_argument('--partition', required=True)
    a.add_argument('--torus', required=True)
    a.add_argument('--lane', action='store_true')
    a.add_argument('--seed', type=int, required=True)
    a.add_argument('--L', type=int, default=5)
    a.add_argument('--fpgas', type=int, default=8)
    a.add_argument('--memories-every', type=int, default=4)
    a.add_argument('--exchange', type=int, nargs='+', default=[1919])
    a.add_argument('--levels', type=int, default=3)
    a.add_argument('--processes', type=int, default=1)
    a.add_argument('--work', required=True)
    a.add_argument('--only', nargs='+', choices=('plain', 'joined', 'rich'), default=['plain', 'joined', 'rich'])
    x = a.parse_args()
    NX, NY = map(int, x.torus.split('x'))
    t0, tell = time.time(), lambda s: print(f'{time.time() - t0:6.0f} s  {s}', flush=True)
    os.makedirs(x.work, exist_ok=True)
    options = lambda X: CM.Options(NX, NY, x.memories_every, [x.seed], X, x.L, lane=x.lane, transport=2032, levels=x.levels)
    o = options(x.exchange[0])
    front = WF.saved_front(x.chip, x.fpgas, o, False, x.partition, x.work, x.processes)
    first, live = CM.First(front.first), front.parts.live()
    tell(f'front end, {front.exchanged} words between the FPGAs')

    def placed(parts):
        return dict(zip(live, CM.Team(parts, x.processes).run(WF.saved_place, WF.place_jobs(parts, live, o, x.work))))

    def measure(kind, parts, where, numbers):
        for p, q in where.items():
            if isinstance(q, str):
                return print(f'RESULT {kind} {x.torus} {x.seed} refused: FPGA {p}: {q}', flush=True)
        for X in x.exchange:
            for q in where.values():
                q.behind.X = X
            try:
                _placed, _deadline, tried, made, *_none, facts = CM.build(CM.Team(parts, x.processes), x.fpgas, options(X), x.levels,
                                                                          {p: [q] for p, q in where.items()}, first, [], tell)
            except CM.CompileError as e:
                print(f'RESULT {kind} {x.torus} {x.seed} refused: exchange {X}: {e}', flush=True)
                continue
            print('RESULT', kind, x.torus, x.seed, json.dumps(dict(
                exchange=X, cycles=facts['cycles'], longer_for_the_batches=facts['longer_for_the_batches'], exchange_bound=facts['exchange_bound'], L=x.L, lane=x.lane, computation={p: q.computation for p, q in where.items()}, per_fpga=[q.cycles for q in made],
                nodes=sum(q.nodes for q in made), busiest=[q.busiest for q in made], in_lane=sum(q.in_lane for q in made), rich_in_lane=sum(q.rich_in_lane for q in made),
                followed=sum(q.followed for q in made), delayed=sum(q.delayed for q in made), kinds={k: sum(q.kinds.get(k, 0) for q in made) for k in made[0].kinds}, fuse=numbers,
                tried=[(t['part'], t['cycles']) for t in tried], seconds=round(time.time() - t0))), flush=True)

    if 'plain' in x.only:
        measure('plain', front.parts, placed(front.parts), {})
    for kind, how in ('joined', 'joined'), ('rich', 'fused'):
        if kind not in x.only:
            continue
        team, made = CM.Team(front.parts, x.processes), [None] * len(front.parts.parts)
        total = collections.Counter()
        for p, (part, n) in zip(live, team.run(make, [(p, (os.path.join(os.path.abspath(x.work), f'{kind}{p}.pkl'), how)) for p in live])):
            made[p] = part
            total.update(n)
            tell(f'FPGA {p}: {n}')
        parts = WF.Parts(made)
        where = placed(parts)
        measure(kind, parts, where, dict(total))
        if kind == 'rich' and x.lane:
            again, back = list(made), {p: q for p, q in where.items() if isinstance(q, str)}         # an FPGA that does not fit is refused here too
            jobs = [(p, (o, where[p], os.path.join(os.path.abspath(x.work), f'cores{p}.pkl'), front.parts.parts[p])) for p in live if not isinstance(where[p], str)]
            for (p, _a), (part, q) in zip(jobs, CM.Team(parts, x.processes).run(cores_only, jobs)):
                again[p], back[p] = part, q
            measure('rich-cores', WF.Parts(again), back, dict(total))


if __name__ == '__main__':
    sys.exit(main())
