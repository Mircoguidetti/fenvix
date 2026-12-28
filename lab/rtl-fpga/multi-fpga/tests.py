"""Proofs of docs/rtl-fpga/multi-fpga/PIANO.md §4.

    python tests.py random|spoiled|circuit|rules|files|same|remedies [--count N] [--from SEED] [--processes 2]

random   M1 and M2: random circuits on 1-8 FPGAs, in the reference machine of the contract against the FNX-IR interpreter
spoiled  M3: the same programs with one thing wrong between the FPGAs: seen by a check, or the values are still right
circuit  M4: programs without the lane on the real circuit of the core v4 (Verilator), against its model and the interpreter
rules    the deadlines against a search among all of them, and the work behind each word against a plain walk of the graph
files    the command line, its files and `run_chip.py` against the same compilation in memory
remedies chips that do not fit as they are placed at first, and do with the placements of `remedies.py`
same     with every head 0 the schedule is the one of the lane compiler; with others, nobody starts before its own
Exit code 1 when a proof does not pass, or when one of the situations that it has to cover never happened (NEEDS).
"""
import argparse
import collections
import concurrent.futures as cf
import contextlib
import copy
import gc
import io
import itertools
import json
import multiprocessing
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile
import time
import types

import lane
import anticipa
import catene_mux
import circuits
import compile_multi as C
import deadlines
import dividi_fpga
import fast_multi
import fingerprints
import fnx
import fronte
import images
import interprete
import lane_choice
import modello_v5 as V5
import remedies
import run_chip
import verify_multi
import work_folder

SHORT = types.SimpleNamespace(rounds=3, step_rounds=1, steps=6, patience=3, native=None)
NATIVE = types.SimpleNamespace(rounds=3, step_rounds=1, steps=2, patience=2, native=lane_choice.Options(5, 20, 2, 5, 2))        # the choice of the native scheduler too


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
                     transport=5, network=r.choice([256, 256, 256, 6, 3]), search=r.choice([SHORT, NATIVE]))


def machine_of(p, seed, **kw):
    return (V5 if p.doc['isa'] % 100 == 5 else lane.MODEL4).Macchina(p.machine, seed, **kw)


def compare(f, p, seed, m, runs):
    """the program in the machine `m` against the interpreter: outputs of every Vcycle, state at the end of every run -> pauses in each run"""
    r, rif, pauses = random.Random(seed), interprete.Interprete(f), []
    plain = f.take_images()[0]
    names = {d['nome']: i for i, d in plain.regs.items()}, {d['nome']: i for i, d in plain.mems.items()}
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
    for f, c, rd, t in places:                              # a SEND after it that reads the same register, before anyone writes it again
        after = [(tt, op, v) for ff, cc, tt, (op, v) in program if (ff, cc) == (f, c) and tt > t]
        again = min((tt for tt, op, v in after if op != 'SEND' and v.get('rd') == rd), default=doc['vcpl'])
        seen['a word of another FPGA enters the lane'] += any(op == 'SEND' and v['a'] == rd and v['core'] == lane_core and tt <= again for tt, op, v in after)
    seen['three copies on their way'] += doc['Q'] > 2
    seen[f'{doc["F"]} FPGAs'] += 1


