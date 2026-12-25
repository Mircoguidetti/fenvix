"""Automatic tests of the batches and of the order of the XSENDs (PIANO-lotti-invii.md §4, L1-L8). They use the chips and the tools of `prove.py`.

Usage: python test_batches.py [programs | same | cuts | roads | queues | pace | disk | masks | stopped | check | command | faults | all] [--count N] [--from SEED] [--processes 4]
Exits with 1 if anything is wrong. All together: about five minutes with 4 processes.
"""
import argparse
import collections
import contextlib
import copy
import io
import itertools
import json
import math
import os
import random
import sys
import tempfile
import time
import types
from fractions import Fraction

import prove as P
import batches as B
import check_batches as CB
import compila4 as C
import memory_mask
import processi as PR
import registri4
import tempi

sys.path.insert(0, os.path.join(P.QUI, '..', 'core-v4', 'modello'))
import carica4  # noqa: E402  (used from outside: the collection of the v4 core)

COSTS = (0, 0, 1, 2, Fraction(1, 7), Fraction(157, 149), Fraction(47, 10), 30)
REFUSED = 'refused, as without --exchange'


def options(s):
    """a chip of `prove.caso`, up to 8 FPGAs, few registers one time out of two. -> (chip, F, options, arguments of `compila`, generator)."""
    f, _F, o, kw = P.caso(s)
    r = random.Random(90001 * (s + 1))
    F = r.choice([1, 2, 2, 3, 4, 5, 6, 7, 8, 8])
    if s % 2:
        o.R = r.choice([16, 20, 24, 32, 40])
        o.Rn = r.choice([v for v in (4, 8, 16) if 2 * v <= o.R])
    if kw['divisione']:
        kw['divisione'] = lambda g: P.DF.dividi_fpga(g, F, a_caso=random.Random(s))
    o.batches_per_pair, o.row_cost = r.randint(1, B.MAX_BATCHES), Fraction(r.choice(COSTS))
    return f, F, o, kw, r


def compiled(f, F, o, kw):
    """-> (doc, instructions, info), or the reason of the refusal."""
    try:
        return C.compila(f, F, o, **kw)
    except P.morti.ErroreMorti:
        return 'nothing alive'
    except C.ErroreCompila4 as e:
        return P.motivo(e) or f'WRONG: {str(e)[:300]}'


def period_with(doc, info, o, X):
    """the periods of a finished program, for that exchange."""
    live = [x for x in info['scelti'] if x]
    x = B.content(doc, {x['p']: x['vcpl'] for x in live}, {x['p']: x['sends'] for x in live},
                  {k: v for q in info['parti'] if q for k, v in C.words_of(q).items()}, X, o.batches_per_pair, o.row_cost)
    return x['period'], x['period_own_pace']


def collected(doc, prog, content):
    """the collection of `carica4.py` on these batches. -> {FPGA: (steps, most values in a queue)}."""
    class Program:
        vcpl = math.ceil(content['period'])
        lotti = content['lotti']
    x = carica4.Caricatore.__new__(carica4.Caricatore)
    x.p, x.lim, x.raccolta, x.picco, out = Program(), dict(carica4.LIMITI), {}, {}, {}
    x.p.prog = {}
    for k, words in prog.items():
        t, x.p.prog[k] = 0, {}
        for w in words:
            name, v = P.ISA.decodifica(P.TAB, w)
            if name != 'NOP':
                x.p.prog[k][t] = name, v
            t += v['n'] if name == 'NOP' else 1
    x.partenze = {f: [carica4.Lotto(i, 'stato', len(b['voci'])) for i, b in enumerate(content['lotti']) if b['da'] == f] for f in range(doc['F'])}
    for f in range(doc['F']):
        x._raccolta(f)
        out[f] = len(x.raccolta[f]), x.picco[f]
    return out


def program(s, move=None):
    """L2, L3, L5, L6 and the choice (§2.4), on one chip. move: if not None, instead of the --sposta that comes from the seed."""
    f, F, o, kw, r = options(s)
    o.sposta = o.sposta if move is None else move
    count = collections.Counter()

    def wrong(text):
        count['SBAGLIATO'] += 1
        count[f'seed {s}: {text}'] += 1
    today = compiled(f, F, o, kw)
    if isinstance(today, str) and today == 'nothing alive':
        return collections.Counter({today: 1})
    top = today[0]['vcpl'] if not isinstance(today, str) else 60
    o.exchange = r.randint(1, top) if s // 2 % 2 else r.randint(1, 3000)
    candidate, moved, move_trees, road = C.candidato, C.sposta_una, C.SP.sposta, []

    def timed(*a, **k):                                       # §2.2, in every round and after every move: how much the XSENDs weigh, and not in the VCPL
        x, div, i = candidate(*a, **k)
        zs = i['piano'].nodi
        if {z.prio for z in zs if z.tipo == 'xinvio'} - {o.L + i['exchange']}:
            wrong('an XSEND with another weight')
        if any(z.prio != tempi.durata(z, o.L) for z in zs if z.tipo != 'xinvio' and not z.succ):
            wrong('another weight for what is not an XSEND')
        if i['vcpl'] != max([1, *(z.t + tempi.durata(z, o.L) for z in zs)]):
            wrong('another VCPL')
        count['weights looked at after a round of fixes'] += bool(i['exchange'] and i['giri'])
        count['weights looked at after a partition changed by the fixes'] += bool(i['exchange'] and i['spostate'])
        return x, div, i

    def same_schedule(q, r_, o_, tab, by):                    # §2.4: trees are moved with the schedule of the candidate they start from
        road[:] = [by]
        x = moved(q, r_, o_, tab, by)
        if (x is not None) != (road[1:] != [] and road[1] < r_[by]):
            wrong('moved trees kept for nothing, or thrown away though it goes down')
        if x and (x['exchange'] != r_['exchange'] or x[by] >= r_[by]):
            wrong('trees moved with another schedule, or kept for nothing')
        return x

    def looking(W, div, attempt, **k):                        # what `sposta.py` is told is what must go down
        def told(d):
            x = attempt(d)
            v = max((z.t + tempi.durata(z, o.L) for z in x[2]['piano'].nodi), default=1)
            if x[2]['vcpl'] != (v if road[0] == 'vcpl' else B.period(v, B.ends(x[2]['sends'], B.cut(x[2]['sends'], o.batches_per_pair, o.row_cost), o.row_cost), o.L, o.exchange)):
                wrong('moving trees looks at another number')
            return x
        x = move_trees(W, div, told, **k)
        road.append(x[1][2]['vcpl'])                          # where it ends
        return x
    C.candidato, C.sposta_una, C.SP.sposta = timed, same_schedule, looking
    try:
        now = compiled(f, F, o, kw)
    finally:
        C.candidato, C.sposta_una, C.SP.sposta = candidate, moved, move_trees
    if isinstance(now, str):
        if now.startswith('WRONG') or not isinstance(today, str):
            wrong(now)
        return collections.Counter({REFUSED: 1}) + count
    doc, prog, info = now
    x, live = info['batches'], [q for q in info['scelti'] if q]
    e = P.esegui(f, doc, prog, 20, s, python=s % 8 == 0, tolti=info['tolti'])
    if e:
        wrong(e)
    count['run'] += 1
    count['F > 1'] += F > 1
    count['more than one batch for a pair'] += any(n > 1 for n in collections.Counter((b['da'], b['a']) for b in x['lotti']).values())
    count['fixes of the registers with early XSENDs'] += any(q.get('exchange') and q.get('giri') for q in info['candidati'])
    count['trees moved'] += any('spostati' in q for q in live)
    # L3: the exchanges, from the batches only
    again = collections.defaultdict(list)
    for b in x['lotti']:
        for w in b['voci']:
            again[b['da'], w['casella']] += [[b['a'], *q] for q in w['posti']]
    if {k: sorted(v) for k, v in again.items()} != {(q['fpga'], q['casella']): sorted(q['destinazioni']) for q in doc['scambi'] if q['destinazioni']}:
        wrong('the batches do not carry the exchanges of the program')
    # L6: the collection of the loader of the v4 core
    try:
        steps = collected(doc, prog, x)
        if steps != {p: (info['batches_facts']['steps'][p], info['batches_facts']['queue'][p]) for p in range(F)}:
            wrong(f'collection: {steps}, for the check {info["batches_facts"]}')
    except carica4.NonAdatto as e:
        wrong(f'collection: {e}')
    if any('scadenza' in b for b in x['lotti']) or (not x['lotti']) != (not any(q['destinazioni'] for q in doc['scambi'])):
        wrong('deadlines, or no batches though there are words to send')
    for p, d in x['cycles_above_the_bound'].items():          # §2.5: how far from the last XSEND plus two rows
        q = info['scelti'][int(p)]
        if d < 0 or abs(max(q['vcpl'], q['ultimo_xsend'] + o.L + o.exchange + 2 * o.row_cost + d) - x['period_per_fpga'][p]) > 1e-6:
            wrong(f'FPGA {p}: {d} cycles above the bound')
        count['above the bound'] += d > 0
    # §2.4: the best candidate of each FPGA. A candidate that sends early counts X, so its XSENDs come first in every tie
    key = lambda q: (q['period'], q['vcpl'], q['ultimo_xsend'], -q['passi'], q['seme'], q['exchange'])
    good = [q for q in info['candidati'] if 'errore' not in q]
    if not o.sposta:
        for q in live:
            if key(q) != min(key(c) for c in good if c['p'] == q['p']):
                wrong('not the best candidate')
    for q in good:
        if {c['exchange'] for c in info['candidati'] if 'exchange' in c and (c['p'], c['seme'], c['passi']) == (q['p'], q['seme'], q['passi'])} != {0, o.exchange}:
            wrong('a partition without its two schedules')
        last = q['ultimo_xsend']
        if q['period'] < max([q['vcpl']] + [last + o.L + o.exchange + 2 * o.row_cost] * (last >= 0 and any(w[3] for w in q['sends']))):
            wrong('a period shorter than the last XSEND allows')
    if isinstance(today, str):
        return count
    count['programs different from that of today'] += (doc, prog) != today[:2]
    # L5: never longer than the program of today
    period, pace = period_with(today[0], today[2], o, o.exchange)
    if x['period'] > period:
        wrong(f'period {x["period"]}, with the program of today {period}')
    count['shorter period'] += x['period'] < period
    count['shorter period, trees moved'] += x['period'] < period and any('spostati' in q for q in live)
    if x['period_own_pace'] > x['period']:
        wrong('each at its own pace is slower than all together')
    count['at its own pace: shorter'] += x['period_own_pace'] < pace
    count['at its own pace: longer'] += x['period_own_pace'] > pace
    count['at its own pace: longer by more than 3 %'] += x['period_own_pace'] > 1.03 * pace
    return count


