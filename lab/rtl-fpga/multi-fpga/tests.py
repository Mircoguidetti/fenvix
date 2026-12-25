"""Proofs of docs/rtl-fpga/multi-fpga/PIANO.md §4.

    python tests.py random|circuit|same [--count N] [--from SEED] [--processes 2]

random   M1 and M2: random circuits on 1-8 FPGAs, in the reference machine of the contract against the FNX-IR interpreter
circuit  M4: programs without the lane on the real circuit of the core v4 (Verilator), against its model and the interpreter
same     with every head 0 the schedule is the one of the lane compiler
Exit code 1 when a proof does not pass, or when one of the situations that it has to cover never happened (NEEDS).
"""
import argparse
import collections
import multiprocessing
import random
import re
import sys
import time
import types

import lane
import circuits
import compile_multi as C
import interprete
import modello_v5 as V5

SHORT = types.SimpleNamespace(rounds=3, step_rounds=1, steps=6, patience=3)


class Different(AssertionError):
    pass


def same(what, ours, theirs):
    if ours != theirs:
        raise Different(f'{what}: {str(ours)[:200]} instead of {str(theirs)[:200]}')


def options(r, with_lane):
    NX, NY = r.choice([(1, 1), (2, 1), (1, 3), (2, 2), (3, 2), (4, 3)])
    L = r.choice([3, 5, 9, 14])
    return C.Options(NX, NY, r.choice([n for n in (1, 2, 4) if n <= NX * NY]), r.sample(range(1, 6), r.choice([1, 2])), r.choice([1, 5, 20, 60, 150, 400]),
                     L, r.choice([2, 3] if L > 3 else [2]) if with_lane else 4, r.choice([1, 4, 9]), with_lane, r.choice([0, 3]), r.choice([1, 2, 3, 7, 7]),
                     transport=5, search=SHORT)


def machine_of(p, seed, **kw):
    return (V5 if p.doc['isa'] % 100 == 5 else lane.MODEL4).Macchina(p.machine, seed, **kw)


def compare(f, p, seed, m, runs):
    """the program in the machine `m` against the interpreter: outputs of every Vcycle, state at the end of every run -> pauses in each run"""
    r, rif, pauses = random.Random(seed), interprete.Interprete(f), []
    names = {d['nome']: i for i, d in f.regs.items()}, {d['nome']: i for i, d in f.mems.items()}
    k = 0
    for n in runs:
        steps = {k + i: {x: circuits.biased(r, w) for _i, x, w in f.ingressi} for i in range(n)}
        want = {}
        for j, v in steps.items():
            rif.imposta(v)
            want[j] = dict(rif.valuta())
            rif.fronte()
        before = [getattr(g, 'pause', 0) for g in m.fpga]     # the circuit counts them by itself
        if hasattr(m, 'avvelena'):
            m.avvelena()                                    # every register that should not matter is random
        got = m.corsa(n, lambda j: {x: steps[j][x] if j in steps else 0 for x in p.doc['ingressi']})
        pauses.append([getattr(g, 'pause', 0) - b for g, b in zip(m.fpga, before)])
        for j, u in got.items():
            out = dict.fromkeys(want[j], 0)
            for (x, q), v in u.items():
                out[x] |= v << 16 * q
            same(f'Vcycle {j}: outputs', out, want[j])
        k += n
        for x, i in names[0].items():
            if x in p.doc['registri']:
                same(f'before Vcycle {k}: register {x}', m.leggi_registro(x), rif.R[i])
        for x, i in names[1].items():
            if x in p.doc['memorie']:
                same(f'before Vcycle {k}: memory {x}', list(m.leggi_memoria(x)), list(rif.M[i]))
    return pauses


def situations(p, seen):
    doc, dl = p.doc, collections.defaultdict(set)
    state = [b for b in doc['lotti'] if b['tipo'] == 'stato']
    for b in state:
        for v in b['voci']:
            dl[b['da'], v['casella']].add(b['scadenza'])
    lane_core = doc['NX'] * doc['NY']
    program = [(f, c, t, x) for (f, c), at in p.machine.prog.items() for t, x in at.items()]
    sent = {(f, v['slot']): (c, t) for f, c, t, (op, v) in program if op == 'XSEND'}
    seen['a deadline over 0'] += any(b['scadenza'] for b in state)
    seen['a word that leaves so late that only its deadline allows it'] += any(sent[b['da'], v['casella']][1] + doc['L'] + doc['X'] > doc['vcpl'] for b in state for v in b['voci'])
    seen['an exchange longer than the Vcycle'] += bool(state) and doc['X'] > doc['vcpl']
    seen['a word for two FPGAs with two deadlines'] += any(len(d) > 1 for d in dl.values())
    seen['the lane sends to another FPGA'] += any(sent[b['da'], v['casella']][0] == lane_core for b in state for v in b['voci'])
    foreign = {(b['a'], c, q) for b in state for v in b['voci'] for c, q in v['posti']}
    places = {(f, c, v['rd'], t) for f, c, t, (op, v) in program if op == 'XRCV' and (f, c, v['posto']) in foreign}
    for f, c, rd, t in places:                              # the first SEND after it that reads the same register, before anyone writes it again
        seen['a word of another FPGA enters the lane'] += any(ff == f and cc == c and op == 'SEND' and v['a'] == rd and v['core'] == lane_core and tt > t for ff, cc, tt, (op, v) in program)
    seen['three copies on their way'] += doc['Q'] > 2
    seen[f'{doc["F"]} FPGAs'] += 1


