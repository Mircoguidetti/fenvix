"""One FPGA split between its cores and the lane, for one seed of KaHyPar. Its answers stay in the work folder (`compile_multi.saved_place`) as long as this
file and what it uses do not change: so what looks at the exchange, the deadlines or the registers is not here.
"""
import types

import lane
import compila4
import dividi4
import lane_choice
from calendario import ErroreCalendario
from dividi import ErroreDividi
from lane import compile_lane, lane_registers
from multi_graph import Behind, MultiGraph

DOES_NOT_FIT = (ErroreCalendario, lane.ScheduleStuck, lane.GraphError, compile_lane.CompileError, lane_registers.LaneFull)

SMALL = 20000                                           # instructions of an FPGA; below, both ways of choosing the lane are tried


class Search(lane.search.Search):
    """the search of the lane compiler, on the graph with the other FPGAs"""

    def __init__(self, part, W, div, o, exchange, deadline):
        super().__init__(W, div, o.L, o.Lf, o.Sc, o.depth, o.search, lane.Chains(W))
        self.part, self.exchange, self.deadline = part, exchange, deadline

    def attempt(self, instructions, rounds):
        broken = self.chains.broken(lane.with_lane(self.div, instructions).core)
        self.links_checked += len(self.chains.links)
        if broken:
            raise lane.search.BrokenCarry(f'{len(broken)} carry links between two places, the first is {broken[0]}')
        graph = self.graph(instructions)
        made = lane.search.Candidate(graph, lane.schedule(graph, rounds, self.depth), set(instructions))
        self.found.append((made.vcpl, frozenset(instructions), rounds))
        return made

    def graph(self, instructions):
        return MultiGraph(self.part, self.W, lane.with_lane(self.div, instructions), self.L, self.Lf, self.Sc, self.exchange, self.deadline)


    def first_choice(self, base):
        """the instructions that the search starts from: the ones of the native scheduler, if it is asked for"""
        if not self.o.native:
            return super().first_choice(base)
        return self.chains.close(lane_choice.choose(self.part, self.W, self.div, self, self.o.native)[0])


class Placed:
    """an FPGA with its instructions in the cores: `div`, and `fast`, those in the lane"""

    def __init__(self, seed, div, fast, computation, behind):
        self.seed, self.div, self.fast, self.computation, self.behind = seed, div, fast, computation, behind


def place(part, o, seed, level=False):
    """-> Placed; the choice of the lane looks only at the computation, as if the exchange took no time. `level`: as in `dividi4.dividi`"""
    W = compila4.senza_non_lette(part)
    try:
        div = dividi4.dividi(W, part.esporta, o.NX, o.NY, o.every, seed, 2, level=level)
        s = Search(part, W, div, o, 0, {})
        best = s.without_lane()
        if o.lane:
            ways = [s.with_lane(best)]
            if o.search.native and len(W.istr) < SMALL:
                s.o = types.SimpleNamespace(**dict(vars(o.search), native=None))
                ways.append(s.with_lane(best))
            best = min([best, *ways], key=lambda x: x.vcpl)
    except (ErroreDividi, *DOES_NOT_FIT) as e:
        return f'seed {seed}: {type(e).__name__}: {e}'
    graph = s.graph(best.instructions)
    graph.X = o.exchange
    return Placed(seed, div, best.instructions, best.vcpl, Behind(graph))