def with_moves(s):
    return program(s, True)


def one_fpga_shorter():
    """§2.8: a right program where the collection of an FPGA takes longer than its own period, but not than that of the machine."""
    f, _F, o, kw = P.caso(91)
    o.exchange = 2
    x = compiled(f, 7, o, dict(kw, divisione=None))
    if isinstance(x, str):
        return collections.Counter({'SBAGLIATO': 1, x: 1})
    b, facts = x[2]['batches'], x[2]['batches_facts']
    return collections.Counter({'accepted': 1, 'of use': any(facts['steps'][int(p)] > v for p, v in b['period_per_fpga'].items())})


def ring(n, F, fixed):
    """n words of 16 bits in each FPGA, each read by all the others. fixed: takes the partition."""
    f = P.fnx.Fnx()
    f.nome, f.clock = 'ring', 'clk'
    a = f.ingresso('a', 16)
    own = [[f.registro(f's{p}_{j}', 16, p * 100 + j) for j in range(n)] for p in range(F)]
    for p in range(F):
        for j in range(n):
            x = a
            for q in range(F):
                x = x if q == p else f.op('xor', 16, [x, own[q][j]])
            f.prossimo(own[p][j], f.op('add', 16, [own[p][j], x]))
        f.uscita(f'o{p}', own[p][0])
    fixed.update({('r', f's{p}_{j}'): p for p in range(F) for j in range(n)})
    fixed.update({('o', p): p for p in range(F)})
    return P.fnx.leggi_testo(f.testo())


def awkward(_s=0):
    """§2.4 and §2.8 on chips made for them, in memory and on disk: only the schedule that sends early fits with the first arrangement of the memories;
    the program with the shortest period goes beyond the limits of the v4 core and that of today does not; both do."""
    count, fixed = collections.Counter(), {}
    memories, words = P.many_memories([9000, 13000, 20, 9000, 9000, 200, 9000, 14000], [], 6, True), ring(100, 8, fixed)

    def both(f, F, o, kw):
        """-> (what comes out in memory, what was said, the same on disk, with a file for each candidate)."""
        said, out = [], []
        with tempfile.TemporaryDirectory() as folder:
            for way in (lambda: C.compila(f, F, o, detto=lambda *a: said.append(' '.join(map(str, a))), **kw),
                        lambda: C.compila_su_disco(None, os.path.join(folder, 'a'), F, o, detto=lambda *a: said.append(' '.join(map(str, a))), f=f, **kw)):
                try:
                    out.append(way())
                except C.ErroreCompila4 as e:
                    out.append(str(e))
            files = len([n for n in os.listdir(os.path.join(folder, 'a.lavoro')) if n.startswith('cand-')])
        if isinstance(out[0], str):
            same = out[0] == out[1]
        else:
            same = out[0][:2] == out[1][:2] and files == sum('errore' not in q for q in out[0][2]['candidati'])
        return out[0], [x for x in said if 'trying the program of today' in x or 'on the v4 core: too many steps' in x], same

    def look(name, good):
        count[name if good else 'SBAGLIATO'] += 1
        if not good:
            count[f'seed 0: {name}: no'] += 1
    kw = {'tieni_stato': True}
    o = C.Opzioni(2, 1, 1, (1,), L=3, R=45, Rn=8)
    today, _t, same = both(memories, 3, o, kw)
    look('refused at first', not isinstance(today, str) and same and any('errore' in x for x in today[2]['candidati']))
    o.exchange = 1
    x, _t, same = both(memories, 3, o, kw)
    fits = collections.Counter((q['p'], q.get('again', False), q['exchange']) for q in x[2]['candidati'] if 'errore' not in q)
    look('only the early schedule fits at first', any(fits[p, False, 1] and not fits[p, False, 0] for p in range(3)))
    look('no longer than today', x[2]['batches']['period'] <= period_with(today[0], today[2], o, 1)[0])
    look('the same on disk', same)
    kw['divisione'] = lambda g: P.DF.dividi_fpga(g, 8, fissa=fixed)
    o = C.Opzioni(4, 4, 1, (1,))
    today, warned, _same = both(words, 8, o, kw)
    look('without --exchange it only warns', len(warned) == 2)
    for X, what in ((13, 'the program of today'), (1, 'refused'), (30, 'as chosen')):
        o.exchange = X
        x, tried, same = both(words, 8, o, kw)
        if what == 'refused':
            good = isinstance(x, str) and 'too many steps of collection' in x and 'a longer --exchange' in x
        else:
            good = not isinstance(x, str) and (x[:2] == today[:2]) == (what == 'the program of today')
        look(f'X {X}: {what}', good and same and len(tried) == 2 * (what != 'as chosen'))
    look('the limits of the v4 core', CB.LIMITS == kinds('limits'))
    # the same chip with a memory that does not start from 0: the program of today must have its contents too
    f = ring(100, 8, fixed)
    rom, q = f.memoria('rom', 16, 16, 'rom'), f.registro('q', 16, 0)
    f.prossimo(q, f.op('memr', 16, [rom, f.op('extract', 4, [next(iter(f.regs))], [0])]))
    f.uscita('q', q)
    f = P.fnx.leggi_testo(f.testo()).with_images({'rom': P.IMAGES.Image({i: 0x1000 + i for i in range(16)}, True)})
    kw['divisione'] = lambda g: P.DF.dividi_fpga(g, 8, fissa=collections.defaultdict(lambda: 3, fixed))
    o.exchange = 13
    x, tried, same = both(f, 8, o, kw)
    good = not isinstance(x, str) and same and len(tried) == 2 and list(x[0]['immagini']) == ['rom']
    look('the program of today, with first contents', good and P.esegui_programma(f, P.modello_rif.Programma(*x[:2], P.TAB, images=True), 8, 1) is None)
    return count


def exact(_s=0):
    """§2.8: the numbers of the v4 core (PROGETTO-core-v4.md §2.1 and §2.3), and batches of 33 words: two rows and the header."""
    count, fixed = collections.Counter(), {}
    count['numbers' if (CB.LANES, CB.QUEUE, CB.STEPS, CB.ROWS_PER_BATCH, CB.ROWS, CB.COPIES) == (8, 512, 4096, 255, 1024, 2) and B.MAX_ROWS == 255 else 'SBAGLIATO'] += 1
    f = ring(33, 2, fixed)
    o = C.Opzioni(4, 4, 1, (1,), exchange=200, row_cost=7, batches_per_pair=1)
    x = compiled(f, 2, o, {'tieni_stato': True, 'divisione': lambda g: P.DF.dividi_fpga(g, 2, fissa=fixed)})
    if isinstance(x, str):
        return count + collections.Counter({'SBAGLIATO': 1, x: 1})
    b = x[2]['batches']
    def limited(name, n):
        before = getattr(CB, name)
        setattr(CB, name, n)
        try:
            return CB.check(x[0], x[1], b, 200, 1, 7)[0]
        finally:
            setattr(CB, name, before)
    way = {(k, p): n for k, p, n in limited('ROWS', 0).get('more than 1,024 rows in one direction', ())}
    count['rows' if way == {(k, p): 4 for k in ('out', 'in') for p in (0, 1)} and limited('ROWS_PER_BATCH', 1) and not limited('ROWS_PER_BATCH', 2) else 'SBAGLIATO'] += 1
    count['33 words' if [len(q['voci']) for q in b['lotti']] == [33, 33] and b['period'] == max(q['ultimo_xsend'] for q in x[2]['scelti']) + 3 * 7 + o.L + 200 else 'SBAGLIATO'] += 1
    return count