def time_to_deliver(p, twice=False):
    """cycles that the engine of the busiest FPGA wants for the batches that arrive in a Vcycle, inputs too: 4 to look at one (`twice`: all of them come too early, and are looked at again), then the steps of its lines, each one a word for at most 8 cores"""
    at = collections.Counter()
    for b in p.doc['lotti']:
        if b['a'] != 'host':
            places = collections.defaultdict(collections.Counter)                       # a line of the batch: 8 words, one for each core in a cycle
            for i, v in enumerate(b['voci']):
                places[i // 8].update(c for c, _q in v['posti'])
            at[b['a']] += 4 * (1 + twice) + max(1, sum(max(max(x.values()), -(-x.total() // 8)) for x in places.values()))
    return max(at.values(), default=0)


def with_answers(p):
    """cycles of a Vcycle when the test bench makes the inputs from the outputs of the one before: the engine waits in steps, and one of them may be not full"""
    outputs, inputs = {(b['da'], v['casella']) for b in p.doc['lotti'] if b['tipo'] == 'uscita' for v in b['voci']}, [b['scadenza'] for b in p.doc['lotti'] if b['tipo'] == 'ingresso']
    sent = [t for (f, _c), at in p.machine.prog.items() for t, (op, v) in at.items() if op == 'XSEND' and (f, v['slot']) in outputs]
    n = max(sent) + p.doc['L'] + 2 * p.doc['X'] + C.HOST - min(inputs) if sent and inputs else 0
    return n + max(p.machine.pausa_minima.values() if p.doc.get('corsie') else (p.machine.hmax, 1)) - 1 if n > p.doc['vcpl'] else p.doc['vcpl']


def six_more(p, seed, transport, reactive=False):
    """(cycles, pauses) of 6 Vcycles with this transport, without the start and the end of a run. `reactive`: the inputs of a Vcycle wait for the outputs of the one before"""
    m, zero, counts = machine_of(p, seed, ritardo=(transport, transport)), dict.fromkeys(p.doc['ingressi'], 0), []
    for n in (12, 18):                                      # the wait of the start goes from one FPGA to the next, one Vcycle each: with 8 of them, 6 are not enough
        before = m.n, sum(g.pause for g in m.fpga)
        m.corsa(n, **{'reattivo': lambda j, _out: zero} if reactive else {'ingressi': lambda j: zero})
        counts.append((m.n - before[0], sum(g.pause for g in m.fpga) - before[1]))
    return counts[1][0] - counts[0][0], counts[1][1] - counts[0][1]


def fast(f, p, seed, r):
    """the fast machine of `run_chip.py` against the interpreter, with new registers at some cycles"""
    if p.doc['isa'] > 100:                                  # first contents of the memories: not in the fast machine
        return
    f = f.take_images()[0]                                  # there may be some, in memories that no output needs
    m, rif = fast_multi.Machine(p.doc, p.words, p.data), interprete.Interprete(f)
    early = {n for n in p.doc['registri'] if n not in {d['nome'] for d in f.regs.values()}}       # reads made one cycle before: not in the chip
    for k in range(8):
        if k in (2, 5) and not early:
            for i, d in f.regs.items():
                rif.R[i] = r.getrandbits(d['larghezza'])
                if d['nome'] in p.doc['registri']:
                    m.set_register(d['nome'], rif.R[i])
        v = {x: circuits.biased(r, w) for _i, x, w in f.ingressi}
        rif.imposta(v)
        want = dict(rif.valuta())
        rif.fronte()
        same(f'fast machine, Vcycle {k}: outputs', m.vcycle(v), want)
        got = m.registers()
        same(f'fast machine, Vcycle {k}: registers', {n: x for n, x in got.items() if n not in early},
             {d['nome']: rif.R[i] for i, d in f.regs.items() if d['nome'] in p.doc['registri']})
        got = m.memories()
        same(f'fast machine, Vcycle {k}: memories', got, {d['nome']: list(rif.M[i]) for i, d in f.mems.items() if d['nome'] in p.doc['memorie']})


def refusal(e, o):
    """what a refused circuit counts as: only the reasons that these circuits can have, any other is an error"""
    text = str(e)
    if not ('no output depends on a register or a memory' in text or 'input words are needed, and the cores have' in text or o.network < C.emit_v5.RN and 'CompileError: registers: core' in text):
        raise Different(f'refused: {text[:250]}')
    return {f'refused: {re.sub("[0-9]+", "#", text)[:70]}': 1}


def random_case(seed):
    r, seen = random.Random(f'multi {seed}'), collections.Counter()
    f, F, with_lane = circuits.circuit(seed), r.choice([1, 2, 2, 3, 4, 4, 6, 8]), seed % 2 == 1
    if seed % 40 == 7 and F == 1:
        F = 2
    if seed % 7 == 2 and f.mems:
        f = f.with_images({d['nome']: images.Image({i: r.getrandbits(d['larghezza']) for i in range(d['profondita'])}, r.random() < .5) for d in f.mems.values() if r.random() < .8})
    try:
        p = C.compile_chip(f, F, o := options(r, with_lane), keep_dead_state=seed % 3 > 0)
    except C.CompileError as e:
        return refusal(e, o)
    situations(p, seen)
    seen['cores with SENDs that wait for a register'] += p.delayed
    seen['programs with the lane' if p.doc['isa'] % 100 == 5 else 'programs without the lane'] += 1
    seen['memories with a first content'] += p.doc['isa'] > 100
    seen['memories with a first content, the lane and early reads'] += p.doc['isa'] == 105 and p.report['early_reads'] > 0
    X, facts = p.doc['X'], p.report
    same('X', X, o.exchange)
    same('is the Vcycle guaranteed', facts['guaranteed'], p.doc['isa'] % 100 == 4 and facts['exchange_bound'] <= X and time_to_deliver(p, True) <= p.doc['vcpl'])       # with the lane the bound is not proved
    same('cycles with a test bench that answers', facts['cycles_reactive'], with_answers(p))
    same('is it said that the host has more to write', any('one cycle early' in w for w in facts['warnings']), facts['early_reads'] > 0 and p.doc['isa'] < 100)
    compare(f, p, seed, machine_of(p, seed, ritardo=(X, X)), (3, 1, 4))
    work = p.doc['isa'] < 100 and C.compile_lane.load(p.doc, p.words, p.data)[1].lavoro_di_troppo
    if facts['credit']['held'] > facts['credit']['room'] or work:
        raise Different(f'the engine cannot keep this pace: {facts["credit"]}, {work}')
    same('6 Vcycles more with the transport as long as X: (cycles, pauses)', six_more(p, seed, X), (6 * p.doc['vcpl'], 0))
    seen['a Vcycle longer for the batches'] += facts['longer_for_the_batches'] > 0
    if p.doc['ingressi'] and p.doc['uscite']:
        took = six_more(p, seed, X, True)[0]
        if took > 6 * facts['cycles_reactive']:
            raise Different(f'{took} cycles for 6 Vcycles with a test bench that answers, at most {facts["cycles_reactive"]} each were said')
        seen['a test bench that answers to the outputs'] += 1
        seen['a test bench that answers takes just the cycles said'] += took == 6 * facts['cycles_reactive']
    late = facts['exchange_tolerated']
    if late is not None:
        for t, any_pause in ((late, False), (late + 1, True)):
            m = machine_of(p, seed, ritardo=(t, t))
            if p.doc['ingressi']:
                m.scrivi_ingressi_fermi(dict.fromkeys(p.doc['ingressi'], 0))
            m.corsa(8)
            same(f'is there a pause with the transport at {t}, when the latest is {late}', any(g.pause for g in m.fpga), any_pause)
        seen['one cycle more than the latest makes a pause'] += 1
    fast(f, p, seed, r)
    slow = machine_of(p, seed, ritardo=(1, r.choice([2, X, 3 * X])), sfalsa=r.choice([0, 50]), code=r.choice(['lotto', 'coppia', 'mittente']), pause_a_caso=r.choice([0, 0.02]))
    pauses = compare(f, p, seed, slow, (1, 5, 2))
    seen['pauses with a slower transport'] += sum(pauses[1]) > sum(pauses[0])               # at every Vcycle, not only when a run starts
    seen['Vcycles'] += 16
    return seen


# ---------------------------------------------------------------------------------------------------- M3
def unpack(doc, words):
    """{(FPGA, core): [[cycle, instruction, fields]]}: only the normal cores, the lane has its own proof in `lane-compiler`"""
    out = {}
    for at, ws in words.items():
        t, out[at] = 0, []
        for op, v in (lane.paths.ISA.decodifica(lane.paths.TABLE4, w) for w in ws):
            if op != 'NOP':
                out[at].append([t, op, v])
            t += v['n'] if op == 'NOP' else 1
    return out


def pack(streams):
    out = {}
    for at, rows in streams.items():
        t, out[at] = 0, []
        for q, op, v in sorted(rows, key=lambda x: x[0]):
            if q > t:
                out[at].append(lane.paths.ISA.codifica(lane.paths.TABLE4, 'NOP', n=q - t))
            out[at].append(lane.paths.ISA.codifica(lane.paths.TABLE4, op, **v))
            t = q + 1
    return out


def spoil(kind, doc, streams, r):
    """one thing wrong between the FPGAs; IndexError when this program has nothing of that kind"""
    state = [b for b in doc['lotti'] if b['tipo'] == 'stato']
    b = r.choice(state)
    v = r.choice(b['voci'])
    if kind == 'deadline':
        b['scadenza'] = max(0, b['scadenza'] + r.choice([-1, 1, -30, 30]))
    elif kind == 'slot':
        w = r.choice(r.choice([x for x in state if x['da'] == b['da']])['voci'])
        v['casella'], w['casella'] = w['casella'], v['casella']
    elif kind == 'slot twice':
        v['casella'] = r.choice([z['casella'] for x in state if x['da'] == b['da'] for z in x['voci'] if z['stato'] != v['stato']])
    elif kind == 'word':
        w = r.choice(r.choice([x for x in state if x['a'] == b['a']])['voci'])
        v['stato'], w['stato'] = w['stato'], v['stato']
    elif kind == 'place':
        w = r.choice(r.choice([x for x in state if x['a'] == b['a']])['voci'])
        v['posti'], w['posti'] = w['posti'], v['posti']
    elif kind == 'missing place':
        v['posti'].pop(r.randrange(len(v['posti'])))
        if not v['posti']:
            b['voci'].remove(v)
        if not b['voci']:
            doc['lotti'].remove(b)
    elif kind == 'sender':
        b['da'] = r.choice([x for x in range(doc['F']) if x != b['da']])
    elif kind == 'receiver':
        b['a'] = r.choice([x for x in range(doc['F']) if x != b['a']])
    elif kind == 'word twice':                              # in a place that nobody reads
        c, q = v['posti'][0]
        core = next(x for x in doc['core'] if (x['fpga'], x['core']) == (b['a'], c))
        new = max([z[1] for x in doc['lotti'] if x['a'] == b['a'] for y in x['voci'] for z in y['posti'] if z[0] == c]) + 1
        core['cassetta'] = sorted([*core['cassetta'], [new, dict(map(tuple, core['cassetta']))[q]]])
        b['voci'].append(dict(copy.deepcopy(v), posti=[[c, new]]))
    elif kind == 'first value':
        r.choice(r.choice([c for c in doc['core'] if c['cassetta']])['cassetta'])[1] ^= 1 << r.randrange(16)
    elif kind == 'no first value':
        c = r.choice([c for c in doc['core'] if c['cassetta']])
        c['cassetta'].remove(r.choice(c['cassetta']))
    elif kind in ('old value', 'another value', 'late word'):
        slots = {(x['da'], z['casella']): z['stato'] for x in state for z in x['voci']}
        at, x = r.choice([(at, x) for at, rows in streams.items() for x in rows if x[1] == 'XSEND' and (at[0], x[2]['slot']) in slots])
        n, j = slots[at[0], x[2]['slot']]
        if kind == 'old value':                             # where this core keeps the word that the Vcycle started with
            x[2]['a'] = r.choice([q[2] for places in (doc['registri'][n]['padrone'], *doc['registri'][n]['copie']) for q in places[j:j + 1] if tuple(q[:2]) == at])
        elif kind == 'another value':
            x[2]['a'] = r.choice([y[2]['rd'] for y in streams[at] if 'rd' in y[2] and y[2]['rd'] != x[2]['a']])
        else:
            busy = {y[0] for y in streams[at]}
            x[0] = r.choice([t for t in range(x[0] + 1, doc['vcpl']) if t not in busy])
    elif kind == 'early XRCV':
        at, x = r.choice([(at, x) for at, rows in streams.items() for x in rows if x[1] == 'XRCV'])
        x[0] = r.choice([t for t in range(x[0]) if t not in {y[0] for y in streams[at]}])
    elif kind == 'inside':                                  # an instruction that reads another register, in a program where the words between the FPGAs are all right
        at, x = r.choice([(at, x) for at, rows in streams.items() for x in rows if 'a' in x[2] and x[1] != 'XSEND'])
        x[2]['a'] = r.choice([y[2]['rd'] for y in streams[at] if 'rd' in y[2] and y[2]['rd'] != x[2]['a']])
    elif kind == 'copy elsewhere':                          # the last copy of a register is said to be in another FPGA
        for q in r.choice([x['copie'][-1] for x in doc['registri'].values() if x['copie']]):
            q[0] = (q[0] + 1) % doc['F']
    elif kind == 'first value of nobody':                   # in a place that no batch fills
        c = doc['core'][-1]
        c['cassetta'] = sorted([*c['cassetta'], [max([q for q, _v in c['cassetta']], default=-1) + 100, 0]])


KINDS = ('deadline', 'slot', 'word', 'place', 'missing place', 'sender', 'receiver', 'first value', 'no first value', 'old value', 'another value', 'late word', 'early XRCV', 'word twice', 'slot twice', 'inside', 'copy elsewhere', 'first value of nobody')
WORDS_FOR = {'slot twice': 'a slot for two words of state', 'copy elsewhere': 'one name with places in two FPGAs', 'first value of nobody': 'first value in a cassette place without state'}


def two_owners(p):
    """an FPGA that is there twice, and one more that has only the last output of the chip: the check says whose names have two owners"""
    parts = [q for q in p.front.parts if q]
    twice, last = next(q for q in parts if q.W.stato), copy.copy(next(q for q in reversed(parts) if q.W.uscite))
    last.W = copy.copy(last.W)
    last.W.uscite = last.W.uscite[-1:]
    said = verify_multi.check(p.doc, p.words, p.data, [*parts, twice], p.first, p.every)[0].get('registers without one owner', [])
    if not said or not set(said) <= {x['nome'] for x in twice.W.stato.values()}:
        raise Different(f'an FPGA is there twice, and the registers with two owners are {said}')
    if 'outputs without one owner' not in verify_multi.check(p.doc, p.words, p.data, [*parts, last], p.first, p.every)[0]:
        raise Different('an output with two owners is accepted')


def spoiled_case(seed):
    r, seen = random.Random(f'spoiled {seed}'), collections.Counter()
    f, F = circuits.circuit(seed), r.choice([2, 2, 3, 4])
    try:
        p = C.compile_chip(f, F, options(r, seed % 2 == 1), keep_dead_state=True)
    except C.CompileError:
        return {'refused': 1}
    if p.doc['isa'] > 100 or not any(b['tipo'] == 'stato' for b in p.doc['lotti']):
        return {'nothing between the FPGAs, or memories with a first content': 1}
    streams = unpack(p.doc, p.words)
    same('unpack and pack', pack(streams), p.words)
    for part, said in (('registri', 'registers without one owner'), ('uscite', 'outputs without one owner')):
        doc = dict(p.doc, **{part: dict(p.doc[part], nobody=next(iter(p.doc[part].values()), {}))})
        same(f'a name that no FPGA has, in {part}', verify_multi.check(doc, p.words, p.data, p.front.parts, p.first, p.every)[0].get(said), ['nobody'])
    n = next(v['stato'][0] for b in p.doc['lotti'] if b['tipo'] == 'stato' for v in b['voci'])
    doc = dict(p.doc, registri={x: y for x, y in p.doc['registri'].items() if x != n})
    same('a register of the chip that is not in the program', verify_multi.check(doc, p.words, p.data, p.front.parts, p.first, p.every)[0].get('registers without one owner'), [n])
    two_owners(p)
    for kind in KINDS * 2:
        doc, s = copy.deepcopy(p.doc), copy.deepcopy(streams)
        try:
            spoil(kind, doc, s, r)
        except IndexError:
            continue
        words = pack(s)
        if (doc, words) == (p.doc, p.words):
            continue
        seen['spoiled programs'] += 1
        errors, _n = verify_multi.check(doc, words, p.data, p.front.parts, p.first, p.every)
        try:
            q = types.SimpleNamespace(doc=doc, machine=C.compile_lane.load(doc, words, p.data)[0])
        except (C.CheckFailed, C.CompileError) as e:
            seen[f'{kind}: seen by the contract'] += 1
            q = None
            if "scadenza prima dell'arrivo" in str(e) and not any(what == 'a word that leaves too late for its deadline' for _p, what in filter(lambda x: type(x) is tuple, errors)):
                raise Different(f'spoiled ({kind}): the contract sees a word that leaves too late, the check does not')
        if kind == 'word twice' and not errors:
            raise Different('a word twice for the same FPGA is accepted')
        if WORDS_FOR.get(kind, '') not in str(errors):
            raise Different(f'spoiled ({kind}), and the check does not say "{WORDS_FOR[kind]}": {errors}')
        if errors:
            seen[f'{kind}: seen by the check'] += 1
        elif q:                                             # nobody complains: then it must work
            try:
                compare(f, q, seed, machine_of(q, seed, ritardo=(1, 40)), (3, 1, 4))
            except (Different, V5.ErroreV4, V5.Errore, lane.MODEL4.ErroreV4) as e:
                raise Different(f'spoiled ({kind}) and accepted, but wrong: {e}') from None
            seen[f'{kind}: accepted, and right'] += 1
    return seen


# ---------------------------------------------------------------------------------------------------- rules
def ring(n):
    """`n` registers of 64 bits, each one takes the value of the next, and all go out: little to compute, many words for the engine"""
    f = fnx.Fnx()
    f.nome, f.clock = 'ring', 'clk'
    regs = [f.registro(f'r{i}', 64, i) for i in range(n)]
    for i, x in enumerate(regs):
        f.prossimo(x, regs[(i + 1) % n])
        f.uscita(f'o{i}', x)
    return fnx.leggi_testo(f.testo())


def dense(seed, n, depth):
    """`n` registers of 16 bits, and each one reads several of the others: every FPGA sends to all the others"""
    f, r = fnx.Fnx(), random.Random(seed)
    f.nome, f.clock = 'dense', 'clk'
    regs = [f.registro(f'r{i}', 16, i) for i in range(n)]
    for x in regs:
        v = f.op('xor', 16, [x, r.choice(regs)])
        for _ in range(r.randint(0, depth)):
            v = f.op(r.choice(['add', 'xor', 'sub']), 16, [v, r.choice(regs)])
        f.prossimo(x, v)
    f.uscita('o', regs[0])
    return fnx.leggi_testo(f.testo())


# cases of `rules` with a length measured once, by hand: ((circuit, its arguments), FPGAs, cores, X, cycles, how many of them are there only for the batches)
def burst(F, outputs, late, chain):
    """-> (circuit, partition that puts it all in FPGA 0): many outputs early, then many words for all the other FPGAs at the end of a long chain"""
    f, at = fnx.Fnx(), {('r', 's'): 0}
    f.nome, f.clock = 'burst', 'clk'
    s, a, b = f.registro('s', 16, 7), [f.registro(f'a{i}', 16, i) for i in range(10)], [f.registro(f'b{i}', 16, i) for i in range(late)]
    v = s
    for i in range(chain):
        v = f.op('add' if i % 2 else 'xor', 16, [v, a[i % 10]])
    f.prossimo(s, v)
    for i, x in enumerate(a):
        f.prossimo(x, a[(i + 1) % 10])
    for i, x in enumerate(b):
        f.prossimo(x, f.op('add', 16, [v, b[(i + 1) % late]]))
    at.update({('r', f'{k}{i}'): 0 for k, some in (('a', a), ('b', b)) for i in range(len(some))})
    for i in range(outputs):
        f.uscita(f'o{i}', a[i % 10])
        at['o', i] = 0
    for p in range(1, F):
        x = c = f.registro(f'c{p}', 16, p)
        for y in b:
            x = f.op('xor', 16, [x, y])
        f.prossimo(c, x)
        f.uscita(f'o{outputs + p}', c)
        at['r', f'c{p}'] = at['o', outputs + p - 1] = p
    return fnx.leggi_testo(f.testo()), lambda g: dividi_fpga.dividi_fpga(g, F, fissa=at)


def table(cycles, compared=lambda key: True, stamp='2026-12-25T22:05:31.8881805Z ', exchange=lambda key: 1919, compiler=lambda key: 'ab'):
    """what github/table.py says of these programs, {(split, seed, kind, torus): cycles}"""
    with tempfile.TemporaryDirectory() as folder:
        for i, ((split, seed, kind, torus), n) in enumerate(cycles.items()):
            report = json.dumps(dict(cycles=n, computation={0: n - 1}, counts=dict(in_the_lane=0), exchange=exchange((split, seed, kind, torus)), exchange_tolerated=1919, exchange_bound=2500))
            with open(os.path.join(folder, f'{i:03}.log'), 'w', encoding='utf-8') as f:
                f.write(f'{stamp}{compiler((split, seed, kind, torus)) * 20}\n{stamp}RESULT {split} {seed} {kind} {torus} {report}\n' + f'{stamp}EQUAL to the interpreter\n' * compared((split, seed, kind, torus)))
        run = subprocess.run([sys.executable, '-B', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'github', 'table.py'), *sorted(os.path.join(folder, x) for x in os.listdir(folder))], capture_output=True, text=True)
    if run.returncode:
        raise Different(f'table.py: {run.stderr[-300:]}')
    return run.stdout


def table_case():
    """the rules of the test on lr10, on numbers made for them"""
    lengths = {'ops-1': (2200, 2500, 2400), 'words-1': (2100, 2150, 2140), 'ops-2': (2210, 2300, 2300), 'words-2': (2120, 2300, 2300)}       # with the lane, and without on the two toruses
    all_of = {(s, n, kind, torus): c for s, x in lengths.items() for n in (1, 2, 3) for (kind, torus), c in zip((('lane', '18x17'), ('none', '18x18'), ('none', '22x15')), x)}
    lane_passes = 'the lane, ops-1: seeds 1: 1.091 2: 1.091 3: 1.091; median 1.091, passes'
    later = {('ops-1', n, kind, torus): c for n in (4, 5, 6) for kind, torus, c in (('lane', '18x17', 2200), ('none', '18x18', 2000), ('none', '22x15', 2000))}
    for what, cycles, wanted in (
            ('three seeds', all_of, (lane_passes, '2200 cycles, 2199 of computation, 0 in the lane, exchange 1919 tolerated and at most 2500 in the circuit (MORE THAN ASKED FOR); compiler ababababa 5.69x at 250 MHz 5.24x', 'with the lane: words-1', 'words-1 against ops-1: seeds none; not all of')),
            ('six seeds', {**all_of, **later, **{('words-1', n, 'lane', '18x17'): 2130 for n in (4, 5, 6)}}, (lane_passes, 'words-1 against ops-1: seeds 4: 1.033 5: 1.033 6: 1.033; median 1.033, passes')),
            ('the new split is not better', {**all_of, **later, **{('words-1', n, 'lane', '18x17'): 2150 for n in (4, 5, 6)}}, ('median 1.023, does not pass',)),
            ('better, and not enough', {k: c if k[2] == 'lane' else 2270 for k, c in all_of.items()}, ('the lane, ops-1: seeds 1: 1.032 2: 1.032 3: 1.032; median 1.032, does not pass',)),
            ('one seed is worse', {**all_of, ('ops-1', 2, 'none', '22x15'): 2190}, ('the lane, ops-1: seeds 1: 1.091 2: 0.995 3: 1.091; median 1.091, does not pass',)),
            ('a program is missing', {k: c for k, c in all_of.items() if k != ('ops-1', 2, 'none', '22x15')}, ('the lane, ops-1: seeds 1: 1.091 3: 1.091; not all of',)),
            ('a split is missing', {**{k: c for k, c in all_of.items() if k[0] != 'words-2'}, **later, **{('words-1', n, 'lane', '18x17'): 2130 for n in (4, 5, 6)}}, (lane_passes, 'no choice yet'))):
        for stamp in ('2026-12-25T22:05:31.8881805Z ', ''):
            said = table(cycles, stamp=stamp)
            for x in wanted:
                if x not in said:
                    raise Different(f'table.py, {what}: no "{x}" in {said}')
    said = table(all_of, lambda key: key != ('ops-1', 3, 'lane', '18x17'))
    if 'left out' not in said or 'the lane, ops-1: seeds 1: 1.091 2: 1.091; not all of' not in said:
        raise Different(f'table.py counts a program that nobody compared with the chip: {said}')
    if 'MORE THAN ONE COMPILER' in table(all_of) or 'MORE THAN ONE COMPILER: ababababa cdcdcdcdc' not in table(all_of, compiler=lambda key: 'cd' if key[2] == 'none' else 'ab'):
        raise Different('table.py does not say that the programs come from two compilers')
    said = table(all_of, exchange=lambda key: 2700 if key[1] == 3 else 1919)
    if '--- exchange 1919\n' not in said or '--- exchange 2700: beside, the rules are read at 1919\n' not in said or ' passes' in said:
        raise Different(f'table.py puts two exchanges together: {said}')


KNOWN = {1: ((ring, 64), 1, (8, 4), 5, 32, 3),              # the engine wants 32 cycles to collect and deliver, the computation 29
         2: ((dense, 229, 64, 4), 8, (2, 2), 20, 54, 0),     # with 7 deadlines there are too many batches, with fewer there are not
         10: ((dense, 34, 64, 2), 8, (2, 2), 20, 43, 0),
         12: ((dense, 140, 64, 4), 8, (2, 2), 20, 50, 1),    # a cycle more for the batches is better than fewer deadlines (53)
         13: ((dense, 158, 64, 4), 8, (2, 2), 20, 55, 0),     # two deadlines for each FPGA that sends: with three the batches make it longer (56)
         16: ((dense, 282, 64, 2), 4, (2, 2), 1, 29, 0)}     # the split was made with a schedule of 30
# more cases of `rules`: circuit, cycles with the lane chosen by both schedulers, cycles with the one of the lane compiler alone
LANES = {6: (69, 59, 71), 7: (9, 61, 71), 8: (13, 60, 60),   # in the third the native choice alone gives 65
         9: (72, 72, 72)}                                   # here an FPGA is shorter without the lane: with it, 75
FULL = {3: (9014, 5), 4: (9022, 4), 5: (9021, 3)}           # case of `rules`: circuit, registers of the network


def between_case(r, seen):
    """`deadlines.between` against all the possible values, for the words of two FPGAs"""
    words, count, part = range(r.randint(1, 8)), r.randint(1, 3), r.choice([0, .15, .5, 1])
    early = {w: r.randint(0, 9) for w in words}
    late, owner = {w: early[w] + r.choice([0, r.randint(0, 9)]) for w in words}, {w: r.randrange(2) for w in words}
    got = deadlines.between(early, late, owner, part, count)

    def allowed(w, far):
        """how far is it from `part` of the way? Up to 1: that part of the way before and after; up to 2: anywhere, and down to 0"""
        way = late[w] - early[w]
        low = early[w] + int(max(0, part - far) * way) if far <= 1 else int((2 - far) * early[w])
        return range(low, early[w] + int(min(1, part + far) * way) + 1)
    for p in set(owner.values()):
        mine = [w for w in words if owner[w] == p]
        far = next((k for k in range(2049) if all(got[w] in allowed(w, k / 1024) for w in mine)), None)
        if far is None or len({got[w] for w in mine}) > count:
            raise Different(f'between: {early} {late} of {owner}, {part}, at most {count} -> {got}')
        if far > 2 and any(all(set(some) & set(allowed(w, (far - 2) / 1024)) for w in mine) for some in itertools.combinations(range(19), min(count, 19))):
            raise Different(f'between: {early} {late} of {owner}, {part}, at most {count} -> {got}, and there is something nearer')
        seen['few values, some words far from their place'] += 0 < far <= 1024
        seen['too few values, some words before the earliest'] += far > 1024


def rules_case(seed):
    """`deadlines` against all the possible answers on small cases; `Behind` against a plain walk; the report against what was tried"""
    r, seen = random.Random(f'rules {seed}'), collections.Counter()
    if seed == 0:
        options_case(seen)
        failing_deadlines(seen)
        failing_batches(seen)
    cycles, X, count = r.randint(1, 9), r.randint(1, 12), r.randint(1, 3)
    end = [r.randint(1, 8) for _ in range(count)]                                                      # from the arrival of w to the end
    to = {(w, v): r.randint(1, 6) for w in range(count) for v in range(count) if r.random() < .4}     # from the arrival of w to the end of the XSEND of v
    alone = {v: r.randint(1, 6) for v in range(count) if r.random() < .5}
    wait = lambda d, v: max(0, X - d[v])

    class Fake:
        arriving = [(w, w) for w in range(count)]

        def __call__(self, d):
            return ({w: max([end[w], *(c + wait(d, v) for (x, v), c in to.items() if x == w)]) for w in range(count)}, max([1, *(c + wait(d, v) for v, c in alone.items())]))

        def before(self, d):
            return {v: X + max([alone.get(v, 0), *(d[w] + c for (w, x), c in to.items() if x == v)]) for v in range(count) if v in alone or any(x == v for _w, x in to)}
    good = lambda d, n: (all(d[w] + end[w] <= n for w in range(count)) and all(d[w] + c + wait(d, v) <= n for (w, v), c in to.items()) and
                         all(c + wait(d, v) <= n for v, c in alone.items()))

    def best(n, which=max):
        found = [d for d in itertools.product(range(n), repeat=count) if good(d, n)]
        return tuple(map(which, zip(*found))) if found else None
    want = best(cycles)
    late, fits = deadlines.latest([Fake()], cycles)
    same('do the deadlines fit', fits, want is not None)
    once, sure = deadlines.latest([Fake()], cycles, 1)      # stopped after one round: it says that they fit only when nothing was left to do
    if sure:
        same('the deadlines after one round', (once, sure), (late, fits))
    seen['deadlines that need more than one round'] += once != late
    if fits:
        same('the latest deadlines', tuple(late[w] for w in range(count)), want)
        early = deadlines.earliest([Fake()], cycles, late)
        same('the earliest deadlines', tuple(early[w] for w in range(count)), best(cycles, min))
        between = deadlines.between(early, late, dict.fromkeys(late, 0), r.random(), count)
        if not good(between, cycles):
            raise Different(f'{between} is between {early} and {late}, and the dependencies do not end in {cycles}')
    seen['deadlines that fit' if fits else 'deadlines that do not fit'] += 1
    high = r.randint(1, 9)
    same('the shortest Vcycle', deadlines.shortest([Fake()], 1, high), next((n for n in range(1, high) if best(n)), high))
    between_case(r, seen)

    if seed in KNOWN:
        (make, *args), F, torus, X, *want = KNOWN[seed]
        f = make(*args)
        p = C.compile_chip(f, F, C.Options(*torus, 1, (1,), X, 5, 2, 4, levels=7, rounds=2, transport=5, search=SHORT), keep_dead_state=True)
        same('cycles, and how many for the batches', [p.report['cycles'], p.report['longer_for_the_batches']], want)
        if max(p.report['computation'].values()) > p.report['cycles']:
            raise Different('the computation alone takes longer than the program')
        compare(f, p, seed, machine_of(p, seed, ritardo=(X, X)), (3, 5))
        same('6 Vcycles more: (cycles, pauses)', six_more(p, seed, X), (6 * p.doc['vcpl'], 0))
        seen['programs of a known length'] += 1
    if seed == 14:                                          # the engine has the time (2,160 cycles), but the queue of the words that leave is full: only a longer Vcycle helps
        f, split = burst(8, 900, 180, 300)
        p = C.compile_chip(f, 8, C.Options(1, 1, 1, (1,), 1, 5, 2, 4, rounds=2, transport=5, search=SHORT), keep_dead_state=True, partition=split)
        same('cycles, and how many for the batches', [p.report['cycles'], p.report['longer_for_the_batches']], [2292, 247])
        compare(f, p, seed, machine_of(p, seed, ritardo=(1, 1)), (3, 2))
        seen['a full queue makes the Vcycle longer'] += 1
    if seed == 18:                                          # the inputs of every Vcycle do not have the time to go in (196 cycles, and 260 to deliver them): the circuit waits, whatever the exchange. The model does not count that time
        f = fnx.Fnx()
        f.nome, f.clock = 'wide', 'clk'
        for i in range(8):
            x = f.registro(f'r{i}', 512, i)
            f.prossimo(x, f.op('add', 512, [x, f.ingresso(f'i{i}', 512)]))
        f = fnx.leggi_testo(f.testo())
        p = C.compile_chip(f, 1, C.Options(2, 2, 1, (1,), 298, 5, transport=1, search=SHORT), keep_dead_state=True)
        same('is the Vcycle guaranteed, with inputs that take longer', (p.report['guaranteed'], p.report['exchange_bound'] <= 298, time_to_deliver(p) > p.doc['vcpl']), (False, True, True))
        seen['inputs that do not have the time to go in'] += 1
    if seed == 9:                                           # the check finds something wrong: no program
        check, verify_multi.check = verify_multi.check, lambda *a: ({'anything': []}, {})
        try:
            C.compile_chip(circuits.circuit(9), 2, C.Options(2, 2, 1, (1,), 20, 6, search=SHORT), keep_dead_state=True)
            raise Different('the check says that the program is wrong, and it comes out')
        except C.CheckFailed:
            seen['a program that the check refuses'] += 1
        finally:
            verify_multi.check = check
    if seed == 15:
        table_case()
        seen['the table of the test on lr10'] += 1
    if seed in LANES:
        c, *want = LANES[seed]
        made = [C.compile_chip(circuits.circuit(c), 2, C.Options(2, 2, 1, (1,), 20, 6, 3, 4, True, transport=5, search=x), keep_dead_state=True) for x in (NATIVE, SHORT)]
        same('cycles with and without the choice of the native scheduler', [p.report['cycles'] for p in made], want)
        for p in made:
            compare(circuits.circuit(c), p, seed, machine_of(p, seed, ritardo=(20, 20)), (3, 5))
        seen['lanes chosen by the native scheduler'] += 1
    if seed == 11:                                          # a machine without enough memory, for example
        program, lane_choice.program = lane_choice.program, lambda L: 'false'
        try:
            C.compile_chip(circuits.circuit(9), 2, C.Options(2, 2, 1, (1,), 20, 6, 3, 4, True, transport=5, search=NATIVE), keep_dead_state=True)
            raise Different('the native scheduler stops, and nothing says it')
        except OSError as e:
            same('what stopped', 'native scheduler' in str(e), True)
        finally:
            lane_choice.program = program
    if seed in FULL:                                        # a network too small for the first schedule: with SENDs that leave later it fits
        r, network = random.Random(f'delay {FULL[seed][0]}'), FULL[seed][1]
        o = options(r, FULL[seed][0] % 2 == 1)
        o.network, o.search = network, SHORT
        f = circuits.circuit(FULL[seed][0])
        p = C.compile_chip(f, 2, o, keep_dead_state=True)
        if not p.delayed:
            raise Different('nobody waits for the registers of the network')
        compare(f, p, seed, machine_of(p, seed, ritardo=(1, 40)), (3, 5))
        seen['cores with SENDs that wait for a register'] += p.delayed
    if seed % 10:
        return seen
    f, o = circuits.circuit(seed), options(r, seed % 20 == 10)
    try:
        p = C.compile_chip(f, r.choice([2, 3, 4]), o, keep_dead_state=True)
    except C.CompileError as e:
        return seen | refusal(e, o)
    for at, x in p.placed.items():
        part = p.front.parts[at]
        graph = C.placement.Search(part, C.placement.compila4.senza_non_lette(part), x.div, o, o.exchange, p.deadline).graph(x.fast)
        far = {}

        def walk(i):
            if i not in far:
                far[i] = 0
                far[i] = max([graph.duration(graph.nodes[i]), *(c + walk(k) for k, c in graph.succ[i])])
            return far[i]
        behind, rest = x.behind(p.deadline)
        want = collections.defaultdict(int)
        for z in graph.nodes:
            if graph.arrives(z):
                w = part.arrivi[z.scrive]
                want[w] = max(want[w], walk(z.n))
        same('the work behind the words that arrive', behind, dict(want))
        first, before = {}, collections.defaultdict(list)
        for i, some in enumerate(graph.succ):
            for k, c in some:
                before[k].append((i, c))

        def start(i):
            if i not in first:
                first[i] = max([p.deadline[part.arrivi[graph.nodes[i].scrive]] if graph.arrives(graph.nodes[i]) else 0, *(start(k) + c for k, c in before[i])])
            return first[i]
        ready = collections.defaultdict(int)
        for z in graph.nodes:
            if graph.leaves(z):
                w = graph.state_slots[z.dest]
                ready[w] = max(ready[w], start(z.n) + lane.Graph.duration(graph, z) + o.exchange)
        same('the work before the words that leave', x.behind.before(p.deadline), dict(ready))
        seen['words that leave'] += len(ready)
        same('the longest work behind the rest', rest, max((walk(z.n) for z in graph.nodes if not graph.arrives(z)), default=0))
        seen['words that arrive'] += len(want)
    lengths = [t['cycles'] for t in p.report['tried'] if t['cycles']]
    if not p.report['refused']:
        alone = p.doc['vcpl'] - p.report['longer_for_the_batches']
        if not p.delayed or alone < min(lengths):           # with SENDs that wait for a register the schedule is another one, longer
            same('the shortest program tried', alone, max(o.L, min(lengths)))
        behinds = [x.behind for x in p.placed.values()]
        low = max(x.computation for x in p.placed.values())
        if len(p.report['tried']) == 1 and lengths[0] > low and o.levels:
            aim = deadlines.shortest(behinds, low, lengths[0])
            late, owner = deadlines.latest(behinds, aim)[0], {w: at for at, x in p.placed.items() for _i, w in x.behind.leaving}
            early = deadlines.earliest(behinds, aim, late)
            if lengths[0] > aim and any(any(deadlines.between(early, late, owner, part, o.levels).values()) for part in o.parts):
                raise Different('some words may arrive after cycle 0, and no deadline was tried')
        seen['deadlines make the program shorter'] += min(lengths) < lengths[0]
    return seen


# ---------------------------------------------------------------------------------------------------- remedies
def chain(n):
    """one register behind `n` operations, each one on a register of its own: with the lane, all of these registers are sent to it"""
    f = fnx.Fnx()
    f.nome, f.clock = 'chain', 'clk'
    a, r, s = f.registro('a', 16, 1), *([f.registro(f'{k}{i}', 16, i) for i in range(n)] for k in 'rs')
    v = a
    for i, (x, y) in enumerate(zip(r, s)):
        v = f.op('add' if i % 2 else 'xor', 16, [v, x])
        f.prossimo(x, v)
        f.prossimo(y, f.op('add', 16, [y, x]))
        if i % 50 == 0:
            f.uscita(f'o{i}', y)
    f.prossimo(a, v)
    return fnx.leggi_testo(f.testo())


def many_memories(*a):
    return V5.copia_privata(os.path.join(lane.LAB, 'compilatore-v4', 'prove.py'), 'proofs_v4').many_memories(*a)


MOVED, NO_LANE, LEVEL, LEVEL_NO_LANE = 'with instructions moved to cores near', 'without the lane', 'with the memories level', 'with the memories level and without the lane'
# chips that were refused before the remedies, with the registers of the real core: circuit, FPGAs, options, how the first FPGA is accepted, and the cycles of its program
REFUSED = (((dense, 1344, 1340, 4), 1, dict(seeds=(1, 2, 3), exchange=200, L=5), MOVED, 2715),
           ((chain, 700), 1, dict(exchange=1, lane=True), MOVED, 4921),
           ((chain, 1200), 1, dict(NY=2, exchange=1, lane=True), MOVED, 7017),                                     # the lane keeps its instructions when the others move
           ((many_memories, [13458, 10068], [], 508), 1, dict(exchange=1, L=5), LEVEL, 3629),                             # a program too long
           ((many_memories, [13458, 10068] * 2, [], 1016), 2, dict(exchange=1, L=5), LEVEL, 3498),
           ((many_memories, [20856, 8616, 1138, 21732], [], 174, True), 1, dict(NX=8, every=4, exchange=1, L=5), f'{LEVEL}, {MOVED}', 1846))
# cases of fingerprints.py, with fewer registers: {case: {FPGA: how}}
SMALL_REFUSED = {77: {0: f'{NO_LANE}, {MOVED}'}, 113: {0: NO_LANE}, 148: {3: MOVED}, 289: {0: f'{NO_LANE}, {MOVED}'}, 494: {2: MOVED, 4: MOVED}, 573: {3: NO_LANE}, 840: {0: MOVED},
                 1069: {0: MOVED}, 1118: {2: MOVED, 3: MOVED}, 1129: {4: MOVED}, 1401: {0: f'{NO_LANE}, {MOVED}', 1: NO_LANE}, 1533: {0: MOVED}, 1687: {0: MOVED},
                 1876: {0: f'{LEVEL}, {MOVED}'}, 1880: {0: MOVED}, 1925: {1: NO_LANE},
                 4181: {0: LEVEL}, 4765: {0: LEVEL_NO_LANE}}
FAILING = ((840, MOVED, lane.search.BrokenCarry), (840, MOVED, lane.ScheduleStuck), (113, NO_LANE, lane.ScheduleStuck))      # (case, how it is placed, what the new schedule stops with)


def failing_remedy(case, how, error):
    """a remedy that finds no schedule is told, with its reason, and what comes after it is tried: no error goes out"""
    f, F, o, keep = fingerprints.case(case)
    told, again = [], remedies.again

    def stops(*_):
        raise error('stopped by the proof')
    remedies.again = stops
    try:
        C.compile_chip(f, F, o, keep_dead_state=keep, tell=told.append)
    except C.CompileError:
        pass
    finally:
        remedies.again = again
    if not any(re.fullmatch(rf'FPGA \d, {how}: seed \d+: {error.__name__}: stopped by the proof', x) for x in told):
        raise Different(f'{how} stopped by {error.__name__}, and this is what was told: {told}')
    return {'remedies that find no schedule': 1}


def remedies_case(n):
    """a chip that today's placements do not fit: accepted with other ones, said in the report, with the right values"""
    if n >= len(REFUSED) + len(SMALL_REFUSED):
        return failing_remedy(*FAILING[n - len(REFUSED) - len(SMALL_REFUSED)])
    seen = collections.Counter()
    if n < len(REFUSED):
        (make, *args), F, some, how, cycles = REFUSED[n]
        f, how, keep = make(*args), {0: how}, True
        o = C.Options(**dict(dict(NX=2, NY=1), **some))
    else:
        case, how = list(SMALL_REFUSED.items())[n - len(REFUSED)]
        f, F, o, keep = fingerprints.case(case)
    p = C.compile_chip(f, F, o, keep_dead_state=keep)
    same('what was tried', p.report['placed_again'], how)
    if n < len(REFUSED):
        same('cycles', p.report['cycles'], cycles)
    compare(f, p, n, machine_of(p, n, ritardo=(1, o.exchange)), (2, 3) if n < len(REFUSED) else (3, 5))
    fast(f, p, n, random.Random(n))
    for x in how.values():
        seen[x] += 1
    return seen


# ---------------------------------------------------------------------------------------------------- M4
CORES = (dict(NX=2, NY=2, L=5, DP=2), dict(NX=2, NY=1, L=5, DP=1, DT=12), dict(NX=1, NY=1, L=5, DP=1, CN=1, NLOT=32, DT=2))     # of core-v4/prove4.py
WORDS = 1024                                                # of memory in each core of the circuit under test


def circuit_case(seed):
    """X is the bound that the loader gives for this very program: the measured exchange stays below it, and after the first Vcycle nothing waits"""
    sys.path.insert(1, os.path.join(lane.LAB, 'core-v4', 'banco'))
    import rtl4
    r = random.Random(f'circuit {seed}')
    f, F, core, transport = circuits.circuit(seed), r.choice([2, 2, 3, 4]), r.choice(CORES), r.choice([1, 20, 70, 300])
    limits = {k: v for k, v in core.items() if k in rtl4.C4.LIMITI}
    X, seen = transport + 60, collections.Counter()
    for _ in range(12):
        o = C.Options(core['NX'], core['NY'], 1, (r.randint(1, 5),), X, core['L'], levels=r.choice([1, 3, 7]), search=SHORT, transport=transport, ports=core['DP'])
        try:
            p = C.compile_chip(f, F, o, keep_dead_state=True)
            doc = dict(p.doc, W=WORDS, Q=r.choice([p.doc['Q'], 4]))
            if any(m['base'] + m['parole_per_voce'] * m['profondita'] > WORDS for m in doc['memorie'].values()):
                return {'memories too big for this circuit': 1}
            car = rtl4.C4.Caricatore(doc, p.words, limits)
            bound = car.scambio_massimo(transport, core['DP'])
        except (C.CompileError, rtl4.C4.NonAdatto) as e:
            return {f'refused: {re.sub("[0-9]+", "#", str(e))[:70]}': 1}
        if core is CORES[0]:                                # its other sizes are those of the built core: the report has to say the same
            same('the longest exchange', p.report['exchange_bound'], bound)
            sure = bound <= X and time_to_deliver(p, True) <= p.doc['vcpl']
            same('is the Vcycle guaranteed', p.report['guaranteed'], sure)
            seen['guaranteed'] += sure
            seen['not guaranteed'] += bound > X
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
    m.corsa(1)
    once = m.conti['pause']
    m.corsa(12)
    m.svuota()
    m.confronta_n1()
    n = m.conti
    if n['scambio_max'] > X:
        raise Different(f'the exchange took {n["scambio_max"]} cycles, X is {X}')
    same('pauses after the first Vcycle', n['pause'], 2 * once)
    seen['no pause after the first Vcycle'] += 1
    # the values: a slower and uneven transport, against the interpreter; `rtl4` compares circuit and model at every cycle
    m = rtl4.Macchina(car, seed, DP=core['DP'], ritardo=(1, r.choice([5, 100, 2 * X])), sfalsa=r.choice([0, 40]), pronta=r.choice([1, .5]))
    compare(f, p, seed, m, (1, 6, 3))
    m.svuota()
    m.confronta_n1()
    seen['Vcycles'] += 23
    seen['words exchanged on the circuit'] += sum(len(b['voci']) for b in doc['lotti'] if b['tipo'] == 'stato') * 23
    seen['programs on the circuit'] += 1
    return seen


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
    seen = {'the same': 1, 'the same refusal': type(out[0]) is str}
    g = lane.Graph(W, placed, o.L, o.Lf, o.Sc)              # and with a first cycle for some nodes, wherever they are
    heads = [r.choice([0, 0, 0, r.randint(1, 200)]) for _ in g.nodes]
    g.heads = lambda: heads
    try:
        lane.schedule(g, 5, o.depth)
    except lane.ScheduleStuck:
        return seen
    early = [(z.n, z.t, heads[z.n]) for z in g.nodes if z.t < heads[z.n]]
    wrong = [(z.n, i) for z in g.nodes for i, c in g.succ[z.n] if g.nodes[i].t < z.t + c]
    same('nodes before their first cycle, or before what they read', (early[:3], wrong[:3]), ([], []))
    return seen | {'schedules with a first cycle': 1}


def other_operations(text):
    """the FNX-IR of a chip with the same names that computes something else"""
    return re.sub(r'\b(add|and|or|xor|sub)\b', lambda m: dict(add='sub', sub='add', xor='or', **{'and': 'xor', 'or': 'and'})[m[1]], text)


def folder_again(f, F, d, chip, seen):
    """a work folder that is not good any more: another chip with the same names, a compilation that stops half way, a folder that moved, other sources"""
    work, o = os.path.join(d, 'work2'), C.Options(2, 2, 1, (1,), 30, 6)
    os.makedirs(work)
    with open(chip, encoding='utf-8') as h:
        text = h.read()
    other = other_operations(text)
    name = os.path.join(d, 'other.fnx')
    with open(name, 'w', encoding='utf-8') as h:
        h.write(other)

    def program(file, folder):
        try:
            p = C.compile_chip(file, F, o, keep_dead_state=True, folder=folder)
        except C.CompileError as e:
            return str(e)
        return json.dumps(p.doc), p.words, p.data
    fresh = {}
    for file in (chip, name):
        fresh[file] = program(file, tempfile_in(d))
    for third in range(1000, 1050):                         # and one that has nothing in common but the names of the files of the folder
        g = circuits.circuit(third)
        with open(another := os.path.join(d, f'{third}.fnx'), 'w', encoding='utf-8') as h:
            h.write(g.testo())
        if not g.take_images()[1] and type(new := program(another, tempfile_in(d))) is not str:
            fresh[another] = new
            break
    if fresh[chip] == fresh[name] or str in map(type, fresh.values()):
        return
    for file in (chip, name, chip, another, chip):
        same('a folder used by two chips', program(file, work), fresh[file])
    write = work_folder._write

    def stop(file, x):
        if file.endswith('front.pkl'):
            raise KeyboardInterrupt
        return write(file, x)
    work_folder._write = stop
    try:
        program(name, work)                                 # its FPGAs are written, and then it is killed
        raise Different('nothing was written again for another chip')
    except KeyboardInterrupt:
        pass
    finally:
        work_folder._write = write
    same('a folder after a compilation that was stopped', program(chip, work), fresh[chip])
    here = os.getcwd()
    try:
        os.chdir(d)
        program(name, 'work2')                              # by a relative name, from two places
        os.makedirs(os.path.join(d, 'elsewhere', 'work2'))
        os.chdir(os.path.join(d, 'elsewhere'))
        same('a folder of another chip with the same relative name', program(chip, 'work2'), fresh[chip])
        same('a folder by its relative name', program(name, os.path.join('..', 'work2')), fresh[name])
    finally:
        os.chdir(here)
    known = {os.path.abspath(x) for x in work_folder.source_files()}
    loaded = {os.path.abspath(m.__file__) for m in list(sys.modules.values()) if getattr(m, '__file__', None) and os.path.abspath(m.__file__).startswith(lane.LAB + os.sep)}
    ours = {os.path.join(lane.HERE, x) for x in os.listdir(lane.HERE)}
    same('modules in use that the folder does not count', sorted(x for x in loaded - known - ours), [])
    sources, files = work_folder.source_files, [chip]       # one more source: everything is made again
    work_folder.source_files = lambda: sources() + files
    try:
        before = os.stat(os.path.join(work, 'front.pkl')).st_mtime_ns
        same('a folder made by other sources', program(name, work), fresh[name])
        if os.stat(os.path.join(work, 'front.pkl')).st_mtime_ns == before:
            raise Different('the sources changed and the folder was used as it was')
    finally:
        work_folder.source_files = sources
    part, saved = next(q for q in work_folder.read(os.path.join(work, 'front.pkl'))[1].parts.parts if q), work_folder.saved_front
    with open(os.path.join(work, part[0]), 'r+b') as h:     # and a file that another compilation changed: made again
        h.write(b'x')
    work_folder.source_files = lambda: sources() + files
    try:
        same('a folder with a file of another chip', program(name, work), fresh[name])
    finally:
        work_folder.source_files = sources

    os.remove(os.path.join(work, part[0]))                  # or that somebody removed
    work_folder.source_files = lambda: sources() + files
    try:
        same('a folder without one of its files', program(name, work), fresh[name])
    finally:
        work_folder.source_files = sources

    def changed(*a):                                        # changed while this one was using it: an error, not another program
        front = saved(*a)
        with open(os.path.join(work, part[0]), 'r+b') as h:
            h.write(b'x')
        return front
    C.saved_front = changed
    try:
        if 'has changed' not in program(name, work):
            raise Different('a file of the folder was changed and nobody noticed')
    finally:
        C.saved_front = saved
    seen['folders used again after a change'] += 1


def other_options(chip, F, d, seen, with_lane):
    """one folder for the same chip with other options and with two partitions given by hand: always the program that a new folder gives"""
    with open(chip, encoding='utf-8') as h:
        g = anticipa.anticipa(catene_mux.catene_mux(fnx.leggi_testo(h.read()))[0])[0]
    given = []
    for seed in (1, 2, 3):
        given.append(os.path.join(d, f'partition{seed}.json'))
        fronte.salva_divisione(dividi_fpga.dividi_fpga(g, F, seme=seed, a_caso=random.Random(seed) if seed == 3 else None), given[-1])

    def program(L, keep, partition, folder):
        try:
            p = C.compile_chip(chip, F, C.Options(2, 2, 1, (1,), 30, L, 3, lane=with_lane, search=SHORT), keep_dead_state=keep, partition=partition, folder=folder)
        except C.CompileError as e:
            return str(e)
        return json.dumps(p.doc), p.words, p.data, p.removed
    want = {}
    ways = [(5, True, None), (9, True, None), (5, False, None), *((5, True, x) for x in given), (5, True, None)]
    for L, keep, partition in ways:
        folders = [os.path.join(d, 'work3')] + [tempfile_in(d)] * ((L, keep, partition) not in want)
        for folder in folders[::-1]:
            os.makedirs(folder, exist_ok=True)
            got = program(L, keep, partition, folder)
            same(f'a folder used again with L {L}, state to keep {keep}, partition {partition}', got, want.setdefault((L, keep, partition), got))
    moving = os.path.join(d, 'partition.json')
    for x in given:                                         # another partition in a file with the same name
        shutil.copyfile(x, moving)
        same('a folder used again with another partition in the same file', program(5, True, moving, os.path.join(d, 'work3')), want[5, True, x])
    seen['programs that change with the partition given'] += len({str(want[5, True, x]) for x in given}) > 1
    seen['programs that change with the state to keep'] += want[5, True, None] != want[5, False, None]


def more_cores(d, seen):
    """two memories that fit in one FPGA of 4 cores and not in one core: the partition is another one, and the folder has to know"""
    f = fnx.Fnx()
    f.nome, f.clock = 'two', 'clk'
    at = f.registro('at', 14, 1)
    mems = [f.memoria(f'm{i}', 16, 9000, f'm{i}') for i in range(2)]
    read = [f.op('memr', 16, [m, at]) for m in mems]
    total = f.registro('total', 16, 0)
    f.prossimo(total, f.op('add', 16, [f.op('xor', 16, read), total]))
    f.prossimo(at, f.op('add', 14, [at, f.op('extract', 14, [total], [0])]))
    for m, x in zip(mems, reversed(read)):
        f.scrivi(m, f.op('extract', 1, [total], [0]), at, f.op('add', 16, [x, total]))
    for i in range(12):
        x = f.registro(f'r{i}', 16, i)
        f.prossimo(x, f.op('add', 16, [x, total]))
        f.uscita(f'o{i}', x)
    chip, split = os.path.join(d, 'two.fnx'), []
    with open(chip, 'w', encoding='utf-8') as h:
        h.write(f.testo())
    os.makedirs(work := os.path.join(d, 'work4'))
    for NX, NY in ((2, 2), (1, 1), (1, 2), (1, 1), (2, 1)):
        o = C.Options(NX, NY, 1, (1,), 30, 6)
        split.append([C.compile_chip(chip, 2, o, folder=folder).doc['memorie'][f'm{i}']['fpga'] for folder in (work, tempfile_in(d)) for i in range(2)])
        same(f'where the memories are with {NX}x{NY} cores', split[-1][:2], split[-1][2:])
    seen['a partition that changes with the cores'] += split[0] != split[1]
    same('where the memories are with two cores, side by side or one over the other', [split[i][:2] for i in (2, 4)], [split[0][:2]] * 2)


def tempfile_in(d):
    return tempfile.mkdtemp(dir=d)


def spoiled_files(name, chip, d, seen):
    """a program of which one file is another one, with first contents in its memories, or left there by a compilation that then says no"""
    def run():
        x = subprocess.run([sys.executable, '-B', os.path.join(lane.HERE, 'run_chip.py'), chip, new, '--cycles', '2'], capture_output=True, text=True)
        return x.returncode, x.stdout + x.stderr
    new = os.path.join(d, 'spoiled')
    for suffix in ('.fnxp.bin', '.fnxc.bin', None):
        for x in C.compile_lane.SUFFIXES + ('.removed.txt',):
            if os.path.exists(name + x):
                shutil.copyfile(name + x, new + x)
        if suffix and os.path.exists(new + suffix):
            with open(new + suffix, 'r+b') as h:
                old = h.read(1)
                h.seek(0)
                h.write(bytes([old[0] ^ 1]))
            code, said = run()
            if not code or 'is not the file that' not in said:
                raise Different(f'{suffix} is another file, and run_chip.py says {said[-300:]}')
            seen['programs with a file of another'] += 1
    with open(new + '.fnxp.json', encoding='utf-8') as h:
        doc = json.load(h)
    with open(new + '.fnxp.json', 'w', encoding='utf-8') as h:
        json.dump(dict(doc, isa=doc['isa'] + 100), h)
    code, said = run()
    if not code or 'memories with a first content in the program' not in said:
        raise Different(f'a program with first contents, and run_chip.py says {said[-300:]}')
    x = subprocess.run([sys.executable, '-B', os.path.join(lane.HERE, 'compile_multi.py'), chip, '--fpgas', '9', '--torus', '1x1', '--exchange', '1', '--out', new], capture_output=True, text=True)
    same('a compilation that says no', (x.returncode, x.stderr), (1, 'CompileError: 9 FPGAs: from 1 to 8\n'))
    same('files of the program of before', [x for x in os.listdir(d) if x.startswith('spoiled')], [])


def run_chip_case(name, chip, d, seen):
    """what `run_chip.py` compares: the options that it was given, the values that are held, another chip and one that it cannot run"""
    def differs(*_a):
        raise run_chip.esegui.Diverso('one value')

    def main(*args, code=0, compared=lambda *a: f'{a[2:]}'):
        """-> the arguments of its two processes, and what it said at the end"""
        calls, exits, was = [], None, (run_chip.multiprocessing, run_chip.big.confronta, sys.argv)

        def process(target, args):
            calls.append((target.__name__, *args))
            return types.SimpleNamespace(start=lambda: None, join=lambda: None, exitcode=code)
        run_chip.multiprocessing = types.SimpleNamespace(get_context=lambda _how: types.SimpleNamespace(Process=process))
        run_chip.big.confronta, sys.argv = compared, ['run_chip.py', chip, name, *args]
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                run_chip.main()
        except SystemExit as e:
            exits = e.code
        finally:
            run_chip.multiprocessing, run_chip.big.confronta, sys.argv = was
        return calls, exits
    held = os.path.join(d, 'held.json')
    with open(held, 'w', encoding='utf-8') as h:
        json.dump({'a': 5}, h)
    for args, wanted in (((), [100, 1, 10, {}]), (('--cycles', '7', '--seed', '3', '--every', '2', '--held', held), [7, 3, 2, {'a': 5}])):
        calls, exits = main(*args)
        same(f'what run_chip.py runs with {args}', ([(x[0], x[1], [*x[3:]]) for x in calls], exits), ([('program', name, wanted), ('chip', chip, wanted)], None))
        same('where its files go', {os.path.dirname(os.path.dirname(x[2])) for x in calls}, {d})
    same('a run that stops', main(code=3)[1], 'program: exit code 3')
    same('two runs that differ', main(compared=differs)[1], 'DIFFERENT: one value')
    was = run_chip.big.a_caso
    try:
        run_chip.hold({})
        same('nothing held', run_chip.big.a_caso, was)
        run_chip.hold({'a': 5})
        same('a value held, and another one', [run_chip.big.a_caso(1, 2, n, 16) for n in 'ab'], [5, was(1, 2, 'b', 16)])
    finally:
        run_chip.big.a_caso = was

    def run(file):
        x = subprocess.run([sys.executable, '-B', os.path.join(lane.HERE, 'run_chip.py'), file, name, '--cycles', '12', '--every', '5'], capture_output=True, text=True)
        return x.returncode, x.stderr, 'EQUAL' in x.stdout
    with open(chip, encoding='utf-8') as h:
        text = h.read()
    with open(other := os.path.join(d, 'changed.fnx'), 'w', encoding='utf-8') as h:
        h.write(other_operations(text))
    code, said, equal = run(other)
    different = bool(code) and said.startswith('DIFFERENT: ')
    if not different and not (equal and not code) and 'early reads' not in said:
        raise Different(f'another chip, and run_chip.py says {code}: {said[-300:]}')
    seen['programs of another chip that run_chip.py says different'] += different
    f = next(f for f in map(circuits.circuit, itertools.count(1)) if f.mems)
    f = f.with_images({x['nome']: images.Image({i: i + 1 for i in range(x['profondita'])}, True) for x in f.mems.values()})
    with open(full := os.path.join(d, 'full.fnx'), 'w', encoding='utf-8') as h:
        h.write(f.testo())
    same('run_chip.py with a chip with first contents', run(full), (1, 'memories with a first content: this comparison cannot be made\n', False))
    p, q = (C.compile_chip(x, 2, C.Options(2, 2, 1, (1,), 30, 6), keep_dead_state=True) for x in (f, full))
    same('a chip with first contents, from its file', (p.doc, p.words, p.data), (q.doc, q.words, q.data))
    seen['chips with first contents, from their file'] += p.doc['isa'] > 100


DEFAULTS = dict(every=1, seeds=(1,), exchange=1, L=14, Lf=4, Sc=4, lane=False, rounds=10, levels=7, parts=(0.25, 0.15, 0.35, 0.5, 0.75), transport=None, back=1, back_is_given=False,
                network=256, ports=2)
IMPOSSIBLE = (dict(NX=0), dict(NY=0), dict(NX=1, NY=C.compile_lane.CORES + 1), dict(NX=C.compile_lane.CORES + 1, NY=1), dict(every=0), dict(seeds=()), dict(exchange=0), dict(L=2), dict(lane=True, Lf=1), dict(lane=True, L=4, Lf=4), dict(transport=-1),
              dict(back=-1), dict(ports=-1), dict(levels=0), dict(levels=8), dict(network=0), dict(network=257))
POSSIBLE = (dict(NX=1, NY=C.compile_lane.CORES), dict(L=3), dict(lane=True, Lf=2), dict(lane=True, L=5, Lf=4), dict(transport=0), dict(back=0), dict(ports=0), dict(levels=1), dict(network=1))      # at the limits


def options_case(seen):
    """every option of the command line arrives where it is used; one left out has the value it had; an impossible one is refused; and a chip that has no word to send, not even to the host"""
    f = fnx.Fnx()
    f.nome, f.clock = 'alone', 'clk'
    a, b = f.registro('a', 16, 1), f.registro('b', 16, 3)
    f.prossimo(a, f.op('add', 16, [a, b]))
    f.prossimo(b, f.op('xor', 16, [a, b]))
    f = fnx.leggi_testo(f.testo())
    p = C.compile_chip(f, 1, C.Options(1, 1), keep_dead_state=True)
    same('batches of a chip that nobody hears', p.doc['lotti'], [])
    compare(f, p, 0, machine_of(p, 0, ritardo=(1, 1)), (3, 2))
    got, was = [], C.compile_chip
    C.compile_chip = lambda *a: got.append(a) or was(f, 1, C.Options(1, 1), True)
    try:
        with tempfile.TemporaryDirectory() as d, contextlib.redirect_stdout(said := io.StringIO()), contextlib.redirect_stderr(wrong := io.StringIO()):
            C.main(['CHIP', '--fpgas', '3', '--torus', '5x6', '--memories-every', '7', '--seeds', '9', '8', '--exchange', '55', '--transport', '44', '--levels', '2', '--L', '6', '--lane',
                    '--keep-dead-state', '--partition', 'PARTITION', '--processes', '4', '--work', os.path.join(d, 'WORK'), '--out', os.path.join(d, 'out')])
            C.main(short := ['CHIP', '--torus', '5x6', '--exchange', '55', '--out', os.path.join(d, 'out')])
            with open(os.path.join(d, 'out.report.json'), encoding='utf-8') as h:
                report = json.load(h)
            same('no process', (C.main([*short, '--processes', '0']), wrong.getvalue()), (1, 'CompileError: 0 processes\n'))

            def stopped(*_a):
                raise C.BrokenProcessPool
            C.compile_chip = stopped
            same('a process that the system stops', (C.main(short), wrong.getvalue().splitlines()[1][:36]), (1, 'a process of the compiler was stopped'[:36]))
    finally:
        C.compile_chip = was
    options = lambda o: {k: v for k, v in vars(o).items() if k not in ('search', 'depth')}
    (chip, F, o, keep, partition, processes, work, _tell), (_chip, F2, o2, keep2, partition2, processes2, work2, _tell2) = got
    same('the command line', (chip, F, keep, partition, processes, os.path.basename(work)), ('CHIP', 3, True, 'PARTITION', 4, 'WORK'))
    same('its options', options(o), dict(DEFAULTS, NX=5, NY=6, every=7, seeds=(8, 9), exchange=55, back=55, transport=44, levels=2, L=6, lane=True))
    same('the command line with nothing more than it needs', (F2, keep2, partition2, processes2, os.path.dirname(work2 or ''), os.path.exists(work2 or '')), (8, False, None, 1, d, False))
    same('and its options', options(o2), dict(DEFAULTS, NX=5, NY=6, every=4, seeds=(1, 2, 3), exchange=55, back=55))
    same('options left out', options(C.Options(2, 3)), dict(DEFAULTS, NX=2, NY=3))
    same('the report says how long it took', report['seconds'] >= 0, True)
    same('the collector of garbage works again', gc.isenabled(), True)
    same('the report on the screen', json.loads(said.getvalue().splitlines()[-1]), {k: v for k, v in report.items() if k not in ('tried', 'computation')})
    for some in POSSIBLE:
        C.Options(**dict(dict(NX=2, NY=2), **some))
    same('how long until the sender knows', [(x.back, x.back_is_given) for x in (C.Options(1, 1, exchange=9), C.Options(1, 1, exchange=9, back=4))], [(9, False), (4, True)])
    for some in IMPOSSIBLE:
        try:
            C.Options(**dict(dict(NX=2, NY=2), **some))
        except C.CompileError:
            seen['impossible options'] += 1
        else:
            raise Different(f'accepted: {some}')


def failing_deadlines(seen):
    """deadlines with which an FPGA finds no schedule are left out, the first ones too, and the program is made with others"""
    f, was = circuits.circuit(8), C.Team.ask
    for lost in (0, 1):
        tries = []

        def ask(team, what, *rest, tries=tries, lost=lost):
            out = was(team, what, *rest)
            if what is C.length:
                tries.append(out)
                if len(tries) == lost + 1:
                    return dict.fromkeys(out)
            return out
        C.Team.ask = ask
        try:
            p = C.compile_chip(f, 2, C.Options(2, 2, exchange=60, L=5), keep_dead_state=True)
        finally:
            C.Team.ask = was
        seen['deadlines without a schedule'] += len(tries) > 1 and [t['cycles'] is None for t in p.report['tried']].index(True) == lost
        compare(f, p, 0, machine_of(p, 0, ritardo=(1, 60)), (3, 2))


def failing_batches(seen):
    """batches that fit in no Vcycle are a refusal with its reason, and nothing else is tried; and when the sender knows late that a batch was taken, that is how long the exchange can be"""
    f, was = circuits.circuit(8), C.fit

    def fit(*_a):
        raise C.CompileError('stopped by the proof')
    C.fit = fit
    try:
        C.compile_chip(f, 2, C.Options(2, 2, exchange=60, L=5), keep_dead_state=True)
    except C.CompileError as e:
        same('why', str(e), 'stopped by the proof')
    else:
        raise Different('batches that do not fit are accepted')
    finally:
        C.fit = was
    p = C.compile_chip(circuits.circuit(0), 2, C.Options(2, 2, exchange=20, L=5, back=300), keep_dead_state=True)
    sent = {(at, v['slot']): t for (at, _c), x in p.machine.prog.items() for t, (op, v) in x.items() if op == 'XSEND'}
    times = [([sent[b['da'], v['casella']] for v in b['voci']], b) for b in p.doc['lotti'] if b['a'] == 'host' or b['tipo'] == 'stato']
    late = min(p.doc['vcpl'] + b['scadenza'] - 5 - max(ts) for ts, b in times if b['tipo'] == 'stato')
    credit = p.doc['Q'] * p.doc['vcpl'] - max(5 + max(ts) - min(ts) for ts, _b in times) - 300
    same('the longest exchange with a sender that knows late', p.report['exchange_tolerated'], min(late, credit))
    seen['programs with the exchange limited by the copies'] += credit < late


def built_again():
    """the programs in C++: the one that chooses the lane is built in a folder where it is not yet; when the text that they come from has changed, both stop"""
    for module, name, make in ((lane, 'HEADS', lane._source), (lane_choice, 'CHANGES', lambda: lane_choice.program(5))):
        was = getattr(module, name)
        setattr(module, name, (('text that is not there', ''), *was))
        try:
            os.remove(make())
        except RuntimeError as e:
            same('why', 'has changed' in str(e), True)
        else:
            raise Different(f'{name}: the text to change is not there, and nobody says so')
        finally:
            setattr(module, name, was)
    with tempfile.TemporaryDirectory() as d:
        was, lane.built_folder = lane.built_folder, lambda: d
        try:
            name = lane_choice.program(7)
        finally:
            lane.built_folder = was
        same('files of the program that chooses the lane', [os.path.join(d, x) for x in os.listdir(d)], [name])


def files_case(seed):
    """the command line with files, two processes and a folder used twice, against the same compilation in memory; then `run_chip.py`"""
    r, f = random.Random(f'files {seed}'), circuits.circuit(seed)
    F, with_lane = r.choice([2, 3]), seed % 2 == 1
    if seed == 0:
        built_again()
    if f.take_images()[1]:
        return {'memories with a first content': 1}
    with tempfile.TemporaryDirectory() as d:
        chip, name = os.path.join(d, 'chip.fnx'), os.path.join(d, 'out')
        with open(chip, 'w', encoding='utf-8') as h:
            h.write(f.testo())
        seen, reports = collections.Counter(), []
        for X, new, processes in ((30, True, 2), (30, False, 1), (90, False, 1)):       # a process for each step of each FPGA takes seconds to start
            args = [chip, '--fpgas', str(F), '--torus', '2x2', '--memories-every', '1', '--seeds', '1', '2', '--exchange', str(X), '--L', '6', '--processes', str(processes),
                    '--work', os.path.join(d, 'work'), '--out', name, *(['--lane'] if with_lane else [])]
            before = {x.name: x.stat().st_mtime_ns for x in os.scandir(os.path.join(d, 'work'))} if not new else {}
            said = io.StringIO()
            with contextlib.redirect_stdout(said), contextlib.redirect_stderr(said):
                code = C.main(args)
            if code:
                try:
                    C.compile_chip(f, F, C.Options(2, 2, 1, (1, 2), X, 6, lane=with_lane))
                except C.CompileError:
                    return {'refused with files and without': 1}
                raise Different(said.getvalue()[-300:])
            after = {x.name: x.stat().st_mtime_ns for x in os.scandir(os.path.join(d, 'work'))}
            if not new:
                same('files made again', {n for n in after if after[n] != before.get(n)}, set())
            p = C.compile_chip(f, F, C.Options(2, 2, 1, (1, 2), X, 6, lane=with_lane))
            with open(name + '.report.json', encoding='utf-8') as h:
                reports.append(json.load(h))
            same('cycles', reports[-1]['cycles'], p.report['cycles'])
            m, ours = fast_multi.Machine.from_files(name), fast_multi.Machine(p.doc, p.words, p.data)
            for a, b in zip(m.programs, ours.programs, strict=True):
                same('instructions', a.tolist(), b.tolist())
        run = subprocess.run([sys.executable, '-B', os.path.join(lane.HERE, 'run_chip.py'), chip, name, '--cycles', '12', '--every', '5'], capture_output=True, text=True)
        if run.returncode and 'non cambia niente' not in run.stderr and not (reports[-1]['early_reads'] and 'early reads' in run.stderr):
            raise Different(f'run_chip.py: {(run.stdout + run.stderr)[-300:]}')
        seen['programs that run_chip.py says equal'] += not run.returncode
        spoiled_files(name, chip, d, seen)
        run_chip_case(name, chip, d, seen)
        folder_again(f, F, d, chip, seen)
        other_options(chip, F, d, seen, with_lane)
        more_cores(d, seen)
        seen['compilations with files'] += 3
    return seen


CASES = {'remedies': (remedies_case, len(REFUSED) + len(SMALL_REFUSED) + len(FAILING)), 'files': (files_case, 12), 'random': (random_case, 2000), 'spoiled': (spoiled_case, 400), 'rules': (rules_case, 3000), 'same': (same_case, 300), 'circuit': (circuit_case, 200)}
NEEDS = {'remedies': (MOVED, NO_LANE, LEVEL, LEVEL_NO_LANE, f'{NO_LANE}, {MOVED}', f'{LEVEL}, {MOVED}', 'remedies that find no schedule'),
         'random': ('a deadline over 0', 'a word that leaves so late that only its deadline allows it', 'an exchange longer than the Vcycle', 'a word for two FPGAs with two deadlines',
                    'the lane sends to another FPGA', 'a word of another FPGA enters the lane', 'programs with the lane', 'programs without the lane',
                    'pauses with a slower transport', '8 FPGAs', 'one cycle more than the latest makes a pause',
                    'cores with SENDs that wait for a register', 'a test bench that answers to the outputs', 'a test bench that answers takes just the cycles said',
                    'a Vcycle longer for the batches', 'memories with a first content, the lane and early reads'),
         'spoiled': ('spoiled programs', *(f'{k}: seen by the check' for k in KINDS)),
         'files': ('programs that run_chip.py says equal', 'programs with a file of another', 'compilations with files', 'folders used again after a change',
                   'programs that change with the partition given', 'programs that change with the state to keep', 'a partition that changes with the cores',
                   'programs of another chip that run_chip.py says different', 'chips with first contents, from their file'),
         'same': ('the same', 'schedules with a first cycle'),
         'rules': ('deadlines that fit', 'deadlines that do not fit', 'words that arrive', 'words that leave',
                   'few values, some words far from their place', 'too few values, some words before the earliest', 'deadlines make the program shorter', 'cores with SENDs that wait for a register',
                   'programs of a known length', 'lanes chosen by the native scheduler', 'a full queue makes the Vcycle longer',
                   'the table of the test on lr10', 'a program that the check refuses', 'inputs that do not have the time to go in', 'impossible options', 'deadlines without a schedule',
                   'deadlines that need more than one round', 'programs with the exchange limited by the copies'),
         'circuit': ('a deadline over 0', 'a word that leaves so late that only its deadline allows it', 'an exchange longer than the Vcycle', 'a word for two FPGAs with two deadlines',
                     'no pause after the first Vcycle', 'guaranteed', 'not guaranteed')}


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
    a.add_argument('--first-only', action='store_true', help='stop at the first case that does not pass')
    a.add_argument('--no-needs', action='store_true', help='few cases: do not ask that every situation happens')
    x = a.parse_args()
    t0, seen, wrong = time.time(), collections.Counter(), []
    count = CASES[x.proof][1] if x.count is None else x.count
    if count < 1:
        a.error(f'{count} cases')
    with cf.ProcessPoolExecutor(x.processes, mp_context=multiprocessing.get_context('spawn'), max_tasks_per_child=50) as pool:
        for done in cf.as_completed([pool.submit(_guarded, (x.proof, s)) for s in range(x.first, x.first + count)]):
            seed, s, error = done.result()
            seen.update(s)
            if error:
                wrong.append((seed, error))
                print(f'seed {seed}: {error}', flush=True)
                if x.first_only:
                    pool.shutdown(cancel_futures=True)
                    return 1
    for k in sorted(seen):
        print(f'{seen[k]:7d}  {k}')
    missing = [n for n in NEEDS.get(x.proof, ()) if not seen[n] and not x.no_needs]
    print(f'{x.proof}: {count} cases, {len(wrong)} wrong{f", never happened: {missing}" if missing else ""}; {time.time() - t0:.0f} s')
    return bool(wrong or missing)


if __name__ == '__main__':
    sys.exit(main())
