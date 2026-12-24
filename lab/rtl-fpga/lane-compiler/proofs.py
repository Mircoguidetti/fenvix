"""Proofs P1, P2, P3, P5, P6 and P9 of the plan (docs/rtl-fpga/lane-compiler/PIANO.md §4). P4 is `mutations.py`; P7 and P8 are `chips.py`.

    python proofs.py p1|p2|p3|p5|p6|p9 [--count N] [--from SEED] [--processes 4] [--chip FILE.fnx --torus 8x8 --memories-every 4]

Exit code 1 when a proof does not pass. A proof also fails when one of the situations it has to cover never happened (`NEEDS`, `CHIP_NEEDS`).
"""
import argparse
import collections
import copy
import multiprocessing as mp
import random
import re
import sys
import time
import types

import paths
import circuits
import compile_lane as C
import dividi4
import fast_run
import fnx
import graph as G
import interprete
import lane_registers
import modello_v5 as V5
import schedule as S
import search
import verify_program
from calendario import ErroreCalendario
from calendario_vincolato import ErroreTetto
from dividi import ErroreDividi

SHORT = types.SimpleNamespace(rounds=3, step_rounds=1, steps=6, patience=3)
COUNTS = {'p1': 300, 'p2': 2400, 'p3': 400, 'p5': 300, 'p6': 200, 'p9': 300}


class Different(AssertionError):
    pass


def same(what, ours, theirs):
    if ours != theirs:
        raise Different(f'{what}: {str(ours)[:200]} instead of {str(theirs)[:200]}')


def options(r):
    """torus, cores with memory, placement seed and latencies"""
    NX, NY = r.choice([(1, 1), (2, 1), (1, 3), (2, 2), (3, 2), (4, 3), (4, 4)])
    N = r.choice([n for n in (1, 2, 4) if n <= NX * NY])
    L = r.choice([5, 9, 14, 14])
    return types.SimpleNamespace(NX=NX, NY=NY, N=N, seed=r.randint(1, 5), L=L, Lf=r.choice([2, 3, 4, 4]), Sc=r.choice([1, 2, 4, 4, 9]),
                                 depth=r.choice([256, 256, 6, 3, 2, 1]))


def prepare(seed, keep=True):
    """-> (chip, options, FNX-W, placement, random numbers) or the reason why the front end refuses the circuit"""
    r = random.Random(seed)
    f, o = circuits.circuit(seed), options(r)
    if seed % 40 == 7:
        o.NX, o.NY, o.depth = 4, 4, 256
    try:
        W, _removed = C.front_end(f, keep_dead_state=keep)
        return f, o, W, dividi4.dividi(W, {}, o.NX, o.NY, o.N, o.seed, 2), r
    except (C.CompileError, ErroreDividi) as e:
        return str(e)


def random_lane(W, chains, r):
    """a random set of instructions for the lane, whole chains"""
    free = [k for k, d in enumerate(W.istr) if d['nome'] not in ('SET', *G.MEMORY)]
    share = r.choice([.1, .3, .6, 1])
    return {k for k in chains.close({k for k in free if r.random() < share})}


# -------------------------------------------------------------------------------------------------------------------- P1
def compare_schedule(kind, W, div, o, rounds, seen):
    """one placement (lane included): ours and the reference, node by node"""
    ours, theirs = kind(W, div, o.L, o.Lf, o.Sc), kind(W, div, o.L, o.Lf, o.Sc)
    import reference as REF
    plain = kind is REF.PlainGraph
    S.fixed_values = REF.fixed_values if plain else REF.FIXED
    try:
        try:
            mine = S.schedule(ours, rounds, o.depth)
        except S.ScheduleStuck:
            mine = None
        try:
            v, history, choice = REF.schedule(theirs, rounds, o.depth)
        except ErroreTetto:
            v = None
    finally:
        S.fixed_values = REF.FIXED
    if v is None:                                           # the reference stops at the first round that gets stuck; ours keeps the best before
        if mine is not None and all(h > 0 for h in mine.history):
            raise Different('the reference gets stuck, ours does not')
        seen['stuck'] += 1
        return
    if mine is None:
        raise Different('ours gets stuck, the reference does not')
    same('history', mine.history, history)
    same('VCPL', mine.vcpl, v)
    same('cycles', [z.t for z in ours.nodes], [z.t for z in theirs.nodes])
    lane = {z.n for z in ours.nodes if z.core == ours.lane}
    same('slots', {n: mine.slot[n] for n in lane}, choice['posto'])
    same('ports', {n: p for n, p in enumerate(mine.port) if p >= 0}, choice['porta'])
    same('critical chain', mine.chain, [z.n for z, _w in paths.calendario_corsia.catena_critica(theirs.plan, REF.rules(theirs))])
    same('banks', mine.bank, {x: b for (_c, x), b in choice['banco'].items()})
    seen['schedules'] += 1
    seen['schedules with a lane'] += bool(lane)
    seen['nodes'] += len(ours.nodes)
    if o.depth < 256 and lane:
        seen['full banks change the schedule'] += [z.t for z in ours.nodes] != _times(kind(W, div, o.L, o.Lf, o.Sc), rounds, plain)


def _times(graph, rounds, plain):
    import reference as REF
    S.fixed_values = REF.fixed_values if plain else REF.FIXED
    try:
        S.schedule(graph, rounds)
    finally:
        S.fixed_values = REF.FIXED
    return [z.t for z in graph.nodes]