def roads(s):
    """§2.4: the choice alone, on made up candidates and moves, against the rule written again."""
    r = random.Random(s)
    live, o = range(r.randint(1, 4)), types.SimpleNamespace(exchange=r.choice([0, 1, 1, 1]), sposta=r.random() < .9, row_cost=Fraction(1), batches_per_pair=7)
    some = [dict(p=p, seme=seed, passi=n, exchange=X, vcpl=r.randint(5, 9), ultimo_xsend=r.randint(1, 3), period=Fraction(r.randint(9, 13), r.choice([1, 1, 2])), step=0)
            for p in live for n in (2, 1) for seed in (1, 2) for X in {0, o.exchange}]
    r.shuffle(some)                                           # the choice does not depend on the order
    if o.exchange and r.random() < .2:                        # the two schedules of a division with the same numbers: that of today
        for x in some:
            x.update({k: v for y in some if (y['p'], y['seme'], y['passi']) == (x['p'], x['seme'], x['passi']) and not y['exchange'] for k, v in y.items() if k != 'exchange'})
    fail = r.choice([.15, .15, .9])
    for x in some:
        if r.random() < fail and (x['seme'], x['passi']) != (1, 2):
            x['errore'] = 'does not fit'
    if o.exchange and r.random() < .1:                        # an FPGA where only the schedule that sends early fits
        for x in some:
            if x['p'] == 0 and not x['exchange']:
                x['errore'] = 'does not fit'

    fits = all(any(x['p'] == p and not x['exchange'] and 'errore' not in x for x in some) for p in live)

    def move(p, x, by):
        q = random.Random(f'{s} {p} {x["seme"]} {x["passi"]} {x["exchange"]} {by} {x["step"]}')
        other = 'vcpl' if by == 'period' else 'period'        # what goes down is `by`; the other goes where it wants
        return dict(x, **{by: x[by] - q.choice([1, 2]), other: x[other] + q.choice([-4, -2, 0, 1])}, step=x['step'] + 1) if q.random() < .6 else None

    def follow(those, key, by):
        now = {p: min((x for x in those if x['p'] == p and 'errore' not in x), key=key) for p in live}
        tried = set()
        while o.sposta:
            top = max(x[by] for x in now.values())
            p = min(p for p in live if now[p][by] == top)
            x = None if p in tried else move(p, now[p], by)
            if x is None:
                break
            tried.add(p)
            now[p] = x
        return now, max(x['period'] for x in now.values())
    today_key = lambda x: (x['vcpl'], x['ultimo_xsend'], -x['passi'], x['seme'])
    if o.exchange:
        (best, end), which = follow(some, lambda x: (x['period'], *today_key(x), x['exchange']), 'period'), 'the road of the period'
    else:
        (best, end), which = follow(some, today_key, 'vcpl'), 'X = 0: as today, whatever the periods are'
    if o.exchange and o.sposta and fits:
        other, end2 = follow([x for x in some if not x['exchange']], today_key, 'vcpl')
        if end2 <= end:
            best, which = other, 'the road of today' if end2 < end else 'the same period: the road of today'
    if C.today_fits(some, live) != fits:
        return collections.Counter({'SBAGLIATO': 1, f'seed {s}: does the schedule of today fit? {fits}': 1})
    if fits:                                                  # what is tried beyond the limits of the v4 core
        only = follow([x for x in some if not x['exchange']], today_key, 'vcpl')[0]
        if C.choose(some, len(live), list(live), o, move, only_today=True)[0] != [only[p] for p in live]:
            return collections.Counter({'SBAGLIATO': 1, f'seed {s}: not the program of today': 1})
    chosen = C.choose(some, len(live), list(live), o, move)[0]
    if chosen != [best[p] for p in live]:
        return collections.Counter({'SBAGLIATO': 1, f'seed {s}: {chosen}, expected {best}': 1})
    return collections.Counter({which: 1})


def queues(s):
    """L6: the collection of the check against that of `carica4.py`, on made up programs with many cores."""
    r = random.Random(s)
    cores, L = r.choice([1, 4, 9, 24] if not s % 2 else [40, 100, 200]), 14
    emitted, slot, content = {}, 0, []
    for c in range(cores):
        at = r.sample(range(r.choice([20, 60, 300])), r.randint(0, 20))
        if s % 2:                                             # few words in every core, in the first cycles and in the last: the steps go on into the next Vcycle
            at = [*r.sample(range(4), r.randint(0, 3)), *r.sample(range(60, 64), r.randint(0, 3))]
        for t in sorted(at):
            emitted[slot] = t, c
            slot += 1
    in_order = sorted(emitted, key=lambda x: emitted[x])
    for g in range(1, r.randint(2, 4)):
        mine = [x for x in in_order if r.random() < .7]
        at = sorted(r.sample(range(len(mine) + 1), min(len(mine), r.randint(0, 2))))
        content += [mine[a:b] for a, b in zip([0, *at], [*at, len(mine)]) if mine[a:b]]
    emitted = {x: tc for x, tc in emitted.items() if any(x in b for b in content)}                     # `carica4.py` wants every XSEND in a batch
    in_order = [x for x in in_order if x in emitted]
    period = max([t for t, _c in emitted.values()], default=0) + L + r.choice([1, 30, 500])
    if s % 2:                                                 # the shortest possible
        period = max([t for t, _c in emitted.values()], default=0) + L
    steps = CB.collection(emitted, content, 10**6)[0]
    if steps > 1 and CB.collection(emitted, content, steps - 1) != (steps, 0):
        return collections.Counter({'SBAGLIATO': 1, f'seed {s}: more steps than the period': 1})
    period = max(period, steps + r.choice([0, 0, 1, 3, 10]))
    prog = collections.defaultdict(list)
    for x in in_order:
        t, c = emitted[x]
        at = sum(P.ISA.decodifica(P.TAB, w)[1]['n'] if P.ISA.decodifica(P.TAB, w)[0] == 'NOP' else 1 for w in prog[0, c])
        prog[0, c] += ([P.ISA.codifica(P.TAB, 'NOP', n=t - at)] if t > at else []) + [P.ISA.codifica(P.TAB, 'XSEND', slot=x, a=0)]
    theirs = collected({'F': 1}, prog, {'period': period, 'lotti': [{'da': 0, 'voci': [{'casella': x} for x in b]} for b in content]})[0]
    mine = CB.collection(emitted, content, period)
    return collections.Counter({'same steps and queues' if mine == theirs else 'SBAGLIATO': 1, 'more than 8 cores in a cycle': cores > 8, 'a queue still full in the next Vcycle': mine[1] > CB.collection(emitted, content, 10**6)[1],
                                f'seed {s}: {mine}, {theirs}': mine != theirs})


def same_as_today(s):
    """L1: with X = 0 the program is that of today, whatever cost and number of batches are given."""
    f, F, o, kw, _r = options(s)
    x = compiled(f, F, o, kw)
    o.batches_per_pair, o.row_cost = 2, Fraction(0)
    y = compiled(f, F, o, kw)
    if isinstance(x, str) or isinstance(y, str):
        return collections.Counter({'refused both times' if x == y else 'SBAGLIATO': 1})
    names = lambda i: [[q.get(k) for k in ('p', 'seme', 'passi', 'vcpl', 'errore')] for q in i['candidati']]
    return collections.Counter({'same program' if x[:2] == y[:2] and names(x[2]) == names(y[2]) else 'SBAGLIATO': 1})


