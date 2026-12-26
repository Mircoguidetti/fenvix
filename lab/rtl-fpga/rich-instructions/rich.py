"""Richer instructions on the program of one FPGA: `road/fuse.py`, used from outside, and what it does not have.

    fused(W) -> (W2, numbers)                     every instruction may take one source through a field step (see fuse.py)
    plain_lane(W, W2, div, fast) -> (W3, div3, fast3)      the same, when the lane has only the instructions of today
    check_schedule(graph, result) -> number of values followed; raises when an instruction reads a value that is not there yet

This is a measure: there is no encoding, no program file and no circuit for these instructions.
"""
import collections
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.dirname(HERE)
sys.path[:0] = [os.path.join(LAB, 'multi-fpga'), os.path.join(LAB, 'lavori-lanciabili', 'road')]
import lane  # noqa: E402  (first: it puts the folders of the compiler in the path)
import dividi  # noqa: E402
import fuse as F  # noqa: E402
import lut  # noqa: E402

STEPS = ('SLICE', 'SHL', 'SHR', 'AND')                      # what a field step can be made of


class Wrong(Exception):
    """a defect of this measure"""


def fused(W):
    return F.fuse(W)


def rich(d):
    """is it an instruction that the engine of today does not have?"""
    return 'fld' in d or 'bit' in d


def stores(W):
    return [k for k, d in enumerate(W.istr) if d['rd'] is None]


def functions(W):
    """how many of the 32 entries of the table of functions W needs. A LUT with a field step has the bits of its source d taken by the step (circuit.py), so
    the leaf that does not count has to be d: its function may be another entry. The order of the other three is free: the one that needs no new entry"""
    have = {W.tabella[d['f']] for d in W.istr if d['nome'] == 'LUT' and 'fld' not in d}
    want = {W.tabella[d['f']] for d in W.istr if d['nome'] == 'LUT' and 'fld' in d}
    wants = []
    for t in want:
        free = [i for i in range(4) if all((t >> x & 1) == (t >> (x ^ 1 << i) & 1) for x in range(16))]
        if not free:
            raise Wrong('a LUT with a field step and four leaves that count')
        wants.append({lut.permuta(t, p) for p in lut.ORDINI if any(p[i] == 3 for i in free)})
    for forms in sorted(wants, key=len):
        if not forms & have:
            have.add(min(forms))
    return len(have)


def names(W):
    """{name that an instruction keeps after `fuse`: its number}: the value it makes, or its place among the LST"""
    out = {d['rd']: k for k, d in enumerate(W.istr) if d['rd'] is not None}
    out.update((('LST', i), k) for i, k in enumerate(stores(W)))
    return out


def plain_lane(W, W2, div, fast):
    """W: before `fuse`; W2: after; div: W2 in the cores; fast: instructions of W2 in the lane. The rich ones among them go back to what they were, and the
    steps that they need come back in the lane with them"""
    old, new = names(W), names(W2)
    where = {k: n for n, k in new.items()}
    in_lane = {where[k] for k in fast}
    makes = {d['rd']: d for d in W.istr if d['rd'] is not None}
    plain, look = {}, [n for n in in_lane if rich(W2.istr[new[n]])]
    while look:
        n = look.pop()
        if n in plain:
            continue
        d = plain[n] = makes[n]
        for c in F.REGS:                                    # a step that `fuse` took away is needed again
            x = d.get(c)
            m = makes.get(x)
            if m is not None and m['nome'] != 'SET' and x not in new:
                if m['nome'] not in STEPS:
                    raise Wrong(f'{m["nome"]} is not a step, and it is gone')
                look.append(x)
    out = [(k, plain.get(n) or (W2.istr[new[n]] if n in new else W.istr[k])) for n, k in sorted(old.items(), key=lambda x: x[1])
           if n in new or n in plain]
    have = {d['rd'] for _k, d in out}
    needed = {d[c] for d in plain.values() for c in F.REGS if c in d}
    out += [(k, W.istr[k]) for x, k in old.items() if x in needed and x not in have and makes[x]['nome'] == 'SET']      # the masks
    out.sort(key=lambda x: x[0])
    W3 = F.copy.copy(W2)
    W3.istr, W3.origine = [d for _k, d in out], list(W.origine)
    for x in range(len(W3.origine)):
        if W.origine[x] is not None and W.origine[x][0] == 'istr':
            W3.origine[x] = None
    core, fast3, new3 = {}, set(), names(W3)
    for n, k in new3.items():
        d = W3.istr[k]
        if d['rd'] is not None:
            W3.origine[d['rd']] = ('istr', k)
        if d['nome'] == 'SET':
            continue
        core[k] = div.core[new[n]] if n in new else 0       # what comes back is in the lane: `with_lane` moves it from there
        if n in in_lane or n not in new:
            fast3.add(k)
    div3 = dividi.Divisione(core, div.mem_core, div.NX, div.NY, div.k, div.km1, div.secondi)
    return W3, div3, fast3