def compiler_cycles(W, div, o):
    """no lane: the same cycles as the compiler v4"""
    import reference as REF
    import tempi
    ours = REF.PlainGraph(W, div, o.L, o.Lf, o.Sc)
    S.fixed_values = REF.fixed_values
    try:
        v = S.schedule(ours).vcpl
    finally:
        S.fixed_values = REF.FIXED
    P = tempi.nodi(W, div, o.L, {})
    tempi.tempi(P, div.NX, div.NY, o.L)
    same('cycles of the compiler v4', [z.t for z in ours.nodes], [z.t for z in P.nodi])
    same('VCPL of the compiler v4', v, P.vcpl)


def compare_chains(W, div, r, seen):
    """whole chains: the same set as `con_catene`"""
    import corsia_lr10
    chains, nodes = G.Chains(W), S.paths.tempi.nodi(W, div, 14, {}).nodi
    movable = [z.n for z in nodes if z.tipo == 'op' and W.istr[z.k]['nome'] not in G.MEMORY]
    picked = {n for n in movable if r.random() < .15}
    d, _n, _r = corsia_lr10.con_catene(paths.calendario_corsia.divisione_con_corsia)(W, div, nodes, picked, 'gruppo', 8)
    theirs = {k for k, c in d.core.items() if c == div.NX * div.NY}
    same('whole chains', chains.close({nodes[n].k for n in picked}), theirs)
    seen['chains that needed closing'] += theirs != {nodes[n].k for n in picked}


def compare_search(kind, W, div, o, seen, opts):
    """the whole search: the same first choice, then the same VCPL at each step"""
    import reference as REF
    saved, old = search.Graph, S.fixed_values
    search.Graph, S.fixed_values = kind, REF.fixed_values if kind is REF.PlainGraph else REF.FIXED
    try:
        s = search.Search(W, div, o.L, o.Lf, o.Sc, o.depth, opts)
        try:
            best = s.with_lane(s.without_lane())
        except S.ScheduleStuck:
            best = None
    finally:
        search.Graph, S.fixed_values = saved, old
    if not s.first or best is None or any(type(x) is str for x in s.steps):
        seen['searches without a reference'] += 1           # empty or impossible start, or a full lane on the way: there the reference stops
        return
    try:
        v, n, history = REF.refine(kind, W, div, o.L, o.Lf, o.Sc, o.depth, opts, None, s.first)
    except ErroreTetto:
        seen['searches without a reference'] += 1
        return
    same('steps of the search', s.steps, history)
    same('VCPL and lane instructions of the search', (best.vcpl, len(best.instructions)), (v, n))
    seen['searches'] += 1


def p1_case(seed):
    import reference as REF
    seen = collections.Counter()
    x = prepare(seed)
    if type(x) is str:
        return {'refused by the front end': 1}
    _f, o, W, div, r = x
    chains = G.Chains(W)
    compiler_cycles(W, div, o)
    compare_chains(W, div, r, seen)
    for kind in (REF.PlainGraph, G.Graph):
        for lane in ((), random_lane(W, chains, r)):
            compare_schedule(kind, W, G.with_lane(div, lane), o, r.choice([0, 1, 4]), seen)
        compare_search(kind, W, div, o, seen, SHORT)
    return seen


def p1_chip(chip, NX, NY, N, tell):
    import reference as REF
    seen, W = collections.Counter(), C.front_end(chip, keep_dead_state=True)[0]
    div = dividi4.dividi(W, {}, NX, NY, N, 1, 2)
    o = types.SimpleNamespace(L=C.L, Lf=C.LF, Sc=C.SC, depth=256)
    r = random.Random(1)
    compiler_cycles(W, div, o)
    compare_chains(W, div, r, seen)
    lane = G.Chains(W).close({k for k, d in enumerate(W.istr) if d['nome'] not in ('SET', *G.MEMORY) and r.random() < .3})
    for kind in (REF.PlainGraph, G.Graph):
        for depth in (256, 24):
            o.depth = depth
            compare_schedule(kind, W, G.with_lane(div, lane), o, 1, seen)
        o.depth = 256
        compare_search(kind, W, div, o, seen, types.SimpleNamespace(rounds=2, step_rounds=1, steps=8, patience=8))
        tell(f'{kind.__name__}: {dict(seen)}')
    return seen


P1_NEEDS = ('schedules with a lane', 'full banks change the schedule', 'stuck', 'searches', 'chains that needed closing')


# -------------------------------------------------------------------------------------------------------------------- P2
def reads_by_core(graph):
    """input words that each core must have, from the FNX-W and the placement, without looking at the nodes"""
    W, P, core = graph.W, graph.plan, graph.div.core
    inputs = {x for d in W.ingressi.values() for x in d['parole']}
    out = {(d[f], core[k]) for k, d in enumerate(W.istr) if d['nome'] != 'SET' for f in 'abcd' if f in d and d[f] in inputs}
    out |= {(n, P.padrone[x]) for s in W.stato.values() for x, n in zip(s['parole'], s['next']) if n in inputs}
    return out | {(x, P.posto_uscita[x]) for _n, _w, xs in W.uscite for x in xs if x in inputs}


def check_nodes(graph):
    """one XRCV for each input word and core that reads it, one XSEND for each output word"""
    want = reads_by_core(graph)
    have = collections.Counter((z.scrive, z.core) for z in graph.nodes if graph.is_xrcv(z))
    same('XRCV of the normal cores', [k for k, n in have.items() if n != 1], [])
    normal, fast = {k for k in want if k[1] != graph.lane}, {x for x, c in want if c == graph.lane}
    if not normal <= set(have) or {x for x, _c in set(have) - normal} != {x for x in fast if not any(y == x for y, _c in normal)}:
        raise Different(f'XRCV: {sorted(have)} for the readers {sorted(want)}')
    inputs = {x for x, _c in have}
    same('inputs sent to the lane', sorted(z.x for z in graph.nodes if z.tipo == 'invio' and z.dest == graph.lane and z.x in inputs), sorted(fast))
    same('XSEND', sorted(z.legge[0] for z in graph.nodes if z.tipo == 'xinvio'), sorted(x for _n, _w, xs in graph.W.uscite for x in xs))


