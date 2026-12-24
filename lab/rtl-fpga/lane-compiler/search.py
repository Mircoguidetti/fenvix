"""Which instructions go to the lane, for one placement of the chip in the cores.

Same steps as `corsia-calendario/calendario_corsia.py` (first choice, `migliora`, `affina`) with whole carry chains (`con_catene` of
`corsia-lr10/corsia_lr10.py`), but always on the graph with inputs and outputs. LLD, LST and XRCV never go to the lane.
"""
import types

import paths  # noqa: F401
import calendario_corsia
from graph import SLOTS, Chains, Graph, GraphError, with_lane
from schedule import ScheduleStuck, schedule

DEFAULTS = types.SimpleNamespace(rounds=10,       # priority corrections of the first and of the last schedule
                                 step_rounds=2,   # and of each step
                                 steps=30,        # how many times the critical chain moves to the lane
                                 patience=8)      # steps without a better schedule before stopping


class BrokenCarry(Exception):
    """a carry chain split between two places: this is a defect of the compiler, never a property of the chip"""


class Candidate:
    """a schedule and the graph it belongs to; `instructions`: those in the lane"""

    def __init__(self, graph, result, instructions):
        self.graph, self.result, self.instructions, self.vcpl = graph, result, instructions, result.vcpl


class Search:
    def __init__(self, W, div, L, Lf, Sc, depth, options=DEFAULTS, chains=None):
        self.W, self.div, self.L, self.Lf, self.Sc, self.depth, self.o = W, div, L, Lf, Sc, depth, options
        self.chains = chains or Chains(W)
        self.links_checked = 0                    # carry links looked at, over all schedules
        self.steps = []                           # VCPL after each step, or why it stopped
        self.first = None                         # instructions of the first choice
        self.found = []                           # every schedule made: (VCPL, lane instructions, rounds)

    def attempt(self, instructions, rounds):
        """a schedule with these instructions in the lane"""
        div = with_lane(self.div, instructions)
        broken = self.chains.broken(div.core)
        self.links_checked += len(self.chains.links)
        if broken:
            raise BrokenCarry(f'{len(broken)} carry links between two places, the first is {broken[0]}')
        graph = Graph(self.W, div, self.L, self.Lf, self.Sc)
        made = Candidate(graph, schedule(graph, rounds, self.depth), set(instructions))
        self.found.append((made.vcpl, frozenset(instructions), rounds))
        return made

    def from_best(self, best):
        """`best`, then the other schedules found with a lane, the shortest first, then a smaller and smaller part of the best lane, at last no
        lane. The registers are counted only after the search: when a schedule does not fit in them, the next one can"""
        yield best
        others = [x[1:] for x in sorted(self.found, key=lambda x: x[0]) if x[1] and x[1] != best.instructions]
        some = sorted(best.instructions)
        others += [(self.chains.close(some[:len(some) * eighths // 8]), self.o.rounds) for eighths in range(7, 0, -1)]
        for instructions, rounds in others:
            try:
                yield self.attempt(instructions, rounds)
            except (ScheduleStuck, GraphError):
                pass
        yield self.without_lane()

    def without_lane(self):
        return self.attempt((), self.o.rounds)

    def first_choice(self, base):
        """the instructions that the model of `insieme_veloce` puts in the lane; empty when it has no answer"""
        try:
            fast, *_ = calendario_corsia.insieme_veloce(base.graph.nodes, self.L, self.Lf, SLOTS, self.Sc)
        except ValueError:                        # it takes the maximum over the normal cores, and none has work left
            return set()
        nodes = base.graph.nodes
        return self.chains.close({nodes[n].k for n in fast if base.graph.movable(nodes[n])})

    def with_lane(self, base):
        """best schedule found with the lane, starting from the one without; it can be longer than `base`"""
        chosen = self.first = self.first_choice(base)
        try:
            best = self.attempt(chosen, self.o.rounds)
        except (ScheduleStuck, GraphError):
            chosen, best = set(), base
        current = self.attempt(chosen, self.o.step_rounds)
        lowest, still = current.vcpl, 0
        self.steps = [best.vcpl, current.vcpl]
        for _ in range(self.o.steps):
            nodes = current.graph.nodes
            new = {nodes[n].k for n in current.result.chain if current.graph.movable(nodes[n])} - chosen
            if not new:
                break
            chosen = self.chains.close(chosen | new)
            try:
                current = self.attempt(chosen, self.o.step_rounds)
            except (ScheduleStuck, GraphError) as e:   # the lane is full: more instructions cannot help
                self.steps.append(str(e))
                break
            self.steps.append(current.vcpl)
            if current.vcpl < best.vcpl:
                best = current
            if current.vcpl < lowest:
                lowest, still = current.vcpl, 0
            else:
                still += 1
                if still >= self.o.patience:
                    break
        return best
