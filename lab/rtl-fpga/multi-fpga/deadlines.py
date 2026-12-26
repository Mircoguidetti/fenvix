"""The deadline of every word that goes from one FPGA to another (docs/rtl-fpga/multi-fpga/PIANO.md §3.4).

A word may arrive as late as the work behind it allows, in every FPGA that reads it, and it cannot arrive before the work that makes it is done and the
exchange has carried it. When a word is made from words of other FPGAs, or part of the work behind it ends in a word for another FPGA, these limits depend on
the limits of those words: they are found together, moving them until none has to move. Any deadline between the two, at the same part of the way for all the
words, respects the dependencies. How many instructions a core can issue is seen by the schedule that follows: some parts of the way are tried.
"""
LEVELS = 7                                                  # batches between two FPGAs (compilatore-v4/batches.py), one for each deadline


def latest(behinds, cycles, rounds=1000):
    """-> ({word: latest deadline}, can the dependencies end in `cycles`?). `behinds`: a `multi_graph.Behind` for each FPGA. Where the answer is no, a word
    that should have arrived before cycle 0 has 0, and the schedule will be longer"""
    out, fits = {w: max(0, cycles - 1) for b in behinds for _i, w in b.arriving}, True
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


def earliest(behinds, cycles, late):
    """-> {word: the deadline that its sender can respect when it does nothing before it that is not needed}; never after `late`"""
    out = dict.fromkeys(late, 0)
    while True:
        new = dict(out)
        for b in behinds:
            for w, v in b.before(out).items():
                new[w] = min(late[w], max(new[w], v - cycles))
        if new == out:
            return out
        out = new


def shortest(behinds, low, high):
    """the shortest Vcycle, from `low` on, that the dependencies allow with the exchange inside; `high` when none below it does"""
    while low < high:
        half = (low + high) // 2
        if latest(behinds, half)[1]:
            high = half
        else:
            low = half + 1
    return high


def between(early, late, owner, part, count=LEVELS):
    """{word: deadline}, at most `count` values for the words of each FPGA (`owner`: {word: FPGA that sends it}), all of them as near as possible to `part` of
    the way from `early` to `late`. If so few values cannot be between the two for all the words, some are before `early`, never after `late`"""
    out = {}
    for p in sorted(set(owner[w] for w in late)):
        words = [w for w in late if owner[w] == p]

        def limits(far):
            """`far` up to 1: this part of the way before and after; from 1 to 2: anywhere, and down to 0"""
            down, up = max(0, part - far), min(1, part + far)
            for w in words:
                way = late[w] - early[w]
                yield (early[w] + int(down * way) if far <= 1 else int((2 - far) * early[w])), early[w] + int(up * way)
        good, bad = 2 if len(points(limits(0))) > count else 0, 0
        while good - bad > 1 / 1024:
            half = (good + bad) / 2
            if len(points(limits(half))) <= count:
                good = half
            else:
                bad = half
        limited = list(limits(good))
        some = points(limited)
        out.update((w, next(x for x in some if x >= low)) for w, (low, _high) in zip(words, limited))
    return out


def points(limits):
    """the fewest values such that there is one in each (low, high)"""
    out = []
    for low, high in sorted(limits, key=lambda x: x[1]):
        if not out or low > out[-1]:
            out.append(high)
    return out