def cuts(s):
    """L4: the cuts against all those possible at the same cycles, then against cuts that differ from pair to pair."""
    r = random.Random(s)
    receivers = range(1, r.randint(1, 3) + 1)
    many = s % 40 in (6, 21)                                  # many cycles, as in a large program; the second ones with short batches and cost 0
    full = s % 20 == 13                                       # almost a batch for each cycle, cost 0
    cycles = sorted(r.sample(range(0, r.choice([12, 60, 400])), r.randint(8 if s % 10 == 3 else 1, 10)) if not many else r.sample(range(400), r.randint(20, 40)))
    sends, slot = [], 0
    for t in cycles:
        for c in range(r.choice([1, 1, 2, 20, 45] if s % 4 != 1 else [1, 3, 5, 7] if many else [20, 45, 45] if full else [1, 16, 32, 32, 45])):      # with short batches: rows exactly full
            sends.append((t, c, slot, tuple(sorted(r.sample(receivers, r.randint(1, len(receivers)))))))
            slot += 1
    r.shuffle(sends)
    most, cost = r.randint(1, 4), Fraction(r.choice(COSTS))
    if many:
        most, cost = r.randint(2, 3), Fraction(0) if s % 4 == 1 else cost or Fraction(47, 10)
    elif s % 10 == 3:                                         # up to the most that the option accepts
        most, cost = 5 + s // 20 % 3, Fraction(0) if full else cost
    if s % 6 == 5 and not full:                               # the largest numbers that the options accept
        far = r.choice([1, 10**5])
        sends, cycles = [(t * far, *x) for t, *x in sends], [t * far for t in cycles]
        cost = r.choice([Fraction(1753731343, 10**9), Fraction(r.randint(1, 10**9), 10**9), Fraction(10**12 - 1, 10**9)])
    count = collections.Counter()

    limit = random.Random(f'rows {s}').randint(1 if cost else 2, 2) if s % 4 == 1 else 255                 # of a batch; with cost 0 a cycle alone never goes beyond

    def look(at):
        """(has it batches that are too long, end, batches), written apart."""
        free, n, before, long = Fraction(0), 0, -1, False
        for t in at:
            words = collections.Counter(g for x in sends if before < x[0] <= t for g in x[3])
            free = max(free, t) + sum(1 + math.ceil(w / 32) for w in words.values()) * cost
            n, before = n + len(words), t
            long |= any(math.ceil(w / 32) > limit for w in words.values())
        return long, free, n if cost else len(at)             # with cost 0 the fewest groups
    best = min(look([*some, cycles[-1]]) for k in range(most) for some in itertools.combinations(cycles[:-1], k))
    B.MAX_ROWS, before = limit, B.MAX_ROWS
    try:
        mine = B.cut(sends, most, cost)
    finally:
        B.MAX_ROWS = before
    if not cost and best[2] > 1:                              # each group as long as it can be
        latest = max([*some, cycles[-1]] for some in itertools.combinations(cycles[:-1], best[2] - 1) if not look([*some, cycles[-1]])[0])
        if mine != latest:
            return collections.Counter({'SBAGLIATO': 1, f'seed {s}: cuts {mine}, the latest {latest}': 1})
    if look(mine) != best or len(mine) > most or mine[-1] != cycles[-1] or mine != sorted(set(mine)):
        return collections.Counter({'SBAGLIATO': 1, f'seed {s}: cuts {mine}: {look(mine)}, the best {best}': 1})
    if max(B.ends(sends, mine, cost).values()) != best[1]:
        return collections.Counter({'SBAGLIATO': 1, f'seed {s}: another end': 1})
    count['best cuts'] += 1
    count['a batch too long: never, by cutting more'] += limit < 255 and not best[0] and look(cycles[-1:])[0]
    count['a batch too long: always'] += best[0]
    count['7 groups needed, with cost 0'] += not cost and best[2] == 7
    count['more than one group'] += len(mine) > 1
    count['many cycles'] += many and len(mine) > 1
    count['many cycles, with cost 0'] += many and len(mine) > 1 and not cost
    count['a batch too long: cut, with cost 0'] += not cost and len(mine) > 1
    count['fewer groups than allowed, and cost > 0'] += bool(cost) and len(mine) < min(most, len(cycles))
    if len(cycles) <= 6 and cost and limit == 255:
        of = {g: sorted({x[0] for x in sends if g in x[3]}) for g in receivers}
        ways = []
        for g, ts in of.items():
            total = collections.Counter(x[0] for x in sends if g in x[3])
            ways.append([])
            for k in range(min(most, len(ts))):
                for some in itertools.combinations(ts[:-1], k):
                    edge = [-1, *some, *ts[-1:]]
                    ways[-1].append([(b, 1 + math.ceil(sum(n for t, n in total.items() if a < t <= b) / 32)) for a, b in zip(edge, edge[1:])] if ts else [])
        apart = best[1]
        for some in itertools.product(*(w or [[]] for w in ways)):
            free = Fraction(0)
            for t, n in sorted(b for w in some for b in w):
                free = max(free, t) + n * cost
            apart = min(apart, free)
        loss = best[1] / apart - 1
        count['cuts by pair: compared'] += 1
        count['cuts by pair: would end earlier'] += loss > 0
        count['cuts by pair: earlier by more than 5 %'] += loss > .05
    return count


def pace(s):
    """L7: the period when each FPGA restarts as soon as it can, against running 1,040 Vcycles; and the one of the check, written apart."""
    r = random.Random(s)
    F, d = r.randint(1, 8), r.choice([1, 1, 7])
    vcpls = {p: r.randint(1, r.choice([5, 100])) for p in range(F)}
    L, X = r.randint(1, 14), r.randint(0, 100)
    ends = {o: {g: Fraction(r.randint(0, 100 * d), d) for g in range(F) if g != o and r.random() < r.choice([.2, .6, 1])} for o in range(F)}
    arcs = [(p, p, v * d) for p, v in vcpls.items()] + [(o, g, int((e + L + X) * d)) for o, x in ends.items() for g, e in x.items()]
    start, early = [0] * F, None
    for k in range(1040):
        if k == 200:
            early = start
        start = [max(start[a] + w for a, b, w in arcs if b == g) for g in range(F)]
    run = Fraction(max(b - a for a, b in zip(early, start)), 840 * d)
    got = B.own_pace(vcpls, ends, L, X), CB._own_pace(vcpls, {(o, g): e + L + X for o, x in ends.items() for g, e in x.items()})
    if got != (run, run):
        return collections.Counter({'SBAGLIATO': 1, f'seed {s}: {got}, running them {run}': 1})
    return collections.Counter({'same as running them': 1, 'decided by a loop of more FPGAs': run > max(vcpls.values())})


NAMES = ('.fnxp.json', '.fnxp.bin', '.rapporto.json', '.batches.json')


def disk(s):
    """the way of the command line against that in memory, with trees moved; names of the files; nothing old is left after a refusal."""
    f, F, o, kw, r = options(s)
    o.exchange, o.sposta, count = r.choice([0, r.randint(1, 80), r.randint(1, 3000)]), True, collections.Counter()
    if kw['divisione']:                                       # the partition must reach the other process
        f0 = f if kw['tieni_stato'] else None
        if f0 is None:
            try:
                f0 = P.morti.togli(f, kw['osserva'])[0]
            except P.morti.ErroreMorti:
                return collections.Counter({'nothing alive': 1})
        kw['divisione'] = None
    x = compiled(f, F, o, kw)

    def wrong(text):
        count['SBAGLIATO'] += 1
        count[f'seed {s}: {text}'] += 1
    with tempfile.TemporaryDirectory() as folder:
        out, said = os.path.join(folder, 'a'), []
        for n in NAMES:
            with open(out + n, 'w', encoding='utf-8') as h:
                h.write('{}')
        try:
            doc, prog, report = C.compila_su_disco(None, out, F, o, processi=1, detto=lambda *a: said.append(' '.join(map(str, a))), f=f, **kw)
        except (C.ErroreCompila4, P.morti.ErroreMorti) as e:
            left = [n for n in NAMES if os.path.exists(out + n)]
            if left or not isinstance(x, str):
                wrong(f'refused on disk only, or old files left {left}: {e}')
            return collections.Counter({'refused both ways, nothing old is left': 1}) + count
        if isinstance(x, str):
            wrong(f'refused in memory only: {x}')
            return count
        if (doc, prog) != x[:2]:
            wrong('another program')
        with open(out + '.batches.json', encoding='utf-8') as h:
            if json.load(h) != json.loads(json.dumps(x[2]['batches'])):
                wrong('other batches')
        with open(out + '.rapporto.json', encoding='utf-8') as h:
            written = json.load(h)
        if written['batches'] != json.loads(json.dumps({k: v for k, v in x[2]['batches'].items() if k != 'lotti'})):
            wrong('other numbers in the report')
        names = {n for n in os.listdir(out + '.lavoro') if n.startswith('cand-')}
        fits = [q for q in x[2]['candidati'] if 'errore' not in q]
        # with X = 0 the names of always; else one file for every schedule, and one for every road that moved trees
        expected = {f'cand-{q["p"]}-{q["passi"]}-{q["seme"]}' + ('-again' if q.get('again') else '') + ('-early' if q['exchange'] else '') + '.pkl' for q in fits}
        moved = {n for n in names if 'spostato' in n}
        if names - moved != expected or any(('-vcpl' in n or '-period' in n) != (o.exchange > 0) for n in moved):
            wrong(f'names of the candidates: {sorted(names ^ expected)[:4]}')
        count['same program and same batches'] += 1
        count['with --exchange'] += o.exchange > 0
        count['with trees moved'] += bool(moved)
        roads = {n.rsplit('-', 1)[1] for n in moved}
        count['both roads moved trees'] += len(roads) == 2
        if (o.exchange > 0) != any(q.startswith('period with an exchange') for q in said):
            wrong('the period is not said, or is said without --exchange')
    return count


