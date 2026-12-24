"""Random circuits through the translator and against Verilator.

  python3 -I fuzz.py COUNT SEED [PART/PARTS] [JOBS] [GENERATOR]     prints the circuits that are not equal, one reason for each kind of stop, and the totals
A seed always gives the same circuit. The generators take turns: the six of casi/a-caso, gen_clocks, gen_order and gen_chain, that puts the others together."""
import collections
import os
import random
import re
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "casi", "a-caso")]
import check  # noqa: E402
import gen_chain  # noqa: E402
import gen_clocks  # noqa: E402
import gen_constants  # noqa: E402
import gen_order  # noqa: E402
import gen_parameters  # noqa: E402
import gen_structure  # noqa: E402
import genera1  # noqa: E402
import genera2  # noqa: E402
import genera3  # noqa: E402

GENERATORS = {
    "clocks": lambda n, r: gen_clocks.module(n, r, 7),
    "order": lambda n, r: gen_order.module(n, r, 5),
    "structure": lambda n, r: gen_structure.module(n, r, 4),
    "expressions": lambda n, r: genera3.modulo(n, r, 6, stops=False),
    "constants": lambda n, r: gen_constants.module(n, r, 6),
    "parameters": lambda n, r: gen_parameters.module(n, r, 4),
    "indexes": lambda n, r: genera1.modulo(n, r, r.choice(["rv", "wv", "rm", "wm"]), 5 if r.random() < .5 else 2),
    "hard_indexes": lambda n, r: genera2.modulo(n, r, "mix3", 3),
    "chain": lambda n, r: gen_chain.module(n, r, piece),
}


def piece(name, r):
    """a circuit of one of the other generators, the ones with clocks more often"""
    return GENERATORS[r.choice(["clocks", "order", "structure"] * 2 + [k for k in GENERATORS if k != "chain"])](name, r)


def circuit(seed, kind=None):
    """(name of the generator, name of the circuit, text)"""
    kind = kind or list(GENERATORS)[seed % len(GENERATORS)]; name = f"case_{seed}"
    return kind, name, GENERATORS[kind](name, random.Random(f"{kind}{seed}"))


def main(a):
    count, seed = int(a[0]), int(a[1]); part, parts = map(int, (a[2] if len(a) > 2 else "0/1").split("/")); kind = a[4] if len(a) > 4 else None
    total, reasons, start, undefined = collections.Counter(), collections.Counter(), time.time(), 0; seeds = [s for s in range(seed, seed + count) if (s - seed) % parts == part]
    with tempfile.TemporaryDirectory(prefix="fuzz_") as d, ThreadPoolExecutor(int(a[3]) if len(a) > 3 else os.cpu_count()) as pool:
        def one(s):
            k, name, text = circuit(s, kind); f = os.path.join(d, name + ".sv")
            with open(f, "w") as h: h.write(text)
            return s, k, *check.apart(120, [f], name)
        for s, k, outcome, text, seconds in pool.map(one, seeds):
            total[k, outcome] += 1; undefined += outcome == "same" and "does not define" in text; reason = re.sub(r"^[^ ]*\d[^ ]*:|\d+", "#", text)[:90]; reasons[reason] += outcome == "stop"
            if outcome not in ("same", "stop") or outcome == "stop" and reasons[reason] == 1: print("CASE", s, k, "|", f"{outcome}: {text[:300]}", f"| {seconds}s", flush=True)
    for r, n in reasons.most_common(25):
        if n: print("REASON", n, r)
    for k in GENERATORS:
        if any(x == k for x, _ in total): print("COUNT", k, {o: n for (x, o), n in sorted(total.items()) if x == k})
    print("COUNT", dict(sum((collections.Counter({o: n}) for (_, o), n in total.items()), collections.Counter())), f"| {undefined} of the equal ones with values that Verilator does not define | seeds {seed}..{seed + count - 1}, {len(seeds)} circuits in {time.time() - start:.0f} s")
    return 1 if any(o in check.FAILED for _, o in total) else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