def situations(graph, result, depth, seen):
    """what this program makes the machine do"""
    lane, P = graph.lane, graph.plan
    seen['state in the lane'] += any(c == lane for c in P.padrone.values())
    seen['copy of a state in the lane'] += any(lane in c for c in P.copie.values())
    seen['constant in the lane'] += bool(P.cost.get(lane))
    seen['output made in the lane'] += any(c == lane for c in P.posto_uscita.values())
    inputs = {x for xs in graph.cassette.values() for x in xs}
    seen['input read by the lane'] += any(z.tipo == 'invio' and z.dest == lane and z.x in inputs for z in graph.nodes)
    ready = collections.defaultdict(int)
    for z, succ in zip(graph.nodes, graph.succ):
        for n, c in succ:
            ready[n] = max(ready[n], z.t + c)
    sends = [(ready[z.n], z.t) for z in graph.nodes if z.tipo == 'xinvio' and z.core == lane]
    seen['two XSEND of the lane ready together'] += any(a[0] <= b[1] < a[1] for a in sends for b in sends)
    if depth < 256:
        other = graph.__class__(graph.W, graph.div, graph.L, graph.Lf, graph.Sc)
        S.schedule(other, len(result.history) - 1)
        seen['a node waits for a full bank'] += [z.t for z in other.nodes] != [z.t for z in graph.nodes]
    last = {}
    for z in graph.nodes:
        if z.core == lane:
            for x in z.legge:
                last[x] = max(last.get(x, 0), z.t)
    events = [e for z in graph.nodes if z.tipo == 'invio' and z.dest == lane for e in ((z.t, 1), (last[z.x], -1))]
    alive = most = sum(lane in c for c in P.copie.values())
    for _t, d in sorted(events):
        alive += d
        most = max(most, alive)
    seen['more than 256 live arrivals in the lane'] += most > 256


def same_cycle_rewrite(p, seen):
    """a register read in the very cycle in which another instruction rewrites it"""
    reads, writes = set(), set()
    for t, c, op, v in fast_run.Machine.listing(p):
        reads |= {(t, c, v[f]) for f in 'abcd' if f in v}
        if op not in ('XSEND', 'LST'):
            writes.add((t, v['core'] if op == 'SEND' else c, v['rd']))
    seen['read in the cycle of a rewrite'] += bool(reads & writes)


def run_both(f, p, seed, seen, slow=True, free=4, single=2):
    """the program in the reference machine and in the fast one, against the FNX-IR interpreter: outputs, registers, memories"""
    r, rif, fast = random.Random(seed), interprete.Interprete(f), fast_run.Machine(p, '-O0')
    steps = [{n: circuits.biased(r, w) for _i, n, w in f.ingressi} for _ in range(free + single)]
    names = {d['nome']: i for i, d in f.regs.items()}, {d['nome']: i for i, d in f.mems.items()}
    machine = (V5 if p.isa == 5 else paths.MODEL4).Macchina(p, seed) if slow else None
    want = []

    def state(where, m):
        for n, i in names[0].items():
            if n in p.registri:
                same(f'{where}: register {n}', m.leggi_registro(n) if m is machine else m.register(n), rif.R[i])
        for n, i in names[1].items():
            if n in p.memorie:
                same(f'{where}: memory {n}', list(m.leggi_memoria(n) if m is machine else m.memory(n)), list(rif.M[i]))

    def outputs(k, u):
        got = dict.fromkeys(want[k], 0)
        for (n, j), v in u.items():
            got[n] |= v << 16 * j
        same(f'Vcycle {k}: outputs', got, want[k])
    for k, v in enumerate(steps):
        rif.imposta(v)
        want.append(dict(rif.valuta()))
        same(f'Vcycle {k}: outputs of the fast run', fast.vcycle(v), want[k])
        rif.fronte()
        state(f'Vcycle {k}, fast', fast)
        if slow and k == free - 1:                          # several Vcycles in a row, then one at a time; every free register is random before
            machine.avvelena()
            for j, u in machine.corsa(free, lambda j: steps[j]).items():
                outputs(j, u)
        elif slow and k >= free:
            machine.avvelena()
            for j, u in machine.corsa(1, lambda j: steps[j]).items():
                outputs(j, u)
        if slow and k >= free - 1:
            state(f'Vcycle {k}', machine)
    seen['Vcycles'] += len(steps)
    seen['carry 1 read in the lane'] += bool(fast.carries[1])
    seen['carry 1 read in a normal core'] += bool(fast.carries[0])


REFUSALS = (ErroreCalendario, S.ScheduleStuck, G.GraphError, C.CompileError, lane_registers.LaneFull)


def build(seed, W, o, div, r, lane=True, opts=SHORT):
    """a finished candidate: half the seeds let the search choose, the other half put random instructions in the lane"""
    s = search.Search(W, div, o.L, o.Lf, o.Sc, o.depth, opts)
    if not lane:
        return s.without_lane()
    if seed % 40 == 7:                                      # a `reducer`: the folds in the lane, the sums outside
        return s.attempt(s.chains.close({k for k, d in enumerate(W.istr) if d['nome'] in ('XOR', 'AND', 'LUT')}), 0)
    if seed // 4 % 2:
        return s.attempt(random_lane(W, s.chains, r), r.choice([0, 2]))
    return s.with_lane(s.without_lane())