def stopped(s):
    """§2.8: a program with an error does not come out, either way, and no file is left; only one that just goes beyond the limits of the v4 core gives way
    to the program of today."""
    f, F, o, kw, _r = options(s)
    count, check, between, today_fits = collections.Counter(), CB.check, C.controlla4.controlla_scambi, C.today_fits
    o.exchange = 0
    today = compiled(f, F, o, kw)
    made_up, limit, tries = {'made up': [1]}, {min(CB.LIMITS): [1]}, 0

    def damaged(first, then):
        """the check of the batches: its errors at the first try and at the next ones."""
        def look(*a):
            nonlocal tries
            tries += 1
            return dict(first if tries == 1 else then), *check(*a)[1:]
        return look
    for X, first, then, first_between, wanted, *no_today in (
            (0, made_up, {}, {}, 'made up'),                  # without --exchange too
            (50, made_up, made_up, {}, 'made up'),
            (50, made_up, {}, {}, 'made up'),                 # the program of today would be right, but it must not hide the error
            (50, {**made_up, **limit}, {}, {}, 'made up'),
            (50, limit, {}, made_up, 'made up'),              # an error that is not of the batches
            (50, limit, limit, {}, 'a longer --exchange'),
            (50, limit, {}, {}, 'a longer --exchange', True), # as if the schedule of today did not fit: the reason is the limit
            (50, limit, {}, {}, None)):
        o.exchange = X
        if isinstance(compiled(f, F, o, kw), str):
            continue
        if wanted is None and isinstance(today, str):
            wanted = min(CB.LIMITS)
        if no_today:
            C.today_fits = lambda *_: False
        CB.check = damaged(first, then)
        C.controlla4.controlla_scambi = lambda *a: dict(first_between) if first_between and not tries else between(*a)
        try:
            with tempfile.TemporaryDirectory() as folder:
                out = os.path.join(folder, 'a')
                for way in (lambda: C.compila(f, F, o, **kw), lambda: C.compila_su_disco(None, out, F, o, processi=1, detto=lambda *a: None, f=f, **kw)):
                    tries = 0
                    try:
                        x = way()
                        good = wanted is None and x[:2] == today[:2]
                    except C.ErroreCompila4 as e:
                        good = wanted is not None and wanted in str(e)
                    count[('stopped' if wanted else 'the program of today instead') if good else 'SBAGLIATO'] += 1
                    if not good:
                        count[f'seed {s}: X {X}, first {first}, {first_between}, then {then}'] += 1
                left = [n for n in NAMES if os.path.exists(out + n)]
                count['SBAGLIATO'] += bool(left) != (wanted is None)
        finally:
            CB.check, C.controlla4.controlla_scambi, C.today_fits = check, between, today_fits
    return count


def command(_s=0):
    """the options of the command line reach the compiler; wrong ones are refused."""
    count = collections.Counter()

    def look(good, text):
        count['right' if good else 'SBAGLIATO'] += 1
        if not good:
            count[text] += 1
    with tempfile.TemporaryDirectory() as folder:
        chip, out = os.path.join(folder, 'c.fnx'), os.path.join(folder, 'a')
        with open(chip, 'w', encoding='utf-8') as h:
            h.write(P.circuito_grande(random.Random(7), 6).testo())

        def run(*a):
            before, sys.argv, said = sys.argv, ['compila4.py', chip, '--uscita', out, '--F', '3', '--toro', '3x2', '--semi', '1', *map(str, a)], io.StringIO()
            try:
                with contextlib.redirect_stdout(said), contextlib.redirect_stderr(said):
                    C.main()
                with open(out + '.batches.json', encoding='utf-8') as h:
                    return json.load(h)
            except SystemExit as e:
                return e.code
            finally:
                sys.argv = before
        x = run()
        look((x['exchange'], x['row_cost'], x['batches_per_pair']) == (0, '0', 2), f'default values: {x}')
        x = run('--exchange', 50, '--batches', 4, '--row-cost', '1.17')
        look((x['exchange'], x['row_cost'], x['batches_per_pair']) == (50, '117/100', 4) and x['period'] > x['vcpl'], f'values given: {x}')
        look(isinstance(run('--exchange', 0, '--batches', 7), dict), '--batches 7')
        x = run('--exchange', 1000000, '--row-cost', '1.753731343')
        look(isinstance(x, dict) and x['row_cost'] == '1753731343/1000000000' and isinstance(run('--row-cost', 1000), dict), 'the highest values')
        for a in (('--exchange', -1), ('--exchange', 1000001), ('--batches', 0), ('--batches', 8), ('--row-cost', -1), ('--row-cost', 1001), ('--row-cost', '1.7537313432835822'), ('--row-cost', '0.0000000005'), ('--row-cost', '0.0000000001')):
            x = run(*a)
            look(isinstance(x, str) and x.startswith('NON COMPILATO: parametri') and not os.path.exists(out + '.batches.json'), f'{a}: {x}')
        look(run('--help') == 0, '--help')
        look(C.Opzioni(2, 1, 1, row_cost='1.17').row_cost == Fraction(117, 100), 'a cost as text')
        for a in (('--row-cost', '1/0'), ('--row-cost', 'x'), ('--row-cost', '1e99999999'), ('--row-cost', '1E3'), ('--exchange', '1.5')):
            x = run(*a)
            look(x == 2, f'{a}: {x}')
    return count


def masks(s):
    """the mask for the synthesis: `controlla_misure` of the loader accepts a core built with it, and refuses one without a memory that is used."""
    f, F, o, kw, r = options(s)
    o.N, count = r.choice([n for n in (2, 3, 4, 8) if n <= o.NX * o.NY] or [1]), collections.Counter()
    x = compiled(f, F, o, kw)
    text = io.StringIO()
    before, sys.argv = sys.argv, ['memory_mask.py', '--torus', f'{o.NX}x{o.NY}', '--every', str(o.N)]
    try:
        with contextlib.redirect_stdout(text):
            memory_mask.main()
    finally:
        sys.argv = before
    bits = int(text.getvalue().strip().removeprefix("2048'h"), 16)
    if isinstance(x, str) or not x[0]['memorie']:
        return count
    doc, prog, _info = x
    for p in range(F):
        c4 = carica4
        v = c4.Caricatore.__new__(c4.Caricatore)
        v.picco = {}
        v.lim, v.istr, v.p = dict(c4.LIMITI), {}, types.SimpleNamespace(L=o.L, NX=o.NX, NY=o.NY, W=doc['W'])
        v.usa_mem = {c for (q, c), i in P.sequenza(prog).items() if q == p and any(n in ('LLD', 'LST') for _t, n, _v in i)}
        v.usa_mem |= {m['core'] for m in doc['memorie'].values() if m['fpga'] == p}
        sizes = {c4.M_MISURE: (o.L, 8, o.NX, 8, o.NY, 8, doc['W'], 16, 256, 16), c4.M_MISURE2: (8, 8, 64, 8, 256, 16, 512, 16, 1024, 16),
                 c4.M_MISURE3: (4096, 16, 4096, 16, 4096, 16, 1, 8, 1, 8)}

        def built(having):
            def read(a):
                for reg, fields in sizes.items():
                    if a == c4.a_macchina(c4.Z_REG, reg):
                        out, at = 0, 0
                        for value, width in zip(fields[::2], fields[1::2]):
                            out, at = out | value << at, at + width
                        return out
                c = next(c for c in range(o.NX * o.NY) if a == c4.a_core(c, c4.SP_CTL, c4.CTL_MEM))
                return doc['W'] if having >> c & 1 else 0
            try:
                v.controlla_misure(read)
                return True
            except c4.NonAdatto as e:
                if 'non ha la memoria' not in str(e):
                    raise
                return False
        if not built(bits) or (v.usa_mem and built(bits & ~(1 << min(v.usa_mem)))):
            count['SBAGLIATO'] += 1
            count[f'seed {s}: mask {bits:x}, memories used in {sorted(v.usa_mem)}'] += 1
        count['FPGAs with memories, accepted'] += bool(v.usa_mem)
    count['cores with a memory: 1 out of N'] += bits.bit_count() == o.NX * o.NY // o.N
    return count


# ---- L8: the check ----

def _swap(v, i, j):
    v[i], v[j] = v[j], v[i]


