"""An FPGA whose instructions do not fit in the cores as they are placed: what is tried before saying no (docs/rtl-fpga/multi-fpga/PIANO.md §3.7).

`settle` is the first remedy, and part of every compilation: when the registers of the network of a core are not enough, the SENDs towards it leave later.
The others change the placement, so they come only when every seed was refused at every level of deadlines: a program that comes out without them stays
the one it was. `Ways` gives new placements of one FPGA, from the ones that lose the least:
1. instructions of the cores that are too full go to cores near them (`registri4._riparti`), in the placements that were refused;
2. the same placements without the lane: it needs copies of what it reads and gives, and they take registers of the network;
3. the seeds again, with the memories arranged so that the instructions of the cores that hold them are level (`dividi4`, level=True);
and after 2 and 3 their instructions are moved too.
"""
import copy

import lane
import compila4
import dividi
import registri4
from lane import emit_v5
from placement import DOES_NOT_FIT, Placed, Search, place
from multi_graph import Behind

MARGINS = (200, 60, 15, 0)              # how many cycles before its first reader a delayed SEND may arrive, at most (as in registri4.py)
ROUNDS = 8                              # times that the instructions of the cores too full are moved and the schedule is made again (GIRI in registri4.py)
AGAIN = 3                               # times that moved instructions are moved again, when the new placement has other deadlines and is refused with those


def settle(graph, W, o):
    """-> (schedule, {core whose SENDs wait: which margin}, [cores that stay too full]); the registers are in `graph.plan`"""
    margin, R, RN = {}, emit_v5.R, o.network
    while True:
        result, plan = lane.schedule(graph, o.rounds, o.depth), graph.plan
        outside, stuck = [c for c in registri4.scegli(plan, W, R, RN) if c != graph.lane], []        # the lane has its own registers
        for c in outside:
            pipe, network, _constants = plan.parti[c]
            margin[c] = margin.get(c, -1) + 1
            if network <= RN or pipe > R - emit_v5.RN or network - plan.picco[c][1] >= RN or margin[c] == len(MARGINS):
                stuck.append(c)
        if stuck or not outside:
            return result, margin, stuck
        graph.later = {z.n: max(0, plan.prima[z.dest, z.x] - lane.Graph.duration(graph, z) - MARGINS[margin[z.dest]])
                       for z in graph.nodes if z.tipo == 'invio' and z.dest in margin}


def moved(part, o, placed, deadline):
    """-> `Placed` with the registers of every core in their place, for these deadlines and after `settle`; or why not"""
    W, div, fast = compila4.senza_non_lette(part), placed.div, set(placed.fast)
    grouped, total, lane_core = dividi.Grafo(W), 0, div.NX * div.NY
    try:
        for _ in range(ROUNDS):
            graph = Search(part, W, div, o, o.exchange, deadline).graph(fast)
            stuck = settle(graph, W, o)[2]
            if not stuck:
                break
            plan = copy.copy(graph.plan)
            plan.nodi = [z for z in graph.nodes if not graph.is_xrcv(z)]                # it knows the nodes of phase 2; the others come after them, so the numbers hold
            new, count = registri4._riparti(W, grouped, plan, lane.with_lane(div, fast), stuck, emit_v5.R, o.network)
            if not count:
                return f'seed {placed.seed}: after {total} instructions moved, no other helps core {stuck[0]}: {graph.plan.parti[stuck[0]]}'
            total += count
            fast = {k for k in fast if new.core[k] == lane_core}                        # one that a core needs may leave the lane
            div = dividi.Divisione({k: div.core[k] if k in fast else c for k, c in new.core.items()}, div.mem_core, div.NX, div.NY, div.k, div.km1, div.secondi)
        else:
            return f'seed {placed.seed}: {total} instructions moved in {ROUNDS} rounds, and core {stuck[0]} is still too full: {graph.plan.parti[stuck[0]]}'
        return again(part, o, placed.seed, div, fast)
    except (*DOES_NOT_FIT, lane.search.BrokenCarry) as e:
        return f'seed {placed.seed}: {type(e).__name__}: {e}'


def again(part, o, seed, div, fast):
    """-> `Placed` for a placement that did not come from `place`"""
    s = Search(part, compila4.senza_non_lette(part), div, o, 0, {})
    made = s.attempt(fast, o.rounds)
    graph = s.graph(fast)
    graph.X = o.exchange
    return Placed(seed, div, made.instructions, made.vcpl, Behind(graph))


def without_lane(part, o, placed):
    try:
        return again(part, o, placed.seed, placed.div, set())
    except DOES_NOT_FIT as e:
        return f'seed {placed.seed}: {type(e).__name__}: {e}'


def level(part, o, seed):
    return place(part, o, seed, level=True) if compila4.senza_non_lette(part).memorie else f'seed {seed}: no memories to arrange'


class Ways:
    """the placements to try for FPGA `p`, one list at a time; `full`: [(Placed, deadlines, why)], the ones refused so far, brought up to date by `compile_multi.levels`"""

    def __init__(self, team, o, p, placed, tell):
        self.team, self.o, self.p, self.placed, self.tell, self.full, self.name = team, o, p, placed, tell, [], None

    def __iter__(self):
        yield from self._moved('')
        if any(x.fast for x in self.placed):
            yield from self._then('without the lane', without_lane, [(x,) for x in self.placed])
        yield from self._then('with the memories level', level, [(s,) for s in self.o.seeds])
        if self.o.lane:
            o = copy.copy(self.o)
            o.lane = False
            yield from self._then('with the memories level and without the lane', level, [(s,) for s in self.o.seeds], o)

    def _run(self, name, f, jobs, o=None):
        made = []
        for x in self.team.run(f, [(self.p, (o or self.o, *rest)) for rest in jobs]):
            if isinstance(x, str):
                self.tell(f'FPGA {self.p}, {name}: {x}')
            else:
                made.append(x)
        self.name, self.full = name, []
        return sorted(made, key=lambda x: (x.computation, x.seed))

    def _then(self, name, f, jobs, o=None):
        new = self._run(name, f, jobs, o)
        if new:
            yield new
            yield from self._moved(name + ', ')

    def _moved(self, name):
        for _ in range(AGAIN):
            first = {id(x): (x, deadline) for x, deadline, why in reversed(self.full) if 'registers: core' in why}      # for each one, the first deadlines that refused it
            new = first and self._run(name + 'with instructions moved to cores near', moved, list(first.values()))
            if not new:
                return
            yield new