def program(candidate, o):
    doc, words, data = C.finish(candidate, o.N, o.depth)
    return doc, words, data, C.check(doc, words, data, candidate.graph.W, o.N)[0]


def p2_case(seed):
    seen, x = collections.Counter(), prepare(seed, keep=seed % 3 > 0)
    if type(x) is str:
        return {'refused by the front end': 1}
    f, o, W, div, r = x
    for lane in (True, False) if seed % 4 == 1 else (True,):
        try:
            candidate = build(seed, W, o, div, r, lane)
            doc, words, data, p = program(candidate, o)
        except REFUSALS as e:
            seen[f'refused: {re.sub("[0-9]+", "#", str(e))[:60]}'] += 1
            continue
        same('kind of program', doc['isa'], 5 if candidate.graph.lane_used else 4)
        first = min((t for t, _c, op, _v in fast_run.Machine.listing(p) if op == 'XRCV'), default=None)
        same('last cycle for the inputs', [b['scadenza'] for b in doc['lotti'] if b['tipo'] == 'ingresso'], [] if first is None else [first])
        check_nodes(candidate.graph)
        situations(candidate.graph, candidate.result, o.depth, seen)
        same_cycle_rewrite(p, seen)
        run_both(f, p, seed, seen)
        seen['programs with the lane' if doc['isa'] == 5 else 'programs without the lane'] += 1
    return seen


P2_NEEDS = ('carry 1 read in the lane', 'carry 1 read in a normal core', 'state in the lane', 'copy of a state in the lane', 'constant in the lane',
            'output made in the lane', 'input read by the lane', 'two XSEND of the lane ready together', 'a node waits for a full bank',
            'more than 256 live arrivals in the lane', 'read in the cycle of a rewrite', 'programs with the lane', 'programs without the lane')


# -------------------------------------------------------------------------------------------------------------------- P3
def unpack(doc, words, data):
    """every stream as a list of [cycle, instruction, fields], so that it can be spoiled and packed again"""
    out = {}
    for (_f, c), ws in words.items():
        out[c, None] = [paths.ISA.decodifica(paths.TABLE4, w) for w in ws]
    for lane in doc.get('corsie', ()):
        for s, (first, n) in enumerate(lane['posti']):
            out['lane', s] = [paths.LANE_ISA.decodifica(paths.LANE_TABLE, int.from_bytes(data[16 * i:16 * i + 16], 'little')) for i in range(first, first + n)]
    for key, stream in out.items():
        t, rows = 0, []
        for op, v in stream:
            if op != 'NOP':
                rows.append([t, op, v])
            t += v['n'] if op == 'NOP' else 1
        out[key] = rows
    return out


def pack(doc, streams):
    doc, words = copy.deepcopy(doc), {}

    def line(rows, code):
        out, t = [], 0
        for q, op, v in sorted(rows, key=lambda x: x[0]):
            if q > t:
                out.append(code('NOP', dict(n=q - t, u=0)))
            out.append(code(op, v))
            t = q + 1
        return out
    normal = lambda op, v: paths.ISA.codifica(paths.TABLE4, op, **({'n': v['n']} if op == 'NOP' else v))
    fast = lambda op, v: paths.LANE_ISA.codifica(paths.LANE_TABLE, op, **v)
    for (c, s), rows in streams.items():
        if s is None:
            words[0, c] = line(rows, normal)
    data = b''
    if 'corsie' in doc:
        lane = doc['corsie'][0]
        entry = dict(lane, posti=[line(streams['lane', s], fast) for s in range(8)])
        doc['corsie'], data, doc['corsia_sha256'] = paths.LANE_ISA.scrivi_corsie([entry])
    return doc, words, data