def damages(x, r, F):
    """name -> function that damages a copy of the batches, where possible."""
    lotti = x['lotti']
    b = r.choice(lotti)
    w = r.choice(b['voci'])
    other = r.choice(lotti)
    o = str(b['da'])
    pairs = [(c, d) for c, d in itertools.combinations(lotti, 2) if (c['da'], c['a']) == (d['da'], d['a'])]

    def split():
        n = len(b['voci']) // 2
        lotti.insert(lotti.index(b) + 1, dict(b, voci=b['voci'][n:]))
        del b['voci'][n:]
    out = {
        'type': lambda: b.update(tipo='uscita'), 'from': lambda: b.update(da=F), 'to itself': lambda: b.update(a=b['da']), 'to nobody': lambda: b.update(a=-1),
        'from nobody': lambda: b.update(da=-1), 'to an FPGA that is not there': lambda: b.update(a=F),
        'no words': lambda: b['voci'].clear(), 'a batch more, without words': lambda: lotti.append(dict(b, voci=[])), 'word twice': lambda: b['voci'].append(w), 'word missing': lambda: b['voci'].remove(w),
        'batch missing': lambda: lotti.remove(b), 'slot': lambda: w.update(casella=w['casella'] + 1000), 'state': lambda: w.update(stato=[w['stato'][0], w['stato'][1] + 1]),
        'register': lambda: w.update(stato=['nobody', 0]), 'place': lambda: w.update(posti=[[w['posti'][0][0], w['posti'][0][1] + 1], *w['posti'][1:]]),
        'one more place': lambda: w.update(posti=[*w['posti'], [0, 0]]), 'no places': lambda: w.update(posti=[]),
        'cut late': lambda: x['cuts'][o].append(x['cuts'][o][-1] + 5), 'cut early': lambda: x['cuts'][o].__setitem__(-1, x['cuts'][o][-1] - 1),
        'cuts missing': lambda: x['cuts'].pop(o), 'cut twice': lambda: x['cuts'][o].append(x['cuts'][o][-1]),
        'exchange': lambda: x.update(exchange=x['exchange'] + 1), 'cost': lambda: x.update(row_cost='77'), 'per pair': lambda: x.update(batches_per_pair=99),
        'vcpl': lambda: x.update(vcpl=x['vcpl'] - 1), 'period': lambda: x.update(period=x['period'] - 1), 'own pace': lambda: x.update(period_own_pace=x['period_own_pace'] - .5),
    }
    if len(w['posti']) > 1:
        out['one place less'] = lambda: w['posti'].pop()
    if len(b['voci']) > 1:
        out['order'] = lambda: b['voci'].reverse()
        out['batch in two'] = split
    if b is not other and b['da'] == other['da']:             # of two senders, the order between them says nothing
        out['batches swapped'] = lambda: _swap(lotti, lotti.index(b), lotti.index(other))
    if b is not other:
        out['word in another batch'] = lambda: (b['voci'].remove(w), other['voci'].append(w))
    if pairs:                                                 # a batch for each group: together they go across a cut
        one, two = r.choice(pairs)
        out['two batches in one'] = lambda: (one['voci'].extend(two['voci']), lotti.remove(two))
    if len(x['cuts'][o]) > 1:
        out['a cut less'] = lambda: x['cuts'][o].pop(0)
    return out


def kinds(which='errors|limits'):
    """the errors written in check_batches.py."""
    import re
    with open(CB.__file__, encoding='utf-8') as h:
        return set(re.findall(rf"(?:{which})\['([^']+)'\]", h.read()))


def check_one(s):
    """the check: nothing on right batches, something on damaged ones, exact limits."""
    f, F, o, kw, r = options(s)
    count = collections.Counter()
    if F == 1:
        return count
    o.exchange, o.sposta = r.randint(1, 200), False
    x = compiled(f, F, o, kw)
    if isinstance(x, str) or not x[2]['batches']['lotti']:
        return count
    doc, prog, info = x
    good = info['batches']

    def look(y, X=o.exchange, most=o.batches_per_pair):
        return CB.check(doc, prog, y, X, most, o.row_cost)

    def wrong(text):
        count['SBAGLIATO'] += 1
        count[f'seed {s}: {text}'] += 1
    if look(good)[0]:
        wrong('errors on right batches')
    for name in damages(copy.deepcopy(good), random.Random(s), F):
        y = copy.deepcopy(good)
        damages(y, random.Random(s), F)[name]()
        if y == good:
            continue
        e = look(y)[0]
        count['damaged batches'] += 1
        count.update(f'came out: {k}' for k in e)
        if not e:
            wrong(f'accepted: {name}')
        if name == 'two batches in one' and 'a batch across a cut, or after the last one' not in e:
            wrong(f'a cut inside a batch is not seen: {e}')
    if not CB.check(dict(doc, vcpl=doc['vcpl'] + 1), prog, good, o.exchange, o.batches_per_pair, o.row_cost)[0]:
        wrong('accepted: another VCPL in the program')
    groups = max(map(len, good['cuts'].values()))
    if groups > 1 and 'wrong cuts' not in look(dict(good, batches_per_pair=groups - 1), most=groups - 1)[0]:
        wrong('accepted: more cuts than batches')
    pairs = collections.Counter((b['da'], b['a']) for b in good['lotti'])
    most, too_many = max(pairs.values()), 'more batches than asked between two FPGAs'
    CB.SHOWN = 99
    try:
        e = look(dict(good, batches_per_pair=most - 1), most=most - 1)[0]
    finally:
        CB.SHOWN = 6
    if dict(e[too_many]) != {k: n for k, n in pairs.items() if n == most}:
        wrong('other pairs with more batches than asked')
    count.update(f'came out: {k}' for k in e)
    facts = info['batches_facts']                             # each limit: exactly there it passes, one below it does not; with X = 0 it only warns
    size = max(math.ceil(len(b['voci']) / 32) for b in good['lotti'])
    way = collections.Counter()
    for b in good['lotti']:
        for k in (('out', b['da']), ('in', b['a'])):
            way[k] += 2 * math.ceil(len(b['voci']) / 32)
    before, CB.ROWS, CB.SHOWN = CB.ROWS, -1, 99
    try:
        if {(k, p): n for k, p, n in look(good)[0]['more than 1,024 rows in one direction']} != way:
            wrong('other rows in a direction')
    finally:
        CB.ROWS, CB.SHOWN = before, 6
    zero = B.content(doc, {q['p']: q['vcpl'] for q in info['scelti'] if q}, {q['p']: q['sends'] for q in info['scelti'] if q},
                     {k: v for q in info['parti'] if q for k, v in C.words_of(q).items()}, 0, o.batches_per_pair, o.row_cost)
    for limit, n, text in (('STEPS', max(facts['steps'].values()), 'steps'), ('QUEUE', max(facts['queue'].values()), 'queue'), ('ROWS', max(way.values()), 'direction'),
                           ('ROWS_PER_BATCH', size, '255')):
        before = getattr(CB, limit)
        try:
            setattr(CB, limit, n)
            if look(good)[0]:
                wrong(f'{limit}: refused at the limit')
            setattr(CB, limit, n - 1)
            e, quiet = look(good)[0], look(zero, 0)
            if not any(text in k for k in e) or quiet[0] or (limit != 'QUEUE' and not any(text in k for k in quiet[1])):
                wrong(f'{limit}: over the limit {e}, with X = 0 {quiet[:2]}')
            count.update(f'came out: {k}' for k in e)
        finally:
            setattr(CB, limit, before)
    if look(zero, 0)[1:2] != ([],) and not any('steps' in k for k in look(zero, 0)[1]):
        wrong('a warning without a reason')
    count['programs'] += 1
    return count


def came_out(count):
    """-> the errors of the check that no damage has brought out."""
    return sorted(k for k in kinds() if not count[f'came out: {k}'])


def every_error(s):
    """`check_one` on a few seeds that together bring out every error of the check."""
    count = collections.Counter()
    for q in (16, 28, 48) if s < 5000 else (5014, 5028, 5016):
        count.update(check_one(q))
    lost = came_out(count)
    count['SBAGLIATO'] += len(lost)
    count[f'seed {s}: never came out: {lost}'] += bool(lost)
    return count


# where the first contents of the memories are put in the program (../fase2/compilatore/program_images.py)
CONTENTS = '        doc = program_images.attach(doc, fr.images, fr.derivati)\n        program_images.check(doc, fr.di, fr.images, fr.letture)\n'
CONTENTS_ON_DISK = '            doc = program_images.attach(doc, images, derivati)\n            program_images.check(doc, di, images, letture)\n'


def put(module, old, new):
    """a fault: one line of the code changed."""
    return P.testo(module, old, new)


