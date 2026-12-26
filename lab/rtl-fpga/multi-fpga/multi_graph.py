"""The graph of one FPGA out of F: the one of the lane compiler, plus the words that come from the other FPGAs and those that go there.

A word that arrives is received like an input, with an `XRCV`; a word that leaves is sent like an output, with an `XSEND` of its new value, S(k + 1).
Each has a deadline, the cycle of the Vcycle by which its batch must be there (ISA-v4.md §5.2 and §5.4):
- the `XRCV` of the word does not start before it;
- its `XSEND` at cycle t needs t + L + X <= cycles + deadline.
Both are in the schedule, so the length of the program is the length of a Vcycle with the exchange inside.
"""
import collections
import ctypes

import numpy as np

import lane
import dividi
import tempi


class MultiGraph(lane.Graph):
    """`part`: the `fronte.Fpga`. `W`: its FNX-W without the words that nobody reads. `deadline`: {(register, word): cycle}, 0 when missing.
    `slots`: {XSEND slot: (name, word)}, the outputs first; `state_slots`: the slots among them that carry state for other FPGAs."""

    def __init__(self, part, W, div, L, Lf, Sc, X, deadline):
        self.part, self.X, self.deadline = part, X, deadline
        self.W, self.div, self.NX, self.NY, self.L, self.Lf, self.Sc = W, div, div.NX, div.NY, L, Lf, Sc
        self.lane = div.NX * div.NY
        self.plan = tempi.nodi(W, div, L, part.esporta)
        self.nodes = self.plan.nodi
        self.slots, self.cassette = {}, collections.defaultdict(list)
        leaving = [z for z in self.nodes if z.tipo == 'xinvio']
        self._add_inputs_and_outputs()
        first = len(self.slots)
        self.state_slots = {first + s: rj for s, rj in state_words(part).items()}
        for z in leaving:
            z.dest += first
        self.slots.update(self.state_slots)
        for z in self.nodes:
            if z.tipo in lane.SENDS:
                z.h = Sc if self.lane in (z.core, z.dest) else dividi.salti(z.core, z.dest, self.NX, self.NY)
        self.succ = [[(s.n, self._cycles(z, c)) for s, c in z.succ] for z in self.nodes]

    def duration(self, z):
        """an `XSEND` for another FPGA is not over before its batch can be there"""
        d = super().duration(z)
        return d + max(0, self.X - self.deadline.get(self.state_slots[z.dest], 0)) if self.leaves(z) else d

    def leaves(self, z):
        return z.tipo == 'xinvio' and z.dest in self.state_slots

    def arrives(self, z):
        """is it the XRCV of a word of another FPGA?"""
        return self.is_xrcv(z) and z.scrive in self.part.arrivi

    def heads(self):
        """first cycle of every node"""
        where = self.part.arrivi
        return [max(self.later.get(z.n, 0), self.deadline.get(where[z.scrive], 0) if self.arrives(z) else 0) for z in self.nodes]

    later = {}                                              # {node: first cycle}: SENDs that wait because the registers of the network are full


def state_words(part):
    """{slot: (register, word)} of the words that this FPGA sends"""
    at = {x: (s['nome'], j) for s in part.W.stato.values() for j, x in enumerate(s['parole'])}
    return {slot: at[x] for x, slot in part.esporta.items()}


class Behind:
    """How much work is behind each word that arrives, seen from one FPGA. It keeps only arrays, so all the FPGAs fit in one process."""

    def __init__(self, graph):
        n = len(graph.nodes)
        self.n, self.X = n, graph.X
        self.start = np.zeros(n + 1, dtype=np.int32)
        self.start[1:] = np.cumsum([len(s) for s in graph.succ])
        self.to, self.cost = _i32(s for v in graph.succ for s, _c in v), _i32(c for v in graph.succ for _s, c in v)
        self.end = _i32(lane.Graph.duration(graph, z) for z in graph.nodes)
        self.arriving = [(z.n, graph.part.arrivi[z.scrive]) for z in graph.nodes if graph.arrives(z)]
        self.leaving = [(z.n, graph.state_slots[z.dest]) for z in graph.nodes if graph.leaves(z)]

    def __call__(self, deadline):
        """({(register, word) that arrives: cycles from its XRCV to the end of the Vcycle, at least}, the same for the longest chain that starts in this
        FPGA), with these deadlines for the words that leave"""
        end, out = self.end.copy(), np.zeros(self.n, dtype=np.int32)
        for i, w in self.leaving:
            end[i] += max(0, self.X - deadline.get(w, 0))
        if self.n and tempi.libreria().priorita(self.n, *map(_ptr, (self.start, self.to, self.cost, end, out))) < 0:
            raise lane.GraphError('the graph has a loop')
        behind = {}
        for i, w in self.arriving:
            behind[w] = max(behind.get(w, 0), int(out[i]))
        out[[i for i, _w in self.arriving]] = 0
        return behind, int(out.max(initial=0))

    def before(self, deadline):
        """{(register, word) that leaves: cycles from the start of the Vcycle to its delivery, at least}, with these deadlines for the words that arrive"""
        begin, out = np.zeros(self.n, dtype=np.int32), np.zeros(self.n, dtype=np.int32)
        for i, w in self.arriving:
            begin[i] = deadline.get(w, 0)
        order, start = np.argsort(self.to, kind='stable'), np.zeros(self.n + 1, dtype=np.int32)         # the same edges, seen from their end
        start[1:] = np.cumsum(np.bincount(self.to, minlength=self.n))
        of = np.repeat(np.arange(self.n, dtype=np.int32), np.diff(self.start))
        if self.n and tempi.libreria().priorita(self.n, *map(_ptr, (start, *map(np.ascontiguousarray, (of[order], self.cost[order])), begin, out))) < 0:
            raise lane.GraphError('the graph has a loop')
        return {w: int(out[i] + self.end[i]) + self.X for i, w in self.leaving}


def _i32(v):
    return np.ascontiguousarray(np.fromiter(v, dtype=np.int32))


def _ptr(a):
    return a.ctypes.data_as(ctypes.POINTER(ctypes.c_int32))
