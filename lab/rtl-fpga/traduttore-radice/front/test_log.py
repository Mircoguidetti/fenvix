"""The writes of an array (execute.Log) against plain lists. The logs that come from the same one share their pieces, and each one has to go on as if it was alone: random ones are made longer, cut, put together, left and taken again, and what they
say of an address is compared with what one finds going through all the writes.

  python3 test_log.py [SECONDS] [SEED]"""
import os
import random
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from execute import NOTHING, Write  # noqa: E402
from graph import Graph  # noqa: E402


def main(seconds=20, seed=1):
    r, end, made, asked = random.Random(seed), time.time() + seconds, 0, 0
    while time.time() < end:
        g = Graph(); one = g.const(1, 1); moving = [g.make("ref", 6, (), (k, 0)) for k in range(3)]; moving += [g.op("add", 6, [g.op("shl", 6, [x, g.const(2, 3)]), g.const(k, 6)]) for x in moving for k in range(4)]; most = r.choice((8, 40, 64))
        def write(): return Write(one, r.choice(moving) if r.random() < 0.05 else g.const(r.randrange(most), 6), 0, one, 0)   # noqa: B023
        logs, keys = [(NOTHING, [])], {}   # keys: {Log.key(): the longest list with this key}, where all the others are its beginning
        for _ in range(r.choice((50, 200, 800))):
            log, plain = logs[-1] if r.random() < 0.8 else r.choice(logs); way = r.random()
            if way < 0.8: x = write(); log, plain = log.add(x), [*plain, x]
            elif way < 0.9: more = [write() for _ in range(r.choice((1, 5, 40)))]; log, plain = log + more, plain + more
            else: k = r.randrange(len(plain) + 1); log, plain = log.upto(k), plain[:k]
            logs.append((log, plain)); made += 1; old = keys.setdefault(log.key(), plain); assert all(x is y for x, y in zip(old, plain)), "key"; keys[log.key()] = max(old, plain, key=len)
            if r.random() < 0.3:
                k = r.randrange(most); hit = [x for x in plain if g.value(x.address) == k or g.value(x.address) is None and ((n := g.steady(x.address))[0] == 0 or k % n[0] == n[1])]; found = log.touching(g, k); asked += 1
                assert [x for x in found if x in hit] == hit and all(x in hit or g.value(x.address) is None for x in found), "touching"
                assert log.named(g, k) == any(g.value(x.address) in (k, None) for x in plain) and log.named(g, None) == bool(plain), "named"
                assert len(log) == len(plain) and all(x is y for x, y in zip(log, plain, strict=True)), "all of them"
                a, b = sorted(r.randrange(-len(plain) - 2, len(plain) + 3) for _ in range(2)); assert [*map(id, log[a:b])] == [*map(id, plain[a:b])], "slice"
                if plain: a = r.randrange(-len(plain), len(plain)); assert log[a] is plain[a], "one of them"
                other, list_ = r.choice(logs); n = next((k for k, (x, y) in enumerate(zip(plain, list_)) if x is not y), min(len(plain), len(list_))); assert log.common(other) == n, "common"
    print("COUNT log |", made, "logs,", asked, "looked at: all right")


if __name__ == "__main__": main(*map(int, sys.argv[1:]))
