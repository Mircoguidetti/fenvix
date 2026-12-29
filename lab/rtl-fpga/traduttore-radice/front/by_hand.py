"""The circuits where every model of Verilator is wrong in the same place (outcome "no witness" of check.py): what is wrong there is worked out here from the text of the circuit, without the translator,
and our values are compared with that.

  python3 -I by_hand.py [FILE of casi/ ...]      without names, all of them; known.py asks for each one that it meets"""
import os
import random
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.setrecursionlimit(20000)
import bench  # noqa: E402
import check  # noqa: E402
import netlist  # noqa: E402
import tree  # noqa: E402
from interprete2 import Interprete2  # noqa: E402

M = 0xffffffff


def neg(x): return -x & M


def inv(x): return ~x & M


def cat(*parts):
    """a concatenation: (value, bits) from the highest"""
    out = 0
    for x, w in parts: assert 0 <= x < 1 << w; out = out << w | x
    return out


# inputs, then the registers that have the name of the other arguments, as they are before the edge (or now, for an output)
def case_268502200(x, m, n):
    a, b, i, j, e = (x[k] for k in "abije")
    second = (m[j] if a < b else e >> 3 & 1) if not n[j] else int(a < b) if m[i] == m[j] else M if a < b else 0
    return int(cat((inv(neg(int(not n[j]))), 32), (a & 127, 7), (inv(neg(n[i])), 32), (e >> 3 & 1, 1)) > cat((a & 3, 2), (neg(int(a > 77)), 32), (m[i] & 63, 6), (second & M, 32)))


def case_268500427(x, m, n):
    a, b, i, j, v, e = (x[k] for k in "abijve")
    left = cat((v, 1), (neg(neg(neg(n[i]))), 32), (int(a < b) | neg(v if n[i] else M if a == b else 0), 63))
    return left ^ cat((int(a > 77) + inv(M if n[i] else 0) & M ^ e << 2 & M, 33), (int(not n[j]), 32), (m[i], 31))


def case_268502029(x, m, n):
    a, b, i, j, v, e = (x[k] for k in "abijve")   # 35'(~32'(...)) works on 35 bits for Verilator: V3Width.cpp, "a cast propagates its size to the lower expression"
    return cat((m[j], 18), (neg(inv(e)), 32), (b, 22)) ^ cat((b & 31, 5), (neg(int(a > 77)) - (m[j] | m[i]) & M, 32), (v | neg(m[0]) ^ (1 << 35) - 1, 35))


def case_271003368(x, m, n):
    a, b, i, j, e = (x[k] for k in "abije")
    return cat((m[j], 28), (neg(m[0] if e >> 3 & 1 else int(a == b)), 32), (m[j], 36)) ^ cat((b, 24), (neg(n[i]), 32), (m[j] & 255, 8), (neg(n[i]), 32))


def case_267101557(x, m, n): return (M if m[x["c"]] else 0) >> x["i"] >> 31   # all without a sign, because m has none


def case_274004442(x, m, n):
    a, b, i, j, e = (x[k] for k in "abije")
    return int(cat((m[j] & 15, 4), (neg(int(a < b)), 32), (e & 15, 4), (inv(M if a > 77 else 0), 32)) > cat((e & 15, 4), (inv(a if n[i] else 0), 32), (inv(m[0]), 32), (m[i] & 15, 4)))


def case_274003210(x, m, n):
    a, b, i, j, e = (x[k] for k in "abije")
    return cat((neg(1 if a < b else m[j]), 37), (neg(int(m[i] == m[j])), 32), (m[j] & 7, 3)) ^ cat((m[j] & 63, 6), (neg(n[i]), 32), (e & 3, 2), ((M if a < b else 0) << 7 & M, 32))


def case_274001654(x, m, n):
    a, b, i, v, e = (x[k] for k in "abive")
    return cat((e & 15, 4), (inv(int(a == b)) if a < b else m[i], 32), (neg(n[i]), 36)) ^ (a | (M if v else 0))


def case_274004817(x, m, n):
    a, b, i, j = (x[k] for k in "abij")
    return m[j] + ((M if a < b else 0) << 14 & M) ^ cat((a & 15, 4), (inv(m[j]), 32), (a & 15, 4), (inv(m[j] << 8 & M), 32))


def case_274800339(x, m, n): return inv(int(x["a0"] < 3)) >> (x["a0"] & 31) >> x["i"]


