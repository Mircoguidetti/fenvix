"""The deadline of every word that goes from one FPGA to another (docs/rtl-fpga/multi-fpga/PIANO.md §3.4).

A word may arrive as late as the work behind it allows, in every FPGA that reads it. When part of that work ends in a word for another FPGA, its
exchange counts too, less the deadline of that word: so the deadlines are found together, from the latest ones down, until none has to move.
The answer looks only at the dependencies; how many instructions a core can issue is seen by the schedule that follows, and the shortest one is kept.
"""
import collections

LEVELS = 7                                                  # batches between two FPGAs (compilatore-v4/batches.py), one for each deadline


def latest(behinds, cycles, share=1, caps=None, rounds=1000):
    """-> ({word: latest deadline}, all of them at most `share` of the Vcycle, or `caps` {word: cycle}; can the dependencies end in `cycles`?). `behinds`: a
    `multi_graph.Behind` for each FPGA. Where the answer is no, a word that should have arrived before cycle 0 has 0, and the schedule will be longer"""
    top = max(0, min(cycles - 1, int(cycles * share)))
    out, fits = {w: top if caps is None else max(0, min(cycles - 1, caps[w])) for b in behinds for _i, w in b.arriving}, True
    for _ in range(rounds):
        new = dict(out)
        for b in behinds:
            behind, rest = b(out)
            fits = fits and rest <= cycles
            for w, v in behind.items():
                fits = fits and v <= cycles
                new[w] = min(new[w], max(0, cycles - v))
        if new == out:
            return out, fits
        out = new
    return out, False


def shortest(behinds, low, high):
    """the shortest Vcycle, from `low` on, that the dependencies allow with the exchange inside; `high` when none below it does"""
    while low < high:
        half = (low + high) // 2
        if latest(behinds, half)[1]:
            high = half
        else:
            low = half + 1
    return high


def levels(deadline, count=LEVELS):
    """rounded down to at most `count` values, 0 among them"""
    top = max(deadline.values(), default=0)
    if not top or count < 2:
        return dict.fromkeys(deadline, 0)
    steps = sorted({top * i // (count - 1) for i in range(count)})
    return {w: max(s for s in steps if s <= d) for w, d in deadline.items()}


def grouped(deadline, owner, count=LEVELS):
    """rounded down to at most `count` values for the words of each FPGA (`owner`: {word: FPGA that sends it}): the two values that cost least to join
    become one, again and again; 0 needs no place of its own"""
    words = collections.defaultdict(lambda: collections.defaultdict(list))
    for w, d in deadline.items():
        words[owner[w]][d].append(w)
    out = {}
    for of in words.values():
        while len(of) > max(count, 1):
            values = sorted(of)
            low, high = min(zip(values, values[1:]), key=lambda x: ((x[1] - x[0]) * len(of[x[1]]), x))
            of[low] += of.pop(high)
        out.update((w, d) for d, some in of.items() for w in some)
    return out