FAULTS = [                                                    # (name, rule of the plan, fault, test that must catch it)
    ('with X = 0 a cost per row changes the choice', '2.1', put(C, 'if only_today or not o.exchange:', 'if only_today or not o.exchange and not o.row_cost:'), roads),
    ('with X = 0 the files have other names', '2.1', put(C, """{"-early" if r.get("exchange") else ""}""", """{"-early" if r.get("exchange") else "-today"}"""), disk),
    ('X counts twice', '2.1', put(B, 'return max([Fraction(vcpl), *(e + L + X for', 'return max([Fraction(vcpl), *(e + L + 2 * X for'), program),
    ('the XSENDs weigh as today', '2.2', put(tempi, 'coda = dura + P.exchange * ', 'coda = dura + 0 * '), program),
    ('every node weighs more, not only the XSENDs', '2.2', put(tempi, "P.exchange * i32(z.tipo == 'xinvio' for z in zs)", 'P.exchange'), program),
    ('after a new partition the XSENDs weigh as today', '2.2', put(registri4, 'P, div = T.nodi(W, div2, L, esporta, exchange), div2', 'P, div = T.nodi(W, div2, L, esporta), div2'), program),
    ('when trees are moved the XSENDs weigh as today', '2.4', put(C, "riparti=False, exchange=r['exchange'])", 'riparti=False)'), with_moves),
    ('the exchange is in the VCPL', '2.3', put(tempi, 'int((t + dura).max())', 'int((t + coda).max())'), program),
    ('the period forgets L', '2.3', put(B, 'return max([Fraction(vcpl), *(e + L + X for', 'return max([Fraction(vcpl), *(e + X for'), program),
    ('an FPGA that sends nothing waits for the exchange', '2.3', put(B, 'return max([Fraction(vcpl), *(', 'return max([Fraction(vcpl) + (0 if ends_ else X), *('), program),
    ('the period is that of the first FPGA', '2.3', put(B, "'period': number(max(each.values()))", "'period': number(next(iter(each.values())))"), program),
    ('own pace: an FPGA does not wait for itself', '2.3', put(B, 'arcs = [(p, p, Fraction(v)) for', 'arcs = [(p, p, Fraction(1)) for'), pace),
    ('own pace: the longest wait instead of the mean of the loop', '2.3', put(B, 'return max(min((walks[n][p] - walks[k][p]) / (n - k) for k in range(n)) for p in vcpls)', 'return max(w for *_x, w in arcs)'), pace),
    ('own pace: only the end of the last pair', '2.3', put(B, '    return out\n\n\ndef period', '    return dict.fromkeys(out, free)\n\n\ndef period'), program),
    ('the schedule of today is no longer a candidate', '2.4', put(C, 'for exchange in (0, o.exchange) if o.exchange else (0,):', 'for exchange in (o.exchange,):'), program),
    ('the shortest VCPL wins, not the shortest period', '2.4', put(C, "return r['period'], *ordine(r), r['exchange'] > 0", 'return ordine(r)'), program),
    ('the same period: the schedule that sends early wins', '2.4', put(C, "return r['period'], *ordine(r), r['exchange'] > 0", "return r['period'], *ordine(r), r['exchange'] == 0"), program),
    ('the same period: the VCPL does not count', '2.4', put(C, "return r['period'], *ordine(r), r['exchange'] > 0", "return r['period'], *ordine(r)[1:], r['exchange'] > 0"), program),
    ('trees are moved in the FPGA with the longest VCPL', '2.4', put(C, "key=lambda p: (scelti[p][by], -p)", "key=lambda p: (scelti[p]['vcpl'], -p)"), roads),
    ('trees are kept if the VCPL goes down, not the period', '2.4', put(C, 'if info[by] >= r[by]:', "if info['vcpl'] >= r['vcpl']:"), with_moves),
    ('moving trees looks at the VCPL', '2.4', put(C, 'dict(info, vcpl=info[by], own_vcpl', "dict(info, vcpl=info['vcpl'], own_vcpl"), with_moves),
    ('with trees moved, the road of today is not tried', '2.4', put(C, 'if o.sposta and today_fits(', 'if False and today_fits('), roads),
    ('with trees moved, the road of today always wins', '2.4', put(C, '<= max(new[0][p]', '<= 9 * max(new[0][p]'), roads),
    ('the same period of the two roads: that of today loses', '2.4', put(C, "for p in live) <= max(new", "for p in live) < max(new"), roads),
    ('two candidates in the same file', '2.4', put(C, """{"-early" if r.get("exchange") else ""}""", ''), disk),
    ('the two roads write the same file', '2.4', put(C, """{"-" + by if o.exchange else ""}""", ''), disk),
    ('a word also in a second batch', '2.5', put(B, '            out[i][g].append(x)\n', '            out[i][g].append(x)\n            out[-1][g].append(x)\n'), program),
    ('one batch more than allowed', '2.5', put(B, 'cuts = doc[\'L\'], {p: cut(v, most, cost)', 'cuts = doc[\'L\'], {p: cut(v, most + 1, cost)'), program),
    ('no header row', '2.5', put(B, 'return 1 + -(-words // ROW)', 'return -(-words // ROW)'), program),
    ('a line for every pair', '2.5', put(B, '            free += rows(len(words)) * cost\n            out[g] = free\n', '            out[g] = free + rows(len(words)) * cost\n'), program),
    ('the line is always free', '2.5', put(B, 'free = max(free, Fraction(t))', 'free = Fraction(t)'), cuts),
    ('costs rounded', '2.5', put(C, '        row_cost = Fraction(row_cost)\n', '        row_cost = Fraction(round(row_cost))\n'), command),
    ('the batches of a group in another order', '2.5', put(B, 'return [{g: d[g] for g in sorted(d)} for d in out]', 'return [{g: d[g] for g in sorted(d, reverse=True)} for d in out]'), program),
    ('one group only', '2.5', put(B, 'if len(cycles) < 2 or most == 1:', 'if True:'), cuts),
    ('the first cut that comes, not the lowest end', '2.5', put(B, 'target = min(target, int(end[n]))', 'target = int(end[n])'), cuts),
    ('the same end with more batches', '2.5', put(B, '_b, g, b = min((b, g, b) for', '_b, g, b = min((-b, g, b) for'), cuts),
    ('words in the order of the slots', '2.6', put(B, 'for x in sorted(sends, key=lambda x: x[:2]):', 'for x in sorted(sends, key=lambda x: x[2]):'), program),
    ('in the same cycle, the last core first', '2.6', put(B, 'for x in sorted(sends, key=lambda x: x[:2]):', 'for x in sorted(sends, key=lambda x: (x[0], -x[1])):'), program),
    ('another word in the batches', '2.7', put(C, "return {(part['p'], s): rj for", "return {(part['p'], s): (rj[0], rj[1] + 1) for"), program),
    ('places missing', '2.7', put(B, "places[s['fpga'], s['casella'], g].append([c, r])", "places[s['fpga'], s['casella'], g] = [[c, r]]"), program),
    ('the old file of the batches stays', '2.7', put(C, "'.tolti.txt', '.batches.json')", "'.tolti.txt')"), disk),
    ('the batches are not checked', '2.8', put(C, "    return x, *check_batches.check(doc, prog, x, o.exchange, o.batches_per_pair, o.row_cost)", "    return x, {}, [], {'steps': {}, 'queue': {}}"), stopped),
    ('in memory, errors of the batches do not stop', '2.8', put(C, "        if wrong:\n            errori = dict(errori, batches=wrong)\n", ''), stopped),
    ('on disk, errors of the batches do not stop', '2.8', put(C, "            if e:\n                errori['batches'] = e\n", ''), stopped),
    ('the limits of the v4 core only warn', '2.8', put(CB, '        errors.update(limits)\n', '        warnings = list(limits)\n'), check_one),
    ('the limits stop the program of today too', '2.8', put(CB, '    if X:\n', '    if True:\n'), check_one),
    ('rows counted for one copy', '2.8', put(CB, 'ROWS, COPIES = 8, 512, 4096, 255, 1024, 2', 'ROWS, COPIES = 8, 512, 4096, 255, 1024, 1'), check_one),
    ('steps against the period of one FPGA', '2.8', put(CB, 'if steps > STEPS or steps > period:', 'if steps > STEPS or steps > vcpls.get(o, 1):'), lambda _s: one_fpga_shorter()),
    ('the exchange does not reach the compiler', '2.1', put(C, 'x.exchange, x.batches, x.row_cost)', '0, x.batches, x.row_cost)'), command),
    ('a word in no batch', '2.5', put(B, '    for x in sorted(sends, key=lambda x: x[:2]):', '    for x in sorted(sends, key=lambda x: x[:2])[1:]:'), program),
    ('other limits for --batches', '2.5', put(B, 'MAX_BATCHES = 7 ', 'MAX_BATCHES = 8 '), command),
    ('another default for --batches', '2.5', put(C, "'--batches', type=int, default=2", "'--batches', type=int, default=3"), command),
    ('rows of 16 words', '2.5', put(B, 'ROW = 32 ', 'ROW = 16 '), cuts),
    ('a word at a cut goes in the next batch', '2.5', put(B, 'enumerate(cuts) if x[0] <= t)', 'enumerate(cuts) if x[0] < t or t == cuts[-1])'), program),
    ('with cost 0, batches cut for nothing', '2.5', put(B, '        return cut_long(sends, most)', '        return cycles[-2:]'), cuts),
    ('another distance from the bound', '2.5', put(B, 'cuts[p][-1] - 2 * cost', 'cuts[p][-1]'), program),
    ('the file of the batches is not written', '2.7', put(C, "            json.dump(exchange, h)\n", '            pass\n'), disk),
    ('batches with a deadline', '2.7', put(B, "{'tipo': 'stato', 'da': p,", "{'tipo': 'stato', 'scadenza': 0, 'da': p,"), program),
    ('without words to send there is a batch all the same', '2.7', put(B, "    each = {p: period", "    lotti = lotti or [{'tipo': 'stato', 'da': 0, 'a': 0, 'voci': []}]\n    each = {p: period"), program),
    ('the file of the batches is written before the check', '2.7', put(C, "            if e:\n                errori['batches'] = e\n", "            with open(uscita + '.batches.json', 'w', encoding='utf-8') as h:\n                json.dump(exchange, h)\n            if e:\n                errori['batches'] = e\n"), stopped),
    ('the schedule of today is not looked for where the other fits', '2.4', put(C, "if r['p'] == p and not r.get('exchange')] for p in vive}", "if r['p'] == p] for p in vive}"), awkward),
    ('the second arrangement covers the files of the first', '2.4', put(C, '''{"-again" if r.get("again") else ""}''', ''), awkward),
    ('beyond the limits of the v4 core, the program of today is not tried', '2.8', put(C, 'if only_today or not only_v4(errori) or not today_fits(ris, vive):\n            break\n        detto', 'if True:\n            break\n        detto'), awkward),
    ('the same, on disk', '2.8', put(C, 'if only_today or not only_v4(errori) or not today_fits(ris, vive):\n                break', 'if True:\n                break'), awkward),
    ('the program of today without the first contents of the memories', '2.8', put(C, CONTENTS, '        if not only_today:\n' + CONTENTS.replace('        ', ' ' * 12)), awkward),
    ('the program of today without the first contents of the memories, on disk', '2.8', put(C, CONTENTS_ON_DISK, '            if not only_today:\n' + CONTENTS_ON_DISK.replace(' ' * 12, ' ' * 16)), awkward),
    ('a cost with any number of digits', '2.5', put(C, ' and row_cost.denominator <= 10**9', ''), command),
    ('without --exchange, errors of the batches do not stop', '2.8', put(C, "    return x, *check_batches.check(doc, prog, x, o.exchange, o.batches_per_pair, o.row_cost)", "    e, *more = check_batches.check(doc, prog, x, o.exchange, o.batches_per_pair, o.row_cost)\n    return x, e if o.exchange else {}, *more"), stopped),
    ('an error of the batches gives way to the program of today', '2.8', put(C, " and check_batches.LIMITS.issuperset(errori['batches'])", ''), stopped),
    ('any other error gives way to the program of today', '2.8', put(C, "[*errori] == ['batches'] and", "'batches' in errori and"), stopped),
    ('the program tried instead is not that of today', '2.8', put(C, '    if only_today or not o.exchange:\n', "    if only_today:\n        return road(those, order_by_period, 'vcpl')\n    if not o.exchange:\n"), roads),
    ('a batch of more than 255 rows where two would do', '2.5', put(B, 'for group in (short, every):', 'for group in (every,):'), cuts),
    ('the same, with cost 0', '2.5', put(B, '        return cut_long(sends, most)', '        return cycles[-1:]'), cuts),
    ('with cost 0, more batches than asked', '2.5', put(B, 'if len(out) < most else [before]', 'if True else [before]'), cuts),
    ('no cuts in a program with many cycles', '2.5', put(B, 'if len(cycles) < 2 or most == 1:', 'if len(cycles) < 2 or most == 1 or len(cycles) > 16:'), cuts),
    ('the same, with cost 0 and long batches', '2.5', put(B, 'if len(out) < most else [before]', 'if len(out) < most and len(words) <= 16 else [before]'), cuts),
    ('the cost of a row loses digits', '2.5', put(C, 'exchange, batches_per_pair, row_cost\n\n    def fits', 'exchange, batches_per_pair, row_cost.limit_denominator(1000)\n\n    def fits'), command),
    ('the queues are looked at in one Vcycle', '2.8', put(CB, 'for k in range(3 + TO_FREE_A_PLACE):', 'for k in range(1):'), queues),
    ('the check does not look at the place of a word', '2.8', put(CB, "if w['posti'] != to_do.get(k):", "if not w['posti']:"), every_error),
    ('the check does not look at the order', '2.8', put(CB, 'if when != sorted(when):', 'if False:'), every_error),
    ('the check does not look for missing words', '2.8', put(CB, 'if lost:', 'if False:'), every_error),
    ('the check does not look for words sent twice', '2.8', put(CB, 'if k in done:', 'if False:'), every_error),
    ('the check does not look at which word it is', '2.8', put(CB, "if any(tuple(w['stato']) not in copies", "if any(tuple(w['stato']) in () and copies"), every_error),
    ('the check does not count the batches of a pair', '2.8', put(CB, 'if too_many:', 'if False:'), every_error),
    ('batches of any length pass the check', '2.8', put(CB, 'if math.ceil(len(words) / 32) > ROWS_PER_BATCH:', 'if False:'), every_error),
    ('the check does not look at the periods', '2.8', put(CB, "if content[name] != float(x):", 'if False:'), every_error),
    ('any number of steps passes the check', '2.8', put(CB, 'if steps > STEPS or steps > period:', 'if False:'), every_error),
    ('any queue passes the check', '2.8', put(CB, 'if queue > QUEUE:', 'if False:'), every_error),
    ('the mask of other cores', '7', put(memory_mask, 'return sum(1 << c for', 'return sum(2 << c for'), masks),
    ('the mask upside down', '7', put(memory_mask, 'return sum(1 << c for', 'return ~sum(1 << c for'), masks),
    ('the collection takes 7 words at a time', '2.8', put(CB, 'if lanes < LANES and', 'if lanes < 7 and'), queues),
    ('a place in the queue is free at once', '2.8', put(CB, 'events += [(free + TO_FREE_A_PLACE, False, c)', 'events += [(free, False, c)'), queues),
]
SEEDS = {every_error: 1, awkward: 1, disk: 100, stopped: 6, command: 1, roads: 800, program: 200, cuts: 200, pace: 60, with_moves: 150}


