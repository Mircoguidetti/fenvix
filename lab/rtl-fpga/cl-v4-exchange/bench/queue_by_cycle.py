"""The most values in the queue of a core, cycle by cycle, without the tables of the loader and without its sums."""
import collections
import itertools
import math


def fullest(sent, uses, vcpl, CN, DT):
    """sent: {core: [(cycle, slot)]}, its XSENDs. uses: {slot: [(batch, row)]}, where each value goes, in order. -> the most values in one queue.
    At every cycle each core puts its XSEND in its queue; the collection, one step per cycle, takes the row that the oldest head needs, and with it the heads
    that go in the same row, at most CN; the place is free 4 + DT cycles after the step. The steps are those of the first Vcycle on its own, in that order at
    every Vcycle: a step waits for the values that it takes and for those of the steps before. Eight Vcycles, one right after the other: the steps end within
    one, so nothing is behind by more than one. When the steps are more than the cycles of a Vcycle the collection never keeps up and the queue grows without
    end: math.inf"""
    heads = {c: sorted((t, slot, list(uses[slot])) for t, slot in x) for c, x in sent.items()}
    steps, t = [], -1
    while any(heads.values()):
        t += 1
        ready = sorted((x[0][0], c) for c, x in heads.items() if x and x[0][0] <= t)
        if not ready:
            continue
        row, taken = heads[ready[0][1]][0][2][0], []
        for when, c in ready:
            if len(taken) < CN and row in heads[c][0][2]:
                heads[c][0][2].remove(row)
                taken.append((c, when, not heads[c][0][2]))
                if not heads[c][0][2]:
                    heads[c].pop(0)
        steps.append((max(when for _c, when, _last in taken), [c for c, _when, last in taken if last]))
    if len(steps) > vcpl:
        return math.inf
    ready = list(itertools.accumulate((when for when, _c in steps), max))
    inside, at, k, worst, free, puts = collections.Counter(), 0, 0, 0, collections.defaultdict(list), collections.defaultdict(list)
    for c, x in sent.items():
        for t, _slot in x:
            puts[t].append(c)
    for now in range(8 * vcpl if steps else 0):
        if at == len(steps):
            at, k = 0, k + 1
        if ready[at] + k * vcpl <= now:
            free[now + 4 + DT] += steps[at][1]
            at += 1
        for c in free.pop(now, ()):
            inside[c] -= 1
        for c in puts.get(now % vcpl, ()):
            inside[c] += 1
            worst = max(worst, inside[c])
    return worst
