"""Combinational processes where a variable may be read before it is written, on all the paths or only on some of them, and then written again.

How many times Verilator runs such a process for the same inputs depends on its options, so the only ones that have a value are those that give the same result when they run a
second time. Here every process is really run, with all the values of its inputs and of its variables (see `steady`), so what the translator has to do is known without it:
the steady ones are put five in a circuit, and must come out the same, or be refused if a latch closes itself; each of the others is alone, and must be refused, or come out the same.
The first WHOLE processes are all those of two statements; after them they have three or four, chosen at random. With a seed from 10, 30, 50... million on the variable is an array, with the
others it is a vector: there Verilator 5.054 dies on some of them (V3DfgSynthesize.cpp, "Different default drivers")."""
import functools
import itertools

ATOMS = ["", "t = a;", "t = b;", "t[0] = a[0];", "t[1] = b[0];", "t[c] = a[1];", "t = t ^ b;", "y = t;", "y = a;", "y[0] = t[1];", "y = y | t;"]
WHEN = ["s", "t[0]", "y[1]"]   # the condition of an `if`: an input, or a variable that the process writes
TWO = [("", x, "") for x in ATOMS[1:]] + [(when, x, z) for when in WHEN for x, z in itertools.product(ATOMS, ATOMS) if x or z]
WHOLE = len(TWO) ** 2
EACH = 5


def atom(k, t, y, a, b, c):
    if k == 1: t = a
    elif k == 2: t = b
    elif k == 3: t = t & 2 | a & 1
    elif k == 4: t = t & 1 | (b & 1) << 1
    elif k == 5: t = t & ~(1 << c) | (a >> 1) << c
    elif k == 6: t ^= b
    elif k == 7: y = t
    elif k == 8: y = a
    elif k == 9: y = y & 2 | t >> 1
    elif k == 10: y |= t
    return t, y


@functools.lru_cache(None)
def table(statement):
    """what a statement does: for all the inputs, 16 bytes that say which values of (t, y) come after each one"""
    when, x, z = statement; out = []
    for a, b, s, c in itertools.product(range(4), range(4), range(2), range(2)):
        after = bytearray()
        for t, y in itertools.product(range(4), range(4)):
            yes = {"": 1, "s": s, "t[0]": t & 1, "y[1]": y >> 1}[when]; t, y = atom(ATOMS.index(x if yes else z), t, y, a, b, c); after.append(t * 4 + y)
        out.append(bytes(after) + bytes(240))
    return out


def steady(process):
    """True if with any inputs, and from any value of its variables, running it again changes nothing"""
    for steps in zip(*map(table, process)):
        once = steps[0][:16]
        for x in steps[1:]: once = once.translate(x)
        if once.translate(once + bytes(240)) != once: return False
    return True


@functools.lru_cache(None)
def unsteady(): return [n for n in range(WHOLE) if not steady(process(n, None))]


def process(n, r):
    """process number n"""
    if n < WHOLE: return TWO[n // len(TWO)], TWO[n % len(TWO)]
    return tuple(r.choice(TWO) for _ in range(r.choice((3, 3, 4))))


def text(p, k, array):
    """process p as Verilog, with the inputs and variables number k"""
    def one(x):
        x = x.replace("t ^ b", f"{{t[1], t[0]}} ^ b").replace("y | t", "y | {t[1], t[0]}").replace("y = t;", "y = {t[1], t[0]};") if array else x
        if array and x.startswith("t = "): x = f"{{t[1], t[0]}} = {x[4:]}"
        for a, b in (("t[c]", f"t{k}[c[{k}]]"), ("t[", f"t{k}["), ("t ", f"t{k} "), ("t;", f"t{k};"), ("y", f"y{k}"), (" a[0]", f" a[{2 * k}]"), (" a[1]", f" a[{2 * k + 1}]"), (" b[0]", f" b[{2 * k}]"), (" a;", f" a[{2 * k + 1}:{2 * k}];"), (" b;", f" b[{2 * k + 1}:{2 * k}];")): x = x.replace(a, b)
        return x
    lines = " ".join(one(x) if not when else f"if ({f's[{k}]' if when == 's' else one(when + ';')[:-1]}) begin {one(x)} end" + (f" else begin {one(z)} end" if z else "") for when, x, z in p)
    return f"  logic {'' if array else '[1:0] '}t{k}{' [0:1]' if array else ''}; logic [1:0] y{k}; always @* begin {lines} end"


def module(name, r):
    seed = int(name.split("_")[-1]); first = seed % 10_000_000 * EACH; found = [process(n, r) for n in range(first, first + EACH)]; good = [p for p in found if steady(p)]
    if seed % 10_000_000 * EACH >= WHOLE and r.random() < 0.1: good = [next((p for p in found if not steady(p)), found[0])]
    array = seed // 10_000_000 % 2 == 1; n = max(len(good), 1); body = "\n".join(text(p, k, array) for k, p in enumerate(good))
    out = ", ".join(f"y{k}, t{k}[1], t{k}[0]" for k in range(len(good))) or "1'b0"
    return f"// {len(good)} processes of {EACH}\nmodule {name}(input clk, input [{2 * n - 1}:0] a, b, input [{n - 1}:0] s, c, output [{4 * n - 1}:0] o);\n{body}\n  assign o = {{{out}}};\nendmodule\n"


def refused(name, r):
    """one of the processes of two statements that are not steady"""
    odd = unsteady(); seed = int(name.split("_")[-1]) % 10_000_000; p = process(odd[seed * 7919 % len(odd)], r)   # 7919: so that a few seeds in a row are not all alike
    return f"module {name}(input clk, input [1:0] a, b, input [0:0] s, c, output [3:0] o);\n{text(p, 0, seed >= len(odd))}\n  assign o = {{y0, t0[1], t0[0]}};\nendmodule\n"