def spoil(doc, streams, r):
    """changes one thing -> its name, or None when this program has nothing of that kind"""
    rows = [(key, x) for key, s in streams.items() for x in s]
    of = lambda *ops: [(k, x) for k, x in rows if x[1] in ops]
    pick = lambda seq: r.choice(seq) if seq else None

    def register():
        key, x = r.choice(rows)
        field = r.choice([f for f in x[2] if f in ('rd', 'a', 'b', 'c', 'd')])
        other = pick([y[2][g] for k, y in rows if k[0] == key[0] for g in 'abcd' if g in y[2]])
        x[2][field] = r.choice([x[2][field] ^ 1, other if other is not None else 0])

    def constant():
        _k, x = r.choice([(k, x) for k, x in rows if {'k', 'lo', 'v', 'slot', 'base', 'posto', 'f'} & set(x[2])])
        f = r.choice([f for f in x[2] if f in ('k', 'lo', 'v', 'slot', 'base', 'posto', 'f')])
        x[2][f] = max(0, x[2][f] + r.choice([-1, 1]))

    def opcode():
        _k, x = r.choice(of('ADD', 'SUB', 'AND', 'OR', 'XOR', 'SEQ', 'SLTU', 'MUL', 'SHL', 'SHR', 'ADDC', 'SUBB'))
        same_shape = next(g for g in (('ADD', 'SUB', 'AND', 'OR', 'XOR', 'SEQ', 'SLTU', 'MUL'), ('SHL', 'SHR'), ('ADDC', 'SUBB')) if x[1] in g)
        x[1] = r.choice([op for op in same_shape if op != x[1]])

    def cycle():
        key, x = r.choice(rows)
        x[0] = max(0, x[0] + r.choice([-9, -1, 1, 9]))

    def late():
        r.choice(rows)[1][0] = doc['vcpl'] - 1

    def swap_cycles():
        _k, x = r.choice(rows)
        key = next(k for k, y in rows if y is x)
        y = r.choice(streams[key])
        x[0], y[0] = y[0], x[0]

    def swap_stores():
        by_core = collections.defaultdict(list)
        for k, x in of('LST'):
            by_core[k].append(x)
        x, y = r.sample(r.choice([v for v in by_core.values() if len(v) > 1]), 2)
        x[0], y[0] = y[0], x[0]

    def load_after_store():
        k, x = r.choice(of('LLD'))
        y = r.choice([y for q, y in of('LST') if q == k])
        x[0], y[0] = y[0], x[0]

    def remove():
        key, x = r.choice(rows)
        streams[key].remove(x)

    def repeat():
        key, x = r.choice(rows)
        streams[key].append([max(z[0] for z in streams[key]) + 1, x[1], dict(x[2])])

    def first_value():
        core = r.choice([k for k in [*doc['core'], *doc.get('corsie', ())] if k['init']])
        r.choice(core['init'])[1] ^= 1 << r.randrange(16)

    def no_first_value():
        core = r.choice([k for k in [*doc['core'], *doc.get('corsie', ())] if k['init']])
        core['init'].remove(r.choice(core['init']))

    def table():
        for k in r.sample([*doc['core'], *doc.get('corsie', ())], 1):
            k['tabella'][r.choice([v['f'] for _k, (_t, _o, v) in of('LUT')])] ^= 1 << r.randrange(16)

    def place():
        x = r.choice([p for d in (doc['registri'], doc['uscite']) for v in d.values() for p in v.get('padrone', v.get('parole'))])
        x[2] ^= 1

    def name():
        part = doc[r.choice([k for k in ('registri', 'uscite', 'memorie', 'ingressi') if doc[k]])]
        part.pop(r.choice(sorted(part)))

    def width():
        part = doc[r.choice([k for k in ('registri', 'uscite', 'memorie', 'ingressi') if doc[k]])]
        part[r.choice(sorted(part))]['w'] += r.choice([-1, 1, 16])

    def batch():
        v = r.choice(r.choice(doc['lotti'])['voci'])
        if 'uscita' in v:
            u = r.choice([y for b in doc['lotti'] if b['tipo'] == 'uscita' for y in b['voci']])
            v['uscita'], u['uscita'] = u['uscita'], v['uscita']
        else:
            r.choice(v['posti'])[1] ^= 1

    def batch_twice():
        v = r.choice(r.choice(doc['lotti'])['voci'])
        w = r.choice(r.choice(doc['lotti'])['voci'])
        for k in ('uscita', 'casella', 'posti'):
            if k in v and k in w:
                v[k] = copy.deepcopy(w[k])

    def memory():
        m = doc['memorie'][r.choice(sorted(doc['memorie']))]
        m['base'] = max(0, m['base'] + r.choice([-1, 1, doc['W']]))

    def memory_core():
        m = doc['memorie'][r.choice(sorted(doc['memorie']))]
        m['core'] = r.randrange(doc['NX'] * doc['NY'] + 1)

    def destination():
        _k, x = r.choice(of('SEND'))
        x[2]['core'] = r.choice([x[2]['core'] ^ 1, doc['NX'] * doc['NY'] + 1])

    def deadline():
        r.choice([b for b in doc['lotti'] if b['tipo'] == 'ingresso'])['scadenza'] += 1

    def extra_word():
        x = r.choice(list(doc['registri'].values()))
        x['padrone'].append(list(x['padrone'][0]))

    def fpgas():
        doc['F'] += 1
    kinds = [register, register, constant, opcode, cycle, late, swap_cycles, swap_stores, load_after_store, remove, repeat, first_value, no_first_value,
             table, place, name, width, batch, batch_twice, memory, memory_core, destination, deadline, extra_word, fpgas]
    f = r.choice(kinds)
    try:
        f()
    except (IndexError, ValueError, StopIteration):
        return None
    return f.__name__


KINDS_OF_ERROR = set(re.findall(r"self\.wrong\(f?'([^']+)'", open(verify_program.__file__, encoding='utf-8').read()))


def kind_of(message):
    return next(k for k in KINDS_OF_ERROR if re.fullmatch(re.sub(r'\\\{.*?\\\}', '.*', re.escape(k)), message))


def p3_case(seed):
    seen, x = collections.Counter(), prepare(seed)
    if type(x) is str or seed % 40 == 7:
        return {'refused by the front end': 1}
    f, o, W, div, r = x
    try:
        candidate = build(seed, W, o, div, r, seed % 5 > 0)
        doc, words, data, _p = program(candidate, o)
    except REFUSALS:
        return {'refused': 1}
    streams = unpack(doc, words, data)
    same('unpack and pack', pack(doc, streams), (doc, words, data))
    for _ in range(30):
        d, s = copy.deepcopy(doc), copy.deepcopy(streams)
        what = spoil(d, s, r)
        if what is None:
            continue
        try:
            d, w, b = pack(d, s)
        except (V5.Errore, paths.ISA.ErroreISA, AssertionError):    # it cannot even be written
            seen['not even a word'] += 1
            continue
        seen['spoiled programs'] += 1
        errors, _counts = verify_program.check(d, w, b, W, o.N)
        for e in errors:
            seen[f'error: {kind_of(e)}'] += 1
        if errors:
            continue
        try:
            p = C.check(d, w, b, W, o.N)[0]
        except C.CheckFailed:
            seen['accepted by verify_program, refused by the contract'] += 1
            continue
        try:
            run_both(f, p, seed, collections.Counter())
        except (Different, V5.ErroreV4, V5.Errore, paths.MODEL4.ErroreV4) as e:
            raise Different(f'spoiled ({what}) and accepted, but wrong: {e}') from None
        seen['accepted, and right'] += 1
    return seen