def random_case(seed):
    r, seen = random.Random(f'multi {seed}'), collections.Counter()
    f, F, with_lane = circuits.circuit(seed), r.choice([1, 2, 2, 3, 4, 4, 6, 8]), seed % 2 == 1
    if seed % 40 == 7 and F == 1:
        F = 2
    try:
        p = C.compile_chip(f, F, options(r, with_lane), keep_dead_state=seed % 3 > 0)
    except C.CompileError as e:
        return {f'refused: {re.sub("[0-9]+", "#", str(e))[:70]}': 1}
    situations(p, seen)
    seen['programs with the lane' if p.doc['isa'] % 100 == 5 else 'programs without the lane'] += 1
    X, facts = p.doc['X'], p.report
    compare(f, p, seed, machine_of(p, seed, ritardo=(X, X)), (3, 1, 4))
    if facts['credit']['held'] <= facts['credit']['room']:
        m, zero, counts = machine_of(p, seed, ritardo=(X, X)), dict.fromkeys(p.doc['ingressi'], 0), []
        for n in (6, 12):
            before = m.n, sum(g.pause for g in m.fpga)
            m.corsa(n, lambda j: zero)
            counts.append((m.n - before[0], sum(g.pause for g in m.fpga) - before[1]))
        same('6 Vcycles more with the transport as long as X: (cycles, pauses)', (counts[1][0] - counts[0][0], counts[1][1] - counts[0][1]), (6 * p.doc['vcpl'], 0))
        seen['no pause with the transport as long as X'] += 1
    else:
        seen['not enough copies for this X'] += 1
    slow = machine_of(p, seed, ritardo=(1, r.choice([2, X, 3 * X])), sfalsa=r.choice([0, 50]), code=r.choice(['lotto', 'coppia', 'mittente']), pause_a_caso=r.choice([0, 0.02]))
    pauses = compare(f, p, seed, slow, (1, 5, 2))
    seen['pauses with a slower transport'] += any(map(sum, pauses))
    seen['Vcycles'] += 16
    return seen


NEEDS = {'random': ('a deadline over 0', 'a word that leaves so late that only its deadline allows it', 'an exchange longer than the Vcycle', 'a word for two FPGAs with two deadlines',
                    'the lane sends to another FPGA', 'a word of another FPGA enters the lane', 'programs with the lane', 'programs without the lane',
                    'no pause with the transport as long as X', 'pauses with a slower transport', '8 FPGAs'),
         'circuit': ('a deadline over 0', 'a word that leaves so late that only its deadline allows it', 'an exchange longer than the Vcycle', 'a word for two FPGAs with two deadlines',
                     'no pause after the first Vcycle')}


def same_case(seed):
    """the schedule of one FPGA with all the heads at 0, against the one of the lane compiler"""
    import proofs
    import schedule as S
    x = proofs.prepare(seed)
    if type(x) is str:
        return {'refused': 1}
    _f, o, W, div, r = x
    s = lane.one_fpga.Chains(W)
    placed = lane.with_lane(div, proofs.random_lane(W, s, r)) if seed % 2 else div
    out = []
    for f in (S.schedule, lane.schedule):
        g = lane.Graph(W, placed, o.L, o.Lf, o.Sc)
        g.heads = lambda g=g: [0] * len(g.nodes)
        try:
            v = f(g, 5, o.depth)
            out.append((v.vcpl, v.history, v.chain, v.slot, v.port, v.bank, [z.t for z in g.nodes]))
        except (S.ScheduleStuck, lane.ScheduleStuck) as e:
            out.append(str(e))
    same('schedule', out[1], out[0])
    return {'the same': 1, 'the same refusal': type(out[0]) is str}


CORES = (dict(NX=2, NY=2, L=5, DP=2), dict(NX=2, NY=1, L=5, DP=1, DT=12), dict(NX=1, NY=1, L=5, DP=1, CN=1, NLOT=32, DT=2))     # of core-v4/prove4.py
WORDS = 1024                                                # of memory in each core of the circuit under test


