"""The check of the batches (PIANO-lotti-invii.md §2.8), written apart from `batches.py`: it reads the finished instructions, not the schedule.

check(doc, instructions, content, X, most, cost) -> (errors {kind: examples}, warnings, facts). `content`: what goes in NOME.batches.json.
The limits of the v4 core (rows, steps, queues) are errors only with X > 0: a program of today, compiled with X = 0, does not have them.
"""
import collections
import itertools
import math
from fractions import Fraction

import percorsi  # noqa: F401
import isa as ISA

LANES, QUEUE, STEPS, ROWS_PER_BATCH, ROWS, COPIES = 8, 512, 4096, 255, 1024, 2      # the v4 core: PROGETTO-core-v4.md §2.1 and §2.3
TO_FREE_A_PLACE = 5                                           # cycles from a step of the collection to the free place in the queue
SHOWN = 6


def _read(doc, instructions):
    """-> ({FPGA: {slot: (cycle, core)}}, {FPGA: VCPL}): the cycle when the last effect of its instructions is there, 1 if it has none."""
    table, NX, NY, L = ISA.leggi_tabella(), doc['NX'], doc['NY'], doc['L']
    emitted, vcpls = {p: {} for p in range(doc['F'])}, {c['fpga']: 1 for c in doc['core']}
    of = {k: (i.cod_basso, (1 << i.cod_alto - i.cod_basso + 1) - 1, i.cod_val) for k, i in table.items() if k in ('NOP', 'SEND', 'XSEND')}
    for (p, c), words in instructions.items():
        t, last = 0, 1
        for w in words:
            kind = next((k for k, (low, mask, code) in of.items() if w >> low & mask == code), None)      # decoding them all takes ten times as long
            if kind == 'NOP':
                t += ISA.decodifica(table, w)[1]['n']
                continue
            last = max(last, t + L)
            if kind == 'XSEND':
                emitted[p][ISA.decodifica(table, w)[1]['slot']] = t, c
            elif kind == 'SEND':
                d = ISA.decodifica(table, w)[1]['core']
                last = max(last, t + L + (d % NX - c % NX) % NX + (d // NX - c // NX) % NY + 1)
            t += 1
        vcpls[p] = max(vcpls.get(p, 1), last)
    return emitted, vcpls


def collection(emitted, batches, period):
    """the steps that bring the words from the queues of the cores to the rows of the batches. -> (steps, most values in one queue).
    emitted: {slot: (cycle, core)}. batches: the slots of each one, in order."""
    uses = collections.defaultdict(collections.deque)
    for i, slots in enumerate(batches):
        for n, s in enumerate(slots):
            uses[s].append((i, n // 32))
    queues = collections.defaultdict(collections.deque)
    for s, (t, c) in sorted(emitted.items(), key=lambda x: x[1]):
        if uses[s]:
            queues[c].append((t, uses[s]))
    entered = [(t, c) for c, q in queues.items() for t, _u in q]
    steps, now, ready = [], -1, 0                             # (cycle of its last XSEND, [cores that get a free place])
    while queues:
        heads = sorted((q[0][0], c) for c, q in queues.items())
        now = max(now + 1, heads[0][0])
        row, lanes, freed = queues[heads[0][1]][0][1][0], 0, []
        for t, c in heads:
            if lanes < LANES and t <= now and row in queues[c][0][1]:
                lanes += 1
                ready = max(ready, t)
                queues[c][0][1].remove(row)
                if not queues[c][0][1]:
                    queues[c].popleft()
                    freed.append(c)
                    if not queues[c]:
                        del queues[c]
        steps.append((ready, freed))
    events, free, late = [(t, 1, c) for t, c in entered], -1, None
    for k in range(10000 if steps else 0):                    # one Vcycle after the other, until the delay of the last step repeats
        events += [(t + k * period, 1, c) for t, c in entered] if k else []
        for r, freed in steps:
            free = max(free + 1, r + k * period)
            events += [(free + TO_FREE_A_PLACE, 0, c) for c in freed]
        if late == free - k * period or k and free - k * period < period + steps[0][0]:
            break
        late = free - k * period
    inside, most = collections.Counter(), 0
    for _t, enters, c in sorted(events):
        inside[c] += 1 if enters else -1
        most = max(most, inside[c])
    return len(steps), most


def _own_pace(vcpls, arcs):
    """the highest mean over every loop of FPGAs, all of them one by one."""
    best = Fraction(max(vcpls.values()))
    for n in range(2, len(vcpls) + 1):
        for some in itertools.combinations(sorted(vcpls), n):
            for rest in itertools.permutations(some[1:]):
                loop = (some[0], *rest)
                w = [arcs.get(x) for x in zip(loop, loop[1:] + loop[:1])]
                if None not in w and sum(w) > best * n:
                    best = sum(w) / Fraction(n)
    return best


def check(doc, instructions, content, X, most, cost):
    errors, limits, facts = collections.defaultdict(list), collections.defaultdict(list), {'steps': {}, 'queue': {}}
    (emitted, vcpls), F, L = _read(doc, instructions), doc['F'], doc['L']
    if (content['exchange'], content['row_cost'], content['batches_per_pair']) != (X, str(cost), most):
        errors['other options than those asked'].append((content['exchange'], content['row_cost'], content['batches_per_pair']))
    to_do = {}                                                # (FPGA, slot, receiving FPGA) -> places
    for s in doc['scambi']:
        for g, c, r in s['destinazioni']:
            to_do.setdefault((s['fpga'], s['casella'], g), []).append([c, r])
    copies = collections.defaultdict(set)                     # place -> the words of state it is a copy of
    for n, v in doc['registri'].items():
        for copy in v['copie']:
            for j, place in enumerate(copy):
                copies[tuple(place)].add((n, j))
    done, pairs = set(), collections.Counter()
    line, line_group, ends, group_words = dict.fromkeys(range(F), Fraction(0)), dict.fromkeys(range(F), -1), {}, collections.defaultdict(int)
    order = {}
    for i, b in enumerate(content['lotti']):
        o, g, words = b['da'], b['a'], b['voci']
        if b['tipo'] != 'stato' or not 0 <= o < F or not 0 <= g < F or o == g or not words:
            errors['a batch of the wrong type, without words, or between the wrong FPGAs'].append(i)
            continue
        pairs[o, g] += 1
        when = []
        for w in words:
            k = o, w['casella'], g
            if k in done:
                errors['a word twice for the same FPGA'].append(k)
            done.add(k)
            if sorted(w['posti']) != sorted(to_do.get(k, [])) or not w['posti']:
                errors['places different from the exchanges of the program'].append((k, w['posti'][:2]))
            if any(tuple(w['stato']) not in copies[g, c, r] for c, r in w['posti']):
                errors['a word that is not the one of its places'].append((k, w['stato']))
            if w['casella'] in emitted[o]:
                when.append(emitted[o][w['casella']])
            else:
                errors['a word that no XSEND emits'].append(k)
        if when != sorted(when):
            errors['words not in order of emission'].append(i)
        cuts = content['cuts'].get(str(o), [])
        if not when or max(when)[0] > max(cuts, default=-1):
            errors['a word emitted after the last cut'].append(i)
            continue
        n = sum(t < min(when)[0] for t in cuts)
        if max(when)[0] > cuts[n]:
            errors['a batch across a cut'].append(i)
        if (n, g) <= order.get(o, (-1, -1)):
            errors['batches not in the order of the line'].append(i)
        order[o] = n, g
        if n != line_group[o]:                                # a group starts when the line is free and all its words are emitted
            line[o], line_group[o] = max(line[o], Fraction(cuts[n])), n
        line[o] += (1 + math.ceil(len(words) / 32)) * cost
        ends[o, g] = line[o]
        if math.ceil(len(words) / 32) > ROWS_PER_BATCH:
            limits['a batch of more than 255 rows'].append((i, len(words)))
        group_words['out', o] += COPIES * math.ceil(len(words) / 32)
        group_words['in', g] += COPIES * math.ceil(len(words) / 32)
    if set(to_do) - done:
        errors['words that no batch carries'].append(sorted(set(to_do) - done)[:SHOWN])
    if any(n > most for n in pairs.values()):
        errors['more batches than asked between two FPGAs'].append(max(pairs.items(), key=lambda x: x[1]))
    for o in range(F):                                        # the cuts are cycles in order, and the last one is the last word that travels
        cuts = content['cuts'].get(str(o), [])
        last = max((t for s, (t, _c) in emitted[o].items() if any((o, s, g) in done for g in range(F))), default=None)
        if cuts != sorted(set(cuts)) or (cuts[-1] if cuts else None) != last or len(cuts) > most:
            errors['wrong cuts'].append((o, cuts))
    period = max([Fraction(max(vcpls.values(), default=1)), *(e + L + X for e in ends.values())])
    pace = _own_pace(vcpls, {k: e + L + X for k, e in ends.items()}) if vcpls else Fraction(1)
    for name, x in (('vcpl', max(vcpls.values(), default=1)), ('period', period), ('period_own_pace', pace)):
        if content[name] != (int(x) if x == int(x) else float(x)):
            errors['a period different from that of the instructions'].append((name, content[name], float(x)))
    facts['period'], facts['period_own_pace'] = period, pace
    if doc['vcpl'] != content['vcpl']:
        errors['a period different from that of the instructions'].append(('vcpl of the program', doc['vcpl']))
    if not errors:
        for o in range(F):
            mine = [[w['casella'] for w in b['voci']] for b in content['lotti'] if b['da'] == o]
            steps, queue = collection(emitted[o], mine, math.ceil(period))
            facts['steps'][o], facts['queue'][o] = steps, queue
            if steps > STEPS or steps > period:               # of the machine: a single FPGA may have a shorter one
                limits['too many steps of collection'].append((o, steps))
            if queue > QUEUE:
                limits['too many values in the queue of a core'].append((o, queue))
    for (way, p), n in group_words.items():
        if n > ROWS:
            limits['more than 1,024 rows in one direction'].append((way, p, n))
    warnings = []
    if X:
        errors.update(limits)
    else:
        warnings = [f'batches, on the v4 core: {k}: {v[:SHOWN]}' for k, v in limits.items()]
    return {k: v[:SHOWN] for k, v in errors.items()}, warnings, facts