# -------------------------------------------------------------------------------------------------------------------- P5
def p5_case(seed, chip=None):
    """no broken carry in any schedule tried; without the closing of the chains the compiler stops wherever closing changes something"""
    seen = collections.Counter()
    if chip is None:
        x = prepare(seed)
        if type(x) is str:
            return {'refused by the front end': 1}
        _f, o, W, div, r = x
    else:
        f, NX, NY, N = chip
        W, r = C.front_end(f, keep_dead_state=True)[0], random.Random(1)
        o, div = types.SimpleNamespace(L=C.L, Lf=C.LF, Sc=C.SC, depth=256, N=N), dividi4.dividi(W, {}, NX, NY, N, 1, 2)
    opts = SHORT if chip is None else search.DEFAULTS
    s = search.Search(W, div, o.L, o.Lf, o.Sc, o.depth, opts)
    try:
        s.with_lane(s.without_lane())
    except S.ScheduleStuck:
        seen['stuck'] += 1
    seen['carry links checked'] += s.links_checked
    seen['carry links in the chips'] += len(s.chains.links)
    # the fault: chains no longer closed
    faulty = G.Chains(W)
    faulty.close = set
    t = search.Search(W, div, o.L, o.Lf, o.Sc, o.depth, opts, faulty)
    changes = False                                          # would closing have changed one of the sets that the search tried?
    attempt = t.attempt

    def watched(instructions, rounds):
        nonlocal changes
        changes |= s.chains.close(instructions) != set(instructions)
        return attempt(instructions, rounds)
    t.attempt = watched
    try:
        t.with_lane(t.without_lane())
        stopped = False
    except search.BrokenCarry:
        stopped = True
    except S.ScheduleStuck:
        return seen
    same('the fault stops the compiler', stopped, changes)
    seen['faults seen'] += stopped
    return seen


# -------------------------------------------------------------------------------------------------------------------- P6
def p6_case(seed):
    """register by register, every core and the lane: the fast run against the reference machine, from a random state"""
    seen, x = collections.Counter(), prepare(seed)
    if type(x) is str:
        return {'refused by the front end': 1}
    f, o, W, div, r = x
    try:
        p = program(build(seed, W, o, div, r, seed % 5 > 0), o)[3]
    except REFUSALS:
        return {'refused': 1}
    slow, fast = (V5 if p.isa == 5 else paths.MODEL4).Macchina(p, seed), fast_run.Machine(p)
    every_register(p, slow, fast, r, 5, seen)
    same_cycle_rewrite(p, seen)
    return seen


def every_register(p, slow, fast, r, cycles, seen, start=None, inputs=None):
    """`cycles` Vcycles; before each one the state is random (or goes on from `start`), and so is every register that is free"""
    regs = {n: r.getrandbits(x['w']) for n, x in p.registri.items()}
    mems = {n: [r.getrandbits(x['w']) for _ in range(x['profondita'])] for n, x in p.memorie.items()}
    if start:
        regs, mems = start
    for k in range(cycles):
        if k == 0 or not start:
            if not start:
                regs = {n: r.getrandbits(x['w']) for n, x in p.registri.items()}
            slow.ripristina({'j': slow.j, 'registri': regs, 'uscite': {}, 'memorie': mems})
            fast.load(regs, mems)
        slow.avvelena()
        g = slow.fpga[0]
        for c, values in g.V.items():                        # the same garbage in the free registers of both
            at = fast.register_at(c, 0)
            fast.V[at:at + len(values)], fast.C[at:at + len(values)] = values, g.C[c]
        v = inputs(k) if inputs else {n: circuits.biased(r, x['w']) for n, x in p.ingressi.items()}
        u = slow.corsa(1, lambda _j: v)
        out = dict.fromkeys(p.uscite, 0)
        for (n, j), y in (z for by in u.values() for z in by.items()):
            out[n] |= y << 16 * j
        same('outputs', fast.vcycle(v), out)
        for c, values in g.V.items():
            at = fast.register_at(c, 0)
            if fast.V[at:at + len(values)].tolist() != values or fast.C[at:at + len(values)].tolist() != g.C[c]:
                bad = next(i for i, y in enumerate(values) if (y, g.C[c][i]) != (fast.V[at + i], fast.C[at + i]))
                raise Different(f'core {c} register {bad}: {fast.V[at + bad]}, in the reference {values[bad]}')
            seen['registers compared'] += len(values)
        for n in p.memorie:
            same(f'memory {n}', fast.memory(n), list(slow.leggi_memoria(n)))
        seen['Vcycles'] += 1


