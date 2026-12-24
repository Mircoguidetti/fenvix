"""From a schedule to the program: instruction words and document, `isa` = 5 with the lane or `isa` = 4 without.

This file and the XRCV / XSEND part of `graph.py` are the only ones tied to the v4 instruction set.
"""
import collections

import paths
import dividi4
from graph import CASSETTE, SLOTS

ISA, LANE_ISA = paths.ISA, paths.LANE_ISA
R, RN, P = 2048, 256, 4096


def _fields(graph, reg, z, memory_base):
    """(instruction name, operands) of a node; `reg(core, value)` -> register"""
    c = z.core
    if graph.is_xrcv(z):
        return 'XRCV', dict(rd=reg(c, z.scrive), posto=graph.cassette[c].index(z.scrive))
    if z.tipo == 'op':
        d = graph.W.istr[z.k]
        v = {f: reg(c, x) if f in paths.READ_FIELDS or f == 'rd' else x for f, x in d.items() if f not in ('nome', 'mem', 'i') and x is not None}
        if 'mem' in d:
            v['base'] = memory_base[d['mem']] + d['i']
        return d['nome'], v
    a = reg(c, z.legge[0])
    if z.tipo in ('invio', 'copia'):
        return 'SEND', dict(core=z.dest, rd=reg(z.dest, z.x), a=a)
    if z.tipo == 'scrivi':
        return 'OR', dict(rd=reg(c, z.x), a=a, b=a)
    return 'XSEND', dict(slot=z.dest, a=a)


def _line_up(words, nop):
    """{cycle: word} -> list of words, with a NOP in every gap"""
    out, t = [], 0
    for q in sorted(words):
        if q > t:
            out.append(nop(q - t))
        out.append(words[q])
        t = q + 1
    return out


def emit(graph, result, lane_registers, memory_words):
    """-> (document, {(0, core): 64-bit words}, bytes of the lane file). The normal registers are already in `graph.plan.reg`."""
    P_, W, div, lane = graph.plan, graph.W, graph.div, graph.lane
    with_lane = graph.lane_used

    def reg(c, x):
        return lane_registers[x] if c == lane else P_.reg[c, x]
    # memories: one after the other in their core
    memory_base, used, memories = {}, collections.Counter(), {}
    for m, d in W.memorie.items():
        c = div.mem_core[m]
        memory_base[m] = used[c]
        used[c] += d['P'] * d['n']
        memories[d['nome']] = dict(fpga=0, core=c, base=memory_base[m], parole_per_voce=d['n'], profondita=d['P'], w=d['w'])
    # instructions
    normal, fast = collections.defaultdict(dict), [{} for _ in range(SLOTS)]
    for z in graph.nodes:
        name, v = _fields(graph, reg, z, memory_base)
        if z.core == lane:
            fast[result.slot[z.n]][z.t] = LANE_ISA.codifica(paths.LANE_TABLE, name, **v)
        else:
            normal[z.core][z.t] = ISA.codifica(paths.TABLE4, name, **v, **({} if name in paths.MODEL4.SENZA_U else {'u': 0}))
    # registers with a value before the first Vcycle, and the map of the names
    init, registers = collections.defaultdict(dict), {}
    place = lambda c, x: [0, c, reg(c, x)]
    for s in W.stato.values():
        words = s['parole']
        masters = [place(P_.padrone[x], x) for x in words]
        for j, x in enumerate(words):
            for c in (P_.padrone[x], *P_.copie[x]):
                init[c][reg(c, x)] = s['init'] >> 16 * j & 0xFFFF
        registers[s['nome']] = dict(w=s['w'], padrone=masters, copie=[
            [place(c, x) if c in P_.copie[x] else m for x, m in zip(words, masters)] for c in sorted({c for x in words for c in P_.copie[x]})])
    for c, constants in P_.cost.items():
        for x, v in constants.items():
            init[c][reg(c, x)] = v                          # also when it is 0: only what is in `init` is a constant (ISA-v4.md §2.5)
    outputs = {name: dict(w=w, parole=[place(P_.posto_uscita[x], x) for x in words]) for name, w, words in W.uscite}
    table = list(W.tabella)
    cores = {z.core for z in graph.nodes} | {z.dest for z in graph.nodes if z.tipo in ('invio', 'copia')} | set(init) | \
            {d['core'] for d in memories.values()}
    # batches: every input before the first XRCV, every output together
    batches, places = [], collections.defaultdict(list)
    for c, words in graph.cassette.items():
        for q, x in enumerate(words):
            places[x].append([c, q])
    inputs = [dict(ingresso=[d['nome'], j], posti=sorted(places[x])) for d in W.ingressi.values() for j, x in enumerate(d['parole']) if x in places]
    if inputs:
        batches.append(dict(tipo='ingresso', da='host', a=0, scadenza=min(z.t for z in graph.nodes if graph.is_xrcv(z)), voci=inputs))
    if graph.slots:
        # in the order in which the words leave: the collector takes together only words of the same row, and the others wait in a short queue
        sent = sorted((z.t, z.core, z.dest) for z in graph.nodes if z.tipo == 'xinvio')
        batches.append(dict(tipo='uscita', da=0, a='host', voci=[dict(casella=s, uscita=list(graph.slots[s])) for _t, _core, s in sent]))
    doc = dict(isa=5 if with_lane else 4, voli=1, F=1, NX=graph.NX, NY=graph.NY, R=R, Rn=RN, Rnd=0, W=memory_words, P=P, L=graph.L,
               Cp=CASSETTE, X=1, Q=2, vcpl=max(result.vcpl, graph.L), lotti=batches, condizioni=[], derivati=[], registri=registers,
               uscite=outputs, memorie=memories, ingressi={d['nome']: dict(w=d['w']) for d in W.ingressi.values()},
               core=[dict(fpga=0, core=c, Rd=0, init=sorted(map(list, init[c].items())), tabella=table, cassetta=[]) for c in sorted(cores - {lane})])
    data = b''
    if with_lane:
        nop = lambda n: LANE_ISA.codifica(paths.LANE_TABLE, 'NOP', n=n)
        entry = dict(fpga=0, init=sorted(map(list, init[lane].items())), tabella=table, posti=[_line_up(s, nop) for s in fast])
        voices, data, digest = LANE_ISA.scrivi_corsie([entry])
        doc.update(Lf=graph.Lf, Sc=graph.Sc, Pc=4096, corsie=voices, corsia_sha256=digest)
    nop = lambda n: ISA.codifica(paths.TABLE4, 'NOP', n=n)
    return doc, {(0, c): _line_up(normal[c], nop) for c in sorted(cores - {lane})}, data


def memory_words(W, every):
    return dividi4.parole_locali(W, every)