# ------------------------------------------------------------------------------------------------------------ a check of its own
def check_schedule(graph, result):
    """follows every value from the instructions of the program, without the edges of the graph: a source is in the core when it is read, no core issues
    two instructions in a cycle (the lane 8), every instruction is there once. State is read before its new value arrives"""
    W, P, at, there = graph.W, graph.plan, {}, collections.defaultdict(lambda: 1 << 30)
    issues, count = collections.Counter(), 0
    for z in graph.nodes:
        issues[z.core, z.t] += 1
        if z.tipo == 'op':
            if z.k is not None:
                if z.k in at:
                    raise Wrong(f'instruction {z.k} is there twice')
                at[z.k] = z
            if z.scrive is not None:
                there[z.core, z.scrive] = min(there[z.core, z.scrive], z.t + graph.pipe(z.core))
        elif z.tipo == 'invio':
            there[z.dest, z.x] = min(there[z.dest, z.x], z.t + graph.pipe(z.core) + z.h + 1)
    if any(n > (8 if c == graph.lane else 1) for (c, _t), n in issues.items()):
        raise Wrong('two instructions in the same place')
    real = {k for k, d in enumerate(W.istr) if d['nome'] != 'SET'}
    if at.keys() != real:
        raise Wrong(f'{len(real ^ at.keys())} instructions missing or too many')
    changes = collections.defaultdict(lambda: 1 << 30)      # (core, word of state) -> when its new value arrives
    state = {x: n for s in W.stato.values() for x, n in zip(s['parole'], s['next'])}
    for z in graph.nodes:
        if z.tipo == 'scrivi':
            changes[z.core, z.x] = z.t + graph.pipe(z.core)
        elif z.tipo == 'copia':
            changes[z.dest, z.x] = z.t + graph.pipe(z.core) + z.h + 1

    def here(z, x):
        if x in P.cost.get(z.core, ()):
            return True
        if x in state:
            return (P.padrone[x] == z.core or z.core in P.copie[x]) and changes[z.core, x] > z.t
        return there[z.core, x] <= z.t
    for z in graph.nodes:
        reads = [W.istr[z.k][c] for c in F.REGS if c in W.istr[z.k]] if z.tipo == 'op' and z.k is not None else [] if z.tipo == 'op' else [state[z.x]] if z.tipo in ('scrivi', 'copia') else [z.legge[0]]
        for x in reads:
            count += 1
            if not here(z, x):
                raise Wrong(f'node {z.n} ({z.tipo}) in core {z.core} reads value {x} at cycle {z.t}: not there')
        if z.t + graph.duration(z) > result.vcpl:
            raise Wrong(f'node {z.n} ends after the Vcycle')
        if graph.arrives(z) and z.t < graph.deadline.get(graph.part.arrivi[z.scrive], 0):
            raise Wrong(f'node {z.n} reads a word of another FPGA before its deadline')
    for x in state:
        for c in (P.padrone[x], *P.copie[x]):
            if changes[c, x] > result.vcpl:
                raise Wrong(f'the new value of {x} does not arrive in core {c}')
    return count