def p6_by_hand():
    """an instruction reads r5 in the cycle in which another one rewrites it: it must see the old value, also across core and lane"""
    code = lambda op, **v: paths.ISA.codifica(paths.TABLE4, op, **v)
    fast = lambda op, **v: paths.LANE_ISA.codifica(paths.LANE_TABLE, op, **v)
    B = 8 * 256                                              # first register of the bank of slot 0
    place = lambda r, c=0: [0, c, r]
    # core 0: ADD r2 = r0 + r1 (state r0) and at cycle 15 r0 is rewritten; the lane does the same with two slots in one cycle
    normal = [code('OR', rd=2, a=0, b=0, u=0), code('NOP', n=13), code('ADD', rd=3, a=2, b=1, u=0), code('NOP', n=13), code('OR', rd=0, a=3, b=3, u=0)]
    slot0 = [fast('ADD', rd=B + 1, a=B, b=B + 2), fast('NOP', n=3), fast('SHL', rd=B, a=B + 1, k=0)]
    slot1 = [fast('NOP', n=4), fast('OR', rd=B + 256, a=B + 257, b=B)]     # cycle 4: 0 | r_B, while slot 0 rewrites r_B
    voices, data, digest = paths.LANE_ISA.scrivi_corsie([dict(fpga=0, init=[[B, 7], [B + 2, 5], [B + 257, 0]], tabella=[0] * 32, posti=[slot0, slot1] + [[]] * 6)])
    doc = dict(isa=5, voli=1, F=1, NX=1, NY=1, R=2048, Rn=256, Rnd=0, W=16, P=4096, L=14, Lf=4, Sc=4, Pc=4096, Cp=256, X=1, Q=2, vcpl=43, lotti=[],
               condizioni=[], derivati=[], corsie=voices, corsia_sha256=digest, memorie={}, ingressi={},
               core=[dict(fpga=0, core=0, Rd=0, init=[[0, 3], [1, 1]], tabella=[0] * 32, cassetta=[])],
               registri={'s': dict(w=16, padrone=[place(0)], copie=[]), 't': dict(w=16, padrone=[place(B, 1)], copie=[])},
               uscite={'old': dict(w=16, parole=[place(B + 256, 1)])})
    p = V5.Programma(doc, {(0, 0): normal}, data)
    slow, fast_ = V5.Macchina(p), fast_run.Machine(p)
    for k in range(3):
        slow.corsa(1)
        fast_.vcycle({})
        same('state by hand', (fast_.register('s'), fast_.register('t')), (4 + k, 12 + 5 * k))
        same('value read while it is rewritten', fast_.output('old'), 7 + 5 * k)
        same('reference by hand', (slow.leggi_registro('t'), slow.leggi_uscita('old')), (12 + 5 * k, 7 + 5 * k))


# ------------------------------------------------------------------------------------------------- P9, big shapes: no refusal without a reason
def _xor(f, w, a, b):
    return f.op('xor', w, [a, b])


def _registers(f, n, r):
    """a register and an output for each word, each next value from its neighbour"""
    d, w = f.ingresso('d', 16), r.choice((1, 16))
    qs = [f.registro(f'r{i}', w, i & 1) for i in range(n)]
    for i, q in enumerate(qs):
        f.prossimo(q, _xor(f, w, qs[i - 1], f.op('extract', w, [d], [0])))
        f.uscita(f'o{i}', q)