def g_inst_706001135(x, m, n):   # the instance i2: 32 bits, two rounds, b = 3
    a, c = x["x"] & M, x["c"]; signed = lambda y, w: y - (y >> w - 1 << w)   # noqa: E731
    if c & 3 == 0: return (a - 3) * 3 & M
    if c & 3 == 1: return neg(int(((c << 1 ^ 3) << 1 ^ 3) != 2))
    if c & 3 == 3: return inv(int(c != a)) >> 2 >> 3
    p, q = (signed(a, 32), signed(a - 3 & M, 32)) if c & 4 else (signed(signed(c, 4) & M | int(a < 3), 32), 0x7fffffff)
    d = abs(p) // abs(q) * (1 if p * q >= 0 else -1) if q else 0
    return (p - d * q if q else 0) & M if c & 4 else d & M


def case_277004923(x, m, n):
    a, b, e = (x[k] for k in "abe")
    return cat((b & 15, 4), (neg(int(a > 77)), 32), (e & 15, 4), (neg(int(a == b)), 32)) >> 17


def case_278500208(x, m, n): return int(x["i"] == 0)   # a comparison has no sign: 0xfffffffe or 0xffffffff, moved to the right without a sign, divided by 0xfffffffd


def u_base(x): return inv(int(x["a"] < 3)) >> (x["a"] & 31) >> x["i"]


def n4(x, m):
    m = m[0]
    for i in range(100): m = m & ~(1 << i) | (x["b"] & 1) << i if x["a"] >> i % 8 & 1 else m
    return m


def p4(x): return sum((i & 1) << i for i in range(100)) >> (x["a"] & 7) & 255   # all the rounds of the `initial` write


def y7(x): return sum((x["b"] >> i % 32 & 1) << i for i in range(100))   # all the rounds of the loop write


def z2(x, sh): return (sh[0] << 1 | x["a"] & 1) & (1 << 80) - 1


def signed(x, w): return x - (x >> w - 1 << w)


def power(b, n): return pow(b, n, 1 << 32) if n >= 0 else 0   # on 32 bits


def s_wide(x): return int(0 <= signed(x["c"], 64) < 32)   # all ones % 2 is 1, and 2 ** c has a bit on 32 only there


TURNED = {"sl1": "yz", "sl2": "z", "sl4": "z", "sl5": "z", "su35": "36 40 48 63 64 65 100 128 300", "su9": "10 32 33 40 65 96 200 1000", "sv31": "32 33 34 35", "sv32": "33 34 63 65 66 99 129", "sv60": "65 66 70 96 97 129", "sv64": "64 65 70 100"}   # {<<N{a}} with N not less than all of a: a as it is (11.4.14.2)
POWERS = {"pq1": lambda x: x["n"] & int(x["n"] < 32), "pq2": lambda x: signed(power(2, x["n"]), 32) & (1 << 64) - 1, "pr1": lambda x: int(x["n"] < 32), "pr2": lambda x: 5 if x["n"] < 32 else 6, "pr3": lambda x: int(x["n"] >= 32), "pr4": lambda x: int(x["n"] >= 32),
          "pr5": lambda x: int(power(2, x["n"]) < x["h"]), "pr7": lambda x: power(x["h"], x["n"]) >> 3 << 1, "s_wide351400078": s_wide}   # a power on 32 bits, with an exponent of 64


def stream_and_power(x):
    """case_424550211: a power on the 32 bits of the other side of the comparison, with an exponent written on 96"""
    a, b, c = x["a0"], x["a2"], x["a3"] << 63 | x["a0"]; turned = int(f"{a:063b}"[::-1], 2); return cat(((1 << 128) - 1 ^ b, 128), (turned >> c if c < 63 else 0, 65), (int((b << 16 | b) > power(b, 5)), 8))


def cv_div_if(x, r): return 0x80000000 if x["m"] else r[0]   # the smallest number divided by -1: on 32 bits it is the smallest again


