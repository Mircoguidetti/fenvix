"""From FNX-W and a placement to the graph that the schedule works on.

Nodes and dependencies are those of the phase 2 compiler (`calendario.pianifica`). This file adds:
- the v4 nodes (only used by the v4 program): one `XRCV` for each input word in its home core and in every other core that reads
  it and has a place, one `XSEND` for each output word;
- the latencies of the lane: core number NX * NY, `Lf` cycles instead of `L`, `Sc` cycles for a `SEND` that enters or leaves it.

The lane cannot read a cassette: an input word that it needs is received by a normal core and sent to it.
"""
import collections

import paths  # noqa: F401
import dividi
import tempi
from calendario import Nodo

SLOTS = 8
CASSETTE = 256                          # places in the cassette of a core (loader limit of the built core)
SENDS = ('invio', 'copia')              # node kinds that become a SEND
MEMORY = ('LLD', 'LST')
SUMS = ('ADD', 'ADDC', 'SUB', 'SUBB')   # instructions that write a carry
CARRY_FIELD = {'ADDC': 'c', 'SUBB': 'c', 'GETC': 'a'}


class GraphError(Exception):
    pass


def homes(near, fast, sent, work, cores):
    """-> {input word: the core where it always arrives, and from where it goes out or on to who has no place for it}. No core gets more words than it
    has places. `near`: {word: normal cores that read it}; `fast`: words that the lane reads; `sent`: how many output words it makes; `work`: nodes of each core, brought up to date.
    A word stays in a core that reads it, if one has room. A word that goes out has no such tie: it goes where there is the least work"""
    room, home = dict.fromkeys(range(cores), CASSETTE), {}
    for x, readers in near.items():
        free = [c for c in readers if room[c]] if not sent[x] else ()
        core = home[x] = min(free or (c for c in room if room[c]), key=lambda c: (work[c] + (c not in readers), c))
        room[core] -= 1
        work[core] += 1 + (x in fast) + sent[x]
    return home