def fault(a):
    """-> (what the test says of the fault, seeds tried)."""
    i, first = a
    name, rule, change, test = FAULTS[i]
    undo, seen, n = change(), None, 0
    try:
        for s in range(first, first + SEEDS.get(test, 60)):
            n += 1
            try:
                c = test(s)
            except Exception as e:                            # noqa: B902  (without the fault the test ends)
                seen = f'it stops: {type(e).__name__}'
            else:
                seen = next((k for k in c if k.startswith('seed')), 'yes') if c['SBAGLIATO'] else None
            if seen:
                break
    finally:
        undo()
    return name, rule, seen, n


TESTS = {
    'programs': (program, 1000, ('run', 'fixes of the registers with early XSENDs', 'programs different from that of today', 'more than one batch for a pair',
                                 'shorter period', 'shorter period, trees moved',
                                 'weights looked at after a round of fixes', 'weights looked at after a partition changed by the fixes')),
    'same': (same_as_today, 200, ('same program',)),
    'cuts': (cuts, 3000, ('more than one group', 'fewer groups than allowed, and cost > 0', 'cuts by pair: compared',
                            'a batch too long: never, by cutting more', 'a batch too long: always', 'a batch too long: cut, with cost 0', '7 groups needed, with cost 0', 'many cycles',
                            'many cycles, with cost 0')),
    'roads': (roads, 3000, ('the road of the period', 'the road of today', 'the same period: the road of today',
                             'X = 0: as today, whatever the periods are')),
    'queues': (queues, 3000, ('more than 8 cores in a cycle', 'a queue still full in the next Vcycle')),
    'pace': (pace, 1500, ('decided by a loop of more FPGAs',)),
    'disk': (disk, 200, ('with --exchange', 'refused both ways, nothing old is left', 'both roads moved trees')),
    'masks': (masks, 100, ('FPGAs with memories, accepted',)),
    'stopped': (stopped, 20, ('stopped', 'the program of today instead')),
    'check': (check_one, 200, ('programs',)),
}


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('which', nargs='?', default='all', choices=[*TESTS, 'command', 'faults', 'all'])
    a.add_argument('--count', type=int)
    a.add_argument('--from', type=int, default=0, dest='first')
    a.add_argument('--processes', type=int, default=4)
    x = a.parse_args()
    tempi.libreria()
    P.veloce.libreria()
    bad = []
    for name, (f, count, needed) in TESTS.items():
        if x.which in (name, 'all'):
            c = P.gira(x.processes, f, x.first, x.count or count, name)
            missing = [k for k in needed if not c[k]] if not x.count else []
            if name == 'check' and not x.count:
                missing += came_out(c)
            print(f'   needed and never happened: {missing}' if missing else '   all that is needed happened')
            bad += [name] * bool(c['SBAGLIATO'] or missing)
    if x.which in ('command', 'all'):
        c = command()
        c += one_fpga_shorter()
        c += awkward()
        c += exact()
        bad += ['one_fpga_shorter'] * (not c['of use'])
        print('command:', dict(+c))
        bad += ['command'] * bool(c['SBAGLIATO'])
    if x.which in ('faults', 'all'):
        t0, lost = time.time(), []
        jobs = [(i, a) for i in range(len(FAULTS)) for a in (x.first, x.first + 5000)]
        for _a, (name, rule, seen, n) in PR.in_processi(fault, jobs, x.processes, lambda a: FAULTS[a[0]][0]):
            print(f'   {"caught" if seen else "MISSED"} {rule} {name}, after {n} seeds from {_a[1]}: {str(seen)[:140]}')
            lost += [name] * (not seen)
        print(f'faults: {len(FAULTS)}, twice each: {time.time() - t0:.0f} s')
        bad += lost
    print('ALL GOOD' if not bad else f'FAILED: {bad}')
    sys.exit(bool(bad))


if __name__ == '__main__':
    main()