def closed_by_the_clock(fnx, times=16000):
    """case_414910320, all of it: two latches in a circle with the register that they hold. `assign e1 = !clk & a & ...` is 0 as soon as the clock goes up, and the register takes the value after that, as with every model of
    Verilator; Icarus takes the one before, and the standard lets it. In the models of Verilator a latch keeps a passing value (there is a note), so none of them can say if ours is right"""
    where = {x["nome"].split(".")[-1]: k for k, x in fnx.regs.items()}; bad = 0

    def settle(s, clk, a, g):
        while True:
            old = dict(s); s["l0"] = s["q"] & 15 if g else s["l0"]; s["e1"] = int(not clk and a and s["l0"] != 0); s["l1"] = s["q"] & s["l0"] if s["e1"] else s["l1"]
            if s == old: return
    for seed in range(times // 400):
        r = random.Random(seed); ours = Interprete2(fnx); s = {"q": 0, "l0": 0, "l1": 0, "e1": 0}
        for k in range(400):
            clk = k % 2; a, g = r.getrandbits(1), r.getrandbits(1); settle(s, clk, a, g); ours.imposta({"a": a, "g": g, "d": 0}); out = ours.valuta(); s1 = s["e1"] << 9 | g << 8 | s["l0"] << 4 | s["l1"]; s0 = s["l0"] << 6 | s["l1"] << 2 | s["e1"] << 1 | g
            bad += (out["y"], out["q"]) != (s0 << 10 | s1, s["q"]); ours.fronte()
            if not clk: settle(s, 1, a, g); s["q"] ^= s["l0"] << 4 ^ s["l1"] ^ (s["l0"] << 6 & 255 | s["l1"] << 2 | g)
            settle(s, 1 - clk, a, g); bad += ours.R[where["q"]] != s["q"]   # a latch gets its value when it is looked at: `y` shows it
    return times, bad, 0


def closed_by_what_it_reads(fnx, times=16000):
    """case_454910391, all of it: `e1 = g & l0 != 0` closes the latch l1 in the same moment when l0, that l1 reads, goes to 0. As ours: first the wire, then the latch, that keeps what it had. Another order lets the new l0 in first,
    and the standard lets it: Icarus does so, and Verilator too, but not always, because the wire and the latch are in one variable (there is a note for both)"""
    bad = 0
    for seed in range(times // 400):
        r = random.Random(seed); ours = Interprete2(fnx); s = {"l0": 0, "l1": 0, "e1": 0}
        for k in range(400):
            clk, a, g, d = k % 2, r.getrandbits(1), r.getrandbits(1), r.getrandbits(8)
            for level in (clk, 1 - clk):
                e0 = 1 - level | g; s["l0"] = (a ^ d) & 15 if e0 else s["l0"]; s["e1"] = int(g and s["l0"] != 0); s["l1"] = (d ^ s["l0"]) & 15 if s["e1"] else s["l1"]
                if level == clk: ours.imposta({"a": a, "g": g, "d": d}); out = ours.valuta(); s1 = s["l1"] << 6 | s["e1"] << 5 | s["l0"] << 1 | e0; bad += out["y"] != (s["l0"] << 5 | e0 << 4 | s["l1"]) << 20 | s1 << 10 | s1
            ours.fronte()
    return times, bad, 0


CASES = {"round12/pass35/own/case_424550211.sv": (stream_and_power, "register", "o"), "round12/pass34/run37/f414910320.sv": (closed_by_the_clock, "whole", "y"), "round12/pass37/run40/f454910391.sv": (closed_by_what_it_reads, "whole", "y"),
         "round12/pass31/reviewer_c/txt/late_l2.sv": (lambda a: 3, "output", "y"),   # `assign w = a & !a; initial g = 2; always @(w) g = 3;`: w gets its value after the `initial`. Icarus runs them the other way round, and the standard lets it
         "round12/pass16/reviewer_c/findings/q8.sv": (lambda x: 1 << 31, "output", "o"), "round12/run12/case_268502200.sv": (case_268502200, "output", "o1"), "round12/run12/case_268500427.sv": (case_268500427, "register", "o1"),
         "round12/run12/case_268502029.sv": (case_268502029, "register", "o0"), "round12/run13/case_271003368.sv": (case_271003368, "register", "o2"),
         "round12/run12/case_267101557.sv": (case_267101557, "output", "y1"),
         "round12/run14/case_274004442.sv": (case_274004442, "register", "o2"), "round12/run14/case_274003210.sv": (case_274003210, "output", "o1"),
         "round12/run14/case_274001654.sv": (case_274001654, "output", "o2"), "round12/run14/case_274004817.sv": (case_274004817, "register", "o0"),
         "round12/run14/case_274800339.sv": (case_274800339, "output", "y4"), "round12/pass11/reviewer_a/g_inst_706001135.sv": (g_inst_706001135, "register", "i2.y1"),
         "round12/run15/case_277004923.sv": (case_277004923, "output", "o2"), "round12/run15/case_278500208.sv": (case_278500208, "output", "y1"), "round12/hunt/corner_values/cv_div_if.sv": (cv_div_if, "register", "r"),
         **{f"round12/pass12/reviewer_b/findings/b6/{f}.sv": (u_base, kind, at) for f, kind, at in (("u_base", "output", "x"), ("u_ffs", "register", "x"), ("u_mem", "output", "z"))},
         "round12/pass14/reviewer_c/findings/p/p4.sv": (p4, "output", "o"), "round12/pass14/reviewer_c/findings/h/n4.sv": (n4, "register", "m"),
         "round12/pass13/reviewer_b/findings/f1/y7.sv": (y7, "register", "q"), "round12/pass13/reviewer_b/findings/f1/y1.sv": (lambda x: x["b"], "register", "q"),
         "round12/pass13/reviewer_b/findings/f1/z2.sv": (z2, "register", "sh"),
         **{f"round12/pass26/reviewer_c/{f}.sv": (lambda x: x["a"], "output", tuple(f"y{n}" for n in out.split()) if out[0].isdigit() else tuple(out)) for f, out in TURNED.items()},
         **{f"round12/pass26/reviewer_c/{f}.sv": (lambda x: (x["a"] & 511) << 7, "output", "y") for f in ("st1", "st3")},   # st1: N is 16387 because Verilator, and we with it, lose the sign in 16'(O >>> 2) (there is a note): it would be 3
         **{f"round12/pass26/own/{f}.sv": (work, "output", "o0" if f[0] == "s" else "y") for f, work in POWERS.items()}}


def different(name, wanted):
    """wanted: the output or the register. Gives back (how many times the value has been worked out, how many of our values are not that one, how many of those of Verilator without optimizations)"""
    work, kind, _ = CASES[name]; names = work.__code__.co_varnames[:work.__code__.co_argcount]; path = os.path.abspath(os.path.join(HERE, "..", "casi", name)); top = os.path.splitext(os.path.basename(name))[0].replace("s_wide", "case_").replace("f4", "case_4")
    folders = [tempfile.mkdtemp(prefix="hand_") for _ in range(2)]
    try:
        tree.verilator([path], top, folders[0]); t = tree.load(folders[0], ([path], top, ())); clocks = check.periods(netlist.clocks_of(t)[0])[0]; fnx, net = netlist.translate(t, clocks)
        if kind == "whole": return work(fnx)
        tree.verilator([path], top, folders[1], (), ["-O0"], public=True); ref = bench.Reference(folders[1], net, fnx, {net.port(n): x for n, x in clocks.items()}, check.CACHE)
        where = {net.names[v].split(".", 1)[-1]: v for v in ref.state}; send, start, read, write, outputs = ref.send, ref.start, ref.read_state, ref.write_state, ref.read_outputs; value, busy, count = [0], [False], [0, 0]

        def state():   # as Verilator has it: this may write it again, without the bits past the width of a register
            busy[0] = True; x = read(); busy[0] = False; return x

        def right():
            s = {**state(), **({where[wanted]: [value[0]]} if kind == "register" else {})}; return work(ref.now, *(list(s[where[k]]) if k in where else None for k in names[1:]))

        def sending(**given):
            edge = given.get("clk") == 1 and not ref.now.get("clk")
            if kind == "register" and edge: ref.now.update({k: x for k, x in given.items() if k != "clk"}); value[0] = right(); count[0] += 1
            send(**given)
            if kind == "register" and edge: count[1] += state()[where[wanted]][0] != value[0]

        def starting(): start(); value[0] = state()[where[wanted]][0] if kind == "register" else 0

        def reading():
            s = dict(state())
            if kind == "register": s[where[wanted]] = [value[0]]
            return s

        def writing(new):
            if kind == "register" and not busy[0]: value[0] = new[where[wanted]][0]
            write(new)

        def showing():
            x = dict(outputs())
            if kind == "output": y = right(); count[0] += 1; count[1] += y != x[wanted]; x[wanted] = y
            return x
        ref.send, ref.start, ref.read_state, ref.write_state, ref.read_outputs = sending, starting, reading, writing, showing   # the bench takes the value worked out here for the one of Verilator
        found = [x for seed in (3, 9, 11, 12) for x in bench.compare(ref, net, fnx, seed, 300, set(), False)]
        return count[0], sum(x[1] == kind and x[2].split(".", 1)[-1] == wanted for x in found), count[1]
    finally:
        for f in folders: shutil.rmtree(f, ignore_errors=True)


def main(names):
    bad = 0
    for name in names or CASES:
        for wanted in (w if isinstance(w := CASES[name][2], tuple) else (w,)):
            tried, ours, theirs = different(name, wanted); bad += ours > 0 or not tried; print("CASE", name, wanted, "| times", tried, "| ours is not the one worked out by hand:", ours, "| Verilator is not:", theirs, flush=True)
    return 1 if bad else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