class Graph:
    """`plan` is the Piano of the phase 2 compiler (nodes, masters, copies, constants) with the v4 nodes added.
    `succ[n]`: [(node number, cycles)] with the latencies of the lane. `slots`: {XSEND slot: (output, word)}.
    `cassette`: {core: [input words, in place order]}."""

    def __init__(self, W, div, L, Lf, Sc):
        self.W, self.div, self.NX, self.NY, self.L, self.Lf, self.Sc = W, div, div.NX, div.NY, L, Lf, Sc
        self.lane = div.NX * div.NY
        self.plan = tempi.nodi(W, div, L, {})
        self.nodes = self.plan.nodi
        self.slots, self.cassette = {}, collections.defaultdict(list)
        self._add_inputs_and_outputs()
        for z in self.nodes:
            if z.tipo in SENDS:
                z.h = Sc if self.lane in (z.core, z.dest) else dividi.salti(z.core, z.dest, self.NX, self.NY)
        self.succ = [[(s.n, self._cycles(z, c)) for s, c in z.succ] for z in self.nodes]

    # ---- latencies
    def pipe(self, core):
        return self.Lf if core == self.lane else self.L

    def duration(self, z):
        """cycles from issue to the moment when the effect counts as done"""
        if z.tipo == 'xinvio':
            return self.L                                   # the collector waits L cycles for the lane too (CORSIA-v4.md §5)
        return self.pipe(z.core) + (z.h + 1 if z.tipo in SENDS else 0)

    def _cycles(self, z, contribution):
        """`pianifica` writes 0 or 1 for an order edge, L or the length of a SEND for a data edge"""
        return contribution if contribution in (0, 1) else self.duration(z)

    @property
    def lane_used(self):
        return any(z.core == self.lane for z in self.nodes)

    # ---- v4 nodes
    def _add_inputs_and_outputs(self):
        P, W, L = self.plan, self.W, self.L
        inputs = {x for d in W.ingressi.values() for x in d['parole']}
        readers = collections.defaultdict(list)             # (value, core) -> nodes that read it
        for z in self.nodes:
            for x in dict.fromkeys(z.legge):
                readers[x, z.core].append(z)
        made_by = {z.scrive: z for z in self.nodes}     # nodes that make no value are all under None
        sent = collections.Counter(x for _name, _w, words in W.uscite for x in words)

        near = {x: [] for x in sent if x in inputs}         # input word that has a use -> normal cores that read it
        for x, core in sorted(readers):
            if x in inputs:
                near.setdefault(x, []).extend([core] if core != self.lane else [])
        if len(near) > CASSETTE * self.lane:
            raise GraphError(f'{len(near)} input words are needed, and the cores have {CASSETTE * self.lane} places')
        work = collections.Counter(z.core for z in self.nodes)
        for x in sent.keys() & made_by.keys():
            work[P.posto_uscita[x]] += sent[x]
        home = homes(near, {x for x, core in readers if core == self.lane}, sent, work, self.lane)
        P.posto_uscita.update((x, core) for x, core in home.items() if x in sent)
        for x in sent:                                      # `pianifica` puts all the constant outputs in one core: here in the ones with the least work
            old = P.posto_uscita[x]
            if x in P.cost.get(old, ()):
                core = P.posto_uscita[x] = min(range(self.lane), key=lambda c: (work[c], c))
                work[core] += sent[x]
                value = P.cost[old][x] if (x, old) in readers else P.cost[old].pop(x)
                P.cost.setdefault(core, {})[x] = value

        def node(*args, **kw):
            z = Nodo(len(self.nodes), *args, **kw)
            self.nodes.append(z)
            return z

        def edge(a, b):
            a.succ.append((b, L + (a.tipo == 'invio')))     # `_cycles` only wants a number over 1; the reference of P1 wants L only from an instruction
            b.pred += 1

        def receive(x, core):
            self.cassette[core].append(x)
            return node('op', core, [], x)                  # an `op` without k: for the register allocator it is a result like any other
        first = {x: receive(x, core) for x, core in home.items()}
        for name, _w, words in W.uscite:
            for j, x in enumerate(words):
                slot = len(self.slots)
                self.slots[slot] = (name, j)
                z = node('xinvio', P.posto_uscita[x], [x], None, x=x, dest=slot)
                if x in made_by or x in first:
                    edge(made_by.get(x) or first[x], z)
        for x, core in sorted(k for k in readers if k[0] in inputs):
            if core == home[x]:
                arrival = first[x]
            elif core != self.lane and len(self.cassette[core]) < CASSETTE:
                arrival = receive(x, core)
            else:                                           # the lane has no XRCV, and this core has no place left: the word comes from its home
                arrival = node('invio', home[x], [x], None, x=x, dest=core)
                edge(first[x], arrival)
            for z in readers[x, core]:
                edge(arrival, z)
        P.ingr = {}                                         # inputs live like results, from their XRCV to their last reader

    def is_xrcv(self, z):
        return z.tipo == 'op' and z.k is None

    def movable(self, z):
        """can this node's instruction go to the lane?"""
        return z.k is not None and self.W.istr[z.k]['nome'] not in MEMORY


# ---------------------------------------------------------------------------------------------------------------- carry chains
class Chains:
    """A SEND clears the carry, so the instructions of a carry chain stay together: all in the lane or all in one core."""

    def __init__(self, W):
        self.links = []                                     # (instruction that reads the carry, instruction that made it, or None)
        maker = {d['rd']: k for k, d in enumerate(W.istr) if d['rd'] is not None}
        parent = {}

        def find(k):
            while parent.setdefault(k, k) != k:
                parent[k] = parent[parent[k]]
                k = parent[k]
            return k
        for k, d in enumerate(W.istr):
            if d['nome'] in CARRY_FIELD:
                m = maker.get(d[CARRY_FIELD[d['nome']]])
                self.links.append((k, m if m is not None and W.istr[m]['nome'] in SUMS else None))
                if m is not None:
                    parent[find(k)] = find(m)
        groups = collections.defaultdict(list)
        for k in parent:
            groups[find(k)].append(k)
        self.group = {k: g for g in groups.values() for k in g}

    def close(self, instructions):
        """the given instructions plus the rest of every chain they touch"""
        out = set(instructions)
        for k in instructions:
            out.update(self.group.get(k, ()))
        return out

    def broken(self, core_of):
        """links whose two ends are in different cores, or whose carry nobody makes"""
        return [(k, m) for k, m in self.links if m is None or core_of[k] != core_of[m]]


def with_lane(div, instructions):
    """the same placement with the given instructions in the lane"""
    core = dict(div.core)
    for k in instructions:
        core[k] = div.NX * div.NY
    return dividi.Divisione(core, div.mem_core, div.NX, div.NY, div.k, div.km1, div.secondi)
