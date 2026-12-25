"""Batches (docs/rtl-fpga/compilatore-v4/PIANO-lotti-invii.md §2): in which groups the words for the other FPGAs travel, in which order, and how long
a Vcycle lasts once the exchange is counted.

The line of an FPGA is one: the batches of all its pairs go through it one after the other. A batch takes one header row plus one row every
32 words, `cost` cycles each. All the pairs are cut at the same cycles, so a group is what is emitted between two cuts, and its batches leave in the
order of the receiving FPGA once its last XSEND is emitted. Costs are exact fractions: with floating point, ties would depend on rounding.

  sends      of one FPGA: [(cycle, core, slot, (receiving FPGAs))]
  cuts       last cycle of each group; the last one is the last XSEND
"""
import collections
from fractions import Fraction

import numpy as np

ROW = 32                                                      # words of 16 bits in a row of 64 bytes
MAX_ROWS = 255                                                # of a batch, on the v4 core
MAX_BATCHES = 7                                               # per pair: 7 x 7 state batches, 9 for the stop and 1 of outputs fit in 64
FAR = 1 << 60


def rows(words):
    return 1 + -(-words // ROW)


def receivers(fpgas):
    """fpgas: `fronte.Fpga` or None, in order. -> {FPGA: {slot: (FPGAs that receive it)}}."""
    slot = {rj: (q.p, q.esporta[x]) for q in fpgas if q for s in q.W.stato.values() for rj, x in (((s['nome'], j), x) for j, x in enumerate(s['parole']))
            if x in q.esporta}
    out = {q.p: {s: [] for s in q.esporta.values()} for q in fpgas if q}
    for q in fpgas:
        for rj in q.arrivi.values() if q else ():
            o, s = slot[rj]
            out[o][s].append(q.p)
    return {p: {s: tuple(v) for s, v in d.items()} for p, d in out.items()}


def cut_long(sends, most):
    """the cuts when rows cost nothing: only where a batch would go beyond MAX_ROWS rows, as late as possible, and none if `most`
    groups are not enough. The fewest groups, not always the fewest batches: a pair that would fit in one may be cut too.
    A cycle alone never goes beyond: it has a word for each core at most."""
    words = collections.defaultdict(collections.Counter)
    for t, _c, _s, to in sends:
        words[t].update(to)
    out, group = [], collections.Counter()
    for t in sorted(words):
        group += words[t]
        if any(n > ROW * MAX_ROWS for n in group.values()):   # this cycle opens another group
            out, group = [*out, before], words[t]
        before = t
    return [*out, before] if len(out) < most else [before]


def cut(sends, most, cost):
    """the cuts, at most most - 1 of them besides the last XSEND, with the lowest end; among those the ones with fewer batches (`cut_long` with cost 0). A batch
    of more than MAX_ROWS rows only where `most` batches are not enough to do without. [] without sends."""
    cycles = sorted({t for t, *_x in sends})
    if len(cycles) < 2 or most == 1:
        return cycles[-1:]
    if not cost:                                              # the tables below would grow with the square of the cycles, for nothing
        return cut_long(sends, most)
    n, at = len(cycles), {t: i for i, t in enumerate(cycles)}
    words = collections.defaultdict(lambda: np.zeros(n + 1, dtype=np.int64))
    for t, _c, _s, to in sends:
        for g in to:
            words[g][at[t] + 1] += 1
    # everything below in units of 1 / cost.denominator cycles; [a, b] is the group of the cycles from number a to number b - 1
    size, count = np.zeros((n + 1, n + 1), dtype=np.int64), np.zeros((n + 1, n + 1), dtype=np.int64)
    every = np.triu(np.ones((n + 1, n + 1), dtype=bool), 1)
    short = every.copy()
    for w in words.values():
        total = np.cumsum(w)
        here = total[None, :] - total[:, None]
        size += np.where(here > 0, 1 + (here + ROW - 1) // ROW, 0)
        count += here > 0
        short &= here <= ROW * MAX_ROWS
    size *= cost.numerator
    last = np.array([0, *cycles], dtype=np.int64) * cost.denominator

    # 1. the lowest end, with any number of batches
    for group in (short, every):
        end, target = np.where(np.arange(n + 1) == 0, 0, FAR), FAR
        for _g in range(most):
            end = np.where(group, np.maximum(end[:, None], last[None, :]) + size, FAR).min(axis=0)
            target = min(target, int(end[n]))
        if target < FAR:
            break
    # 2. how late a group may start when at most g more groups follow, to still end there
    late = [np.where(np.arange(n + 1) == n, target, -FAR)]
    for _g in range(most):
        s = late[-1][None, :] - size
        late.append(np.maximum(late[-1], np.where(group & (s >= last[None, :]), s, -FAR).max(axis=1)))
    # 3. the lowest end for every number of batches, keeping only what can still end there
    layer, layers = {0: np.where(np.arange(n + 1) == 0, 0, FAR)}, []
    for g in range(1, most + 1):
        new = {}
        for before in sorted(layer):
            start = np.nonzero(layer[before] <= late[most - g + 1])[0]
            if not len(start):
                continue
            ends = np.where(group[start], np.maximum(layer[before][start][:, None], last[None, :]) + size[start], FAR)
            for more in np.unique(count[start][group[start]]).tolist():
                e = np.where(count[start] == more, ends, FAR)
                a = e.argmin(axis=0)
                e = e[a, np.arange(n + 1)]
                old = new.setdefault(before + more, (np.full(n + 1, FAR), np.zeros(n + 1, dtype=np.int64), np.zeros(n + 1, dtype=np.int64)))
                better = e < old[0]
                old[0][better], old[1][better], old[2][better] = e[better], start[a[better]], before
        layers.append(new)
        layer = {b: v[0] for b, v in new.items()}
    _b, g, b = min((b, g, b) for g, new in enumerate(layers) for b, v in new.items() if v[0][n] <= target)
    out, x = [], n
    while x:
        out.append(cycles[x - 1])
        _end, start, before = layers[g][b]
        x, b, g = int(start[x]), int(before[x]), g - 1
    return out[::-1]


def groups(sends, cuts):
    """-> [{receiving FPGA: its words of this group, in order of emission}], one per cut."""
    out = [collections.defaultdict(list) for _ in cuts]
    for x in sorted(sends, key=lambda x: x[:2]):
        i = next(i for i, t in enumerate(cuts) if x[0] <= t)
        for g in x[3]:
            out[i][g].append(x)
    return [{g: d[g] for g in sorted(d)} for d in out]


def ends(sends, cuts, cost):
    """-> {receiving FPGA: when its last batch has left}. The largest is when the line is free."""
    out, free = {}, Fraction(0)
    for t, group in zip(cuts, groups(sends, cuts)):
        free = max(free, Fraction(t))
        for g, words in group.items():
            free += rows(len(words)) * cost
            out[g] = free
    return out


def period(vcpl, ends_, L, X):
    """of one FPGA, when all the FPGAs start together."""
    return max([Fraction(vcpl), *(e + L + X for e in ends_.values())])


def own_pace(vcpls, all_ends, L, X):
    """when each FPGA restarts as soon as it has its batches: the highest mean over the loops of FPGAs that wait for each other (Karp).
    vcpls: {FPGA: VCPL}. all_ends: {FPGA: `ends`}."""
    arcs = [(p, p, Fraction(v)) for p, v in vcpls.items()] + [(o, g, e + L + X) for o, d in all_ends.items() for g, e in d.items()]
    walks, n = [dict.fromkeys(vcpls, Fraction(0))], len(vcpls)
    for _k in range(n):                                       # the heaviest walk of k arcs that ends in each FPGA
        walks.append({p: max(walks[-1][a] + w for a, b, w in arcs if b == p) for p in vcpls})
    return max(min((walks[n][p] - walks[k][p]) / (n - k) for k in range(n)) for p in vcpls)


def number(x):
    """for the file: a whole number when it is one."""
    return int(x) if x == int(x) else float(x)


def content(doc, vcpls, sends, words, X, most, cost):
    """what goes in NOME.batches.json. sends: {FPGA: sends}. words: {(FPGA, slot): [register, word]}."""
    L, cuts = doc['L'], {p: cut(v, most, cost) for p, v in sends.items()}
    places = collections.defaultdict(list)
    for s in doc['scambi']:
        for g, c, r in s['destinazioni']:
            places[s['fpga'], s['casella'], g].append([c, r])
    e = {p: ends(v, cuts[p], cost) for p, v in sends.items()}
    lotti = [{'tipo': 'stato', 'da': p, 'a': g, 'voci': [{'casella': s, 'stato': list(words[p, s]), 'posti': places[p, s, g]} for _t, _c, s, _to in v]}
             for p in sends for group in groups(sends[p], cuts[p]) for g, v in group.items()]
    each = {p: period(vcpls[p], e[p], L, X) for p in vcpls}
    # no cut can end before the last XSEND plus one row of header and one of words
    distance = {p: max(d.values()) - cuts[p][-1] - 2 * cost for p, d in e.items() if d}
    return {'exchange': X, 'row_cost': str(cost), 'batches_per_pair': most, 'vcpl': max(vcpls.values()), 'period': number(max(each.values())),
            'period_own_pace': number(own_pace(vcpls, e, L, X)), 'period_per_fpga': {str(p): number(v) for p, v in each.items()},
            'cuts': {str(p): v for p, v in cuts.items() if v}, 'cycles_above_the_bound': {str(p): number(v) for p, v in distance.items()}, 'lotti': lotti}