def _straight(f, n, r):
    """input words that go straight out, some of them twice, and some also read"""
    d, q = f.ingresso('d', 16 * n), f.registro('q', 16, 0)
    f.prossimo(q, _xor(f, 16, q, f.op('extract', 16, [d], [16 * r.randrange(n)])))
    f.uscita('d', d)
    f.uscita('q', q)
    if r.random() < 0.5:
        f.uscita('part', f.op('extract', 16 * (n // 2), [d], [0]))


def _inputs(f, n, _r):
    """a register for each input word, one output"""
    d = f.ingresso('d', 16 * n)
    qs = [f.registro(f'r{i}', 16, 0) for i in range(n)]
    for i, q in enumerate(qs):
        f.prossimo(q, _xor(f, 16, qs[i - 1], f.op('extract', 16, [d], [16 * i])))
    f.uscita('o', qs[0])


def _chain(f, n, r):
    """operations one after the other, with outputs along the way"""
    d, q = f.ingresso('d', 16), f.registro('q', 16, 1)
    x, every = q, r.choice((1, 2, 50))
    for i in range(n):
        x = f.op(('add', 'mul', 'xor')[i % 3], 16, [x, d])
        if i % every == 0:
            f.uscita(f'o{i}', x)
    f.prossimo(q, x)


def _fan(f, n, _r):
    """one register and one input read everywhere"""
    d, q = f.ingresso('d', 16), f.registro('q', 16, 1)
    f.prossimo(q, f.op('add', 16, [q, d]))
    for i in range(n):
        x = f.registro(f'r{i}', 16, i)
        f.prossimo(x, f.op('add', 16, [_xor(f, 16, x, d), q]))
        f.uscita(f'o{i}', x)


def _wide(f, n, _r):
    """one very wide sum: a carry chain of n words"""
    d, q = f.ingresso('d', 16 * n), f.registro('q', 16 * n, 1)
    f.prossimo(q, f.op('add', 16 * n, [q, d]))
    f.uscita('q', q)


def _memories(f, n, _r):
    """memories 32 words wide, all written from inputs; they stay in the few cores that hold memories"""
    many = max(1, n // 64)
    d, a = f.ingresso('d', 512 * many), f.ingresso('a', 4)
    for i in range(many):
        m = f.memoria(f'm{i}', 512, 16, f'm{i}')
        f.scrivi(m, f.op('extract', 1, [a], [i & 3]), a, f.op('extract', 512, [d], [512 * i]))
        f.uscita(f'o{i}', f.op('memr', 512, [m, a]))


def _constants(f, n, r):
    """constant outputs next to a small counter"""
    q = f.registro('q', 16, 0)
    f.prossimo(q, f.op('add', 16, [q, f.op('const', 16, [], [1])]))
    f.uscita('q', q)
    f.uscita('k', f.op('const', 16 * n, [], [r.getrandbits(16 * n)]))


def _shared(f, n, r):
    """every input word read in several places; now and then the words also go out"""
    d, many = f.ingresso('d', 16 * n), r.choice((2, 5, 20))
    for i in range(many):
        q = f.registro(f's{i}', 16, i)
        x = q
        for j in range(n):
            x = _xor(f, 16, x, f.op('extract', 16, [d], [16 * j]))
        f.prossimo(q, x)
        f.uscita(f'o{i}', q)
    if r.random() < 0.5:
        f.uscita('d', d)


SHAPES = (_registers, _straight, _inputs, _chain, _fan, _wide, _memories, _constants, _shared)
TORI = ((1, 1), (2, 1), (2, 2), (3, 3), (4, 4), (8, 8))


def p9_case(seed):
    """a chip of an ordinary shape and any size compiles, unless it needs more than a third of some place of the machine; and it runs right"""
    r, seen = random.Random(f'big {seed}'), collections.Counter()
    shape, (NX, NY), lane = SHAPES[seed % len(SHAPES)], r.choice(TORI), r.random() < 0.6
    f, n, every = fnx.Fnx(), round(100 * (32 if shape in (_registers, _constants) else 12) ** r.random()), r.choice((1, 2, 4)) if NX * NY > 3 else 1
    f.nome, f.clock = 'big', 'clk'
    shape(f, n, r)
    f = fnx.leggi_testo(f.testo())
    what = f'{shape.__name__[1:]}, {n} words, torus {NX}x{NY}, memories in 1 core of {every}, {"with" if lane else "without"} lane'
    try:
        p = C.compile_chip(f, NX, NY, every, (1,), lane, options=SHORT)
    except C.CompileError as e:
        W, _removed = C.front_end(f)
        inputs, outputs = sum(len(d['parole']) for d in W.ingressi.values()), sum(len(x) for _n, _w, x in W.uscite)
        used = dict(program=(len(W.istr) + inputs + outputs) / (NX * NY * 4096), inputs=inputs / (NX * NY * 256), registers=n / (NX * NY * 2048),
                    chain=(shape is _wide) * 2 * n / 2048)          # a carry chain stays in one core with its state, or in the lane
        if str(e).count(': registers: ') and shape in (_wide, _shared):       # one core reads them all: what has no place there lives in its network registers
            used['network registers'] = (n - 256) / 256
        if max(used.values()) < 1 / 3:
            raise Different(f'{what}: refused, and it uses only {({k: round(v, 2) for k, v in used.items()})}: {e}') from None
        seen['refused, with a reason'] += 1
        return seen
    run_both(f, p.machine, seed, seen, slow=False, free=2, single=1)
    seen[f'compiled: {shape.__name__[1:]}'] += 1
    seen['waits for the collector'] += p.doc['vcpl'] > p.candidate.vcpl
    seen['with the lane'] += p.doc['isa'] == 5
    return seen


P9_NEEDS = (*(f'compiled: {x.__name__[1:]}' for x in SHAPES), 'refused, with a reason', 'waits for the collector', 'with the lane')


# -------------------------------------------------------------------------------------------------------------------- running them
CASES = {'p1': p1_case, 'p2': p2_case, 'p3': p3_case, 'p5': p5_case, 'p6': p6_case, 'p9': p9_case}
NEEDS = {'p1': P1_NEEDS, 'p2': P2_NEEDS, 'p3': tuple(f'error: {k}' for k in sorted(KINDS_OF_ERROR)), 'p5': ('carry links checked', 'faults seen'),
         'p6': ('read in the cycle of a rewrite', 'registers compared'), 'p9': P9_NEEDS}
CHIP_NEEDS = {'p1': ('schedules with a lane', 'searches', 'chains that needed closing'), 'p5': ('carry links checked',)}


def one(job):
    proof, seed = job
    try:
        return seed, dict(CASES[proof](seed)), None
    except Exception as e:                                   # any exception is a failed proof: the seed is enough to see it again
        return seed, {}, f'{type(e).__name__}: {e}'


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('proof', choices=CASES)
    a.add_argument('--count', type=int)
    a.add_argument('--from', dest='first', type=int, default=0)
    a.add_argument('--processes', type=int, default=4)
    a.add_argument('--chip')
    a.add_argument('--torus', default='4x4')
    a.add_argument('--memories-every', type=int, default=4)
    x = a.parse_args()
    t0 = time.time()
    if x.chip:
        with open(x.chip, encoding='utf-8') as h:
            f = fnx.leggi_testo(h.read())
        NX, NY = map(int, x.torus.split('x'))
        try:
            seen = {'p1': lambda: p1_chip(f, NX, NY, x.memories_every, lambda s: print(s, flush=True)),
                    'p5': lambda: p5_case(None, (f, NX, NY, x.memories_every))}[x.proof]()
        except AssertionError as e:
            print(f'{x.proof.upper()} on {x.chip} DOES NOT PASS: {e}')
            return 1
        must = CHIP_NEEDS[x.proof]
        never = [k for k in must if not seen[k]]
        print(f'{x.proof.upper()} on {x.chip}, torus {x.torus}: {f"DOES NOT PASS, never happened: {never}" if never else "passes"}, {dict(seen)}, '
              f'{time.time() - t0:.0f} s')
        if x.proof == 'p5' and not seen['faults seen']:
            print('  here closing the chains changes nothing, so the fault could not be tried on this chip')
        return int(bool(never))
    count = x.count or COUNTS[x.proof]
    total, failed = collections.Counter(), []
    if x.proof == 'p6':
        p6_by_hand()
    with mp.get_context('fork').Pool(x.processes) as pool:
        for seed, seen, error in pool.imap_unordered(one, [(x.proof, s) for s in range(x.first, x.first + count)], chunksize=4):
            total.update(seen)
            if error:
                failed.append((seed, error))
    for k, v in sorted(total.items()):
        print(f'  {k}: {v}')
    for seed, error in sorted(failed)[:10]:
        print(f'  seed {seed}: {error[:400]}')
    never = [k for k in NEEDS[x.proof] if not total[k]]
    if never:
        print(f'  never happened: {never}')
    print(f'{x.proof.upper()} {"DOES NOT PASS" if failed or never else "passes"}: {count} circuits from seed {x.first}, {len(failed)} failed, {time.time() - t0:.0f} s')
    return int(bool(failed or never))


if __name__ == '__main__':
    sys.exit(main())