def circuit_case(seed):
    """X is the bound that the loader gives for this very program: the measured exchange stays below it, and after the first Vcycle nothing waits"""
    import os
    sys.path.insert(1, os.path.join(lane.LAB, 'core-v4', 'banco'))
    import rtl4
    r = random.Random(f'circuit {seed}')
    f, F, core, transport = circuits.circuit(seed), r.choice([2, 2, 3, 4]), r.choice(CORES), r.choice([1, 20, 70, 300])
    limits = {k: v for k, v in core.items() if k in rtl4.C4.LIMITI}
    X, seen = transport + 60, collections.Counter()
    for _ in range(12):
        o = C.Options(core['NX'], core['NY'], 1, (r.randint(1, 5),), X, core['L'], levels=r.choice([1, 3, 7]), search=SHORT)
        try:
            p = C.compile_chip(f, F, o, keep_dead_state=True)
            doc = dict(p.doc, W=WORDS, Q=r.choice([p.doc['Q'], 4]))
            if any(m['base'] + m['parole_per_voce'] * m['profondita'] > WORDS for m in doc['memorie'].values()):
                return {'memories too big for this circuit': 1}
            car = rtl4.C4.Caricatore(doc, p.words, limits)
            bound = car.scambio_massimo(transport, core['DP'])
        except (C.CompileError, rtl4.C4.NonAdatto) as e:
            return {f'refused: {re.sub("[0-9]+", "#", str(e))[:70]}': 1}
        if bound <= X:
            break
        X = bound
    else:
        return {'no X found': 1}
    p.doc, p.machine = doc, car.p
    situations(p, seen)
    m = rtl4.Macchina(car, seed, DP=core['DP'], ritardo=(transport, transport))
    if car.p.ingressi:
        m.scrivi_ingressi_fermi({n: r.getrandbits(x['w']) for n, x in car.p.ingressi.items()})
    # the batches of the outputs hold a place of the queue too: with a slow transport and a short Vcycle Q = 4 is not enough for them
    held = max([max(ts) - min(ts) + doc['L'] + X + transport for b in doc['lotti'] if b['tipo'] != 'ingresso'
                for ts in [[car.xsend[b['da']][v['casella']] for v in b['voci']]]], default=0)
    m.corsa(1)
    once = m.conti['pause']
    m.corsa(12)
    m.svuota()
    m.confronta_n1()
    n = m.conti
    if n['scambio_max'] > X:
        raise Different(f'the exchange took {n["scambio_max"]} cycles, X is {X}')
    if held <= doc['Q'] * doc['vcpl']:
        same('pauses after the first Vcycle', n['pause'], 2 * once)
        seen['no pause after the first Vcycle'] += 1
    else:
        seen['the queue is too short for this transport'] += 1
    # the values: a slower and uneven transport, against the interpreter; `rtl4` compares circuit and model at every cycle
    m = rtl4.Macchina(car, seed, DP=core['DP'], ritardo=(1, r.choice([5, 100, 2 * X])), sfalsa=r.choice([0, 40]), pronta=r.choice([1, .5]))
    compare(f, p, seed, m, (1, 6, 3))
    m.svuota()
    m.confronta_n1()
    seen['Vcycles'] += 23
    seen['words exchanged on the circuit'] += sum(len(b['voci']) for b in doc['lotti'] if b['tipo'] == 'stato') * 23
    seen['programs on the circuit'] += 1
    return seen


CASES = {'random': (random_case, 2000), 'same': (same_case, 300), 'circuit': (circuit_case, 200)}


def _guarded(a):
    name, seed = a
    try:
        return seed, dict(CASES[name][0](seed)), None
    except Exception as e:                                  # the proof goes on, and fails at the end
        return seed, {}, f'{type(e).__name__}: {str(e)[:300]}'


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('proof', choices=sorted(CASES))
    a.add_argument('--count', type=int)
    a.add_argument('--from', type=int, default=0, dest='first')
    a.add_argument('--processes', type=int, default=2)
    x = a.parse_args()
    t0, seen, wrong = time.time(), collections.Counter(), []
    count = x.count or CASES[x.proof][1]
    with multiprocessing.get_context('spawn').Pool(x.processes, maxtasksperchild=50) as pool:
        for seed, s, error in pool.imap_unordered(_guarded, [(x.proof, s) for s in range(x.first, x.first + count)]):
            seen.update(s)
            if error:
                wrong.append((seed, error))
                print(f'seed {seed}: {error}', flush=True)
    for k in sorted(seen):
        print(f'{seen[k]:7d}  {k}')
    missing = [n for n in NEEDS.get(x.proof, ()) if not seen[n]]
    print(f'{x.proof}: {count} cases, {len(wrong)} wrong{f", never happened: {missing}" if missing else ""}; {time.time() - t0:.0f} s')
    return bool(wrong or missing)


if __name__ == '__main__':
    sys.exit(main())
