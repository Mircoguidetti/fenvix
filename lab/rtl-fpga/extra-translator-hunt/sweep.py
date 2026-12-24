"""Every pair (how a value is made, how it is used), for every way the value can travel between the two and for many widths, through front/check.py.

  python3 -I sweep.py [-j PROCESSES] [-c CARRIER,...] [-w WIDTH,...] [-k] [-Os] [-s SECONDS] [-o TABLE]
Nothing here is random: a circuit holds PACK pairs, all with different makers (equal ones would be merged by Verilator). When a circuit is not plainly equal its pairs are tried
again one by one, and only those verdicts are printed. The circuits are written in OUT/sweep (OUT: $HUNT_OUT or /tmp/translator-hunt). -k takes CONSTANT and AGAINST: constants that only the last passes of Verilator can see, because they travel in a field or an element. -Os compiles the C++ of Verilator as a customer does (see run.py). -s stops after so many seconds.
-o keeps in TABLE how many pairs had each outcome, for every carrier and width that was tried to the end."""
import argparse
import concurrent.futures
import os
import re
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import run  # noqa: E402

PACK = 12
KINDS = [o for o, _ in run.OUTCOMES] + ["slow", "broken"]
WIDTHS = [2, 5, 8, 13, 16, 31, 32, 33, 48, 63, 64, 65, 70, 96, 100]
MAKE = {   # W: width, H: half of it; a, b: inputs; ra: register; c, d: one bit; s: a shift that is always less than W; m: memory of 4 elements of W bits; e: memory of bytes
    "less": "W'(a < b)", "bit": "W'(c)", "neg_bit": "-W'(c)", "not_equal": "~W'(a == b)", "sum": "a + b", "diff": "a - b", "not": "~a", "neg": "-ra", "shl": "a << s", "shr": "ra >> s",
    "sra": "$signed(a) >>> s", "xor": "a ^ ra", "mux": "c ? a : b", "mux_diff": "c ? a - b : ra", "rep": "{W{c}}", "and_rep": "a & {W{d}}", "swap": "{a[H-1:0], a[W-1:H]}",
    "join": "{b[W-1:H], ~a[H-1:0]}", "mul": "a * b", "sext": "W'($signed(a[H-1:0]))", "zext": "W'(a[H-1:0] + b[H-1:0])", "elem": "m[i]", "elem_diff": "m[0] - m[1]", "byte_diff": "W'(e[0]) - W'(e[1])",
    "byte_not": "~W'(e[2])", "mask": "a & (W'(1) << (W-1) | W'(3))", "or_mask": "a | (W'(1) << (W-1))", "less_diff": "W'(e[0] < e[1]) - W'(e[2] < e[3])", "mux_zero": "d ? m[2] - m[3] : W'(0)",
    "sum3": "a + b + W'(c)", "ones": "~W'(0)", "top": "W'(1) << (W-1)", "one": "W'(1)", "signed_less": "W'($signed(a) < $signed(b))", "parity": "W'(^a)", "all": "W'(&ra[H-1:0])"}
USE = {   # width of the result, expression; x: the value, y: the same with sign
    "red_xor": ("1", "^x"), "red_and": ("1", "&x"), "red_or": ("1", "|x"), "shr1": ("W", "x >> 1"), "shr": ("W", "x >> s"), "shl1": ("W", "x << 1"), "sra1": ("W", "y >>> 1"), "sra": ("W", "y >>> s"),
    "less": ("1", "x < b"), "greater_const": ("1", "x > W'(5)"), "signed_less": ("1", "y < $signed(b)"), "negative": ("1", "y < 0"), "equal": ("1", "x == b"), "equal_ones": ("1", "x == ~W'(0)"),
    "top": ("1", "x[W-1]"), "low": ("1", "x[0]"), "high_half": ("W-H", "x[W-1:H]"), "low_half": ("H", "x[H-1:0]"), "join": ("2*W", "{x, a}"), "join_low": ("2*W", "{b, x}"), "twice": ("2*W", "{2{x}}"),
    "add": ("W+1", "(W+1)'(x) + (W+1)'(b)"), "neg": ("W", "-x"), "mul": ("W", "x * b"), "sext": ("2*W", "(2*W)'(y)"), "lowest_one": ("W", "x & (x - W'(1))"), "choose": ("W", "x != 0 ? a : b"),
    "is_zero": ("1", "!x"), "div": ("W", "b == 0 ? W'(0) : x / b"), "mod": ("W", "b == 0 ? W'(0) : x % b"), "sdiv": ("W", "a == 0 || &a ? W'(0) : y / $signed(a)"), "ones": ("32", "$countones(x)"),
    "div8": ("W", "(W > 4) ? x / W'(8 % (1 << (W > 4 ? 4 : 1)) + (W > 4 ? 0 : 1)) : x"), "amount": ("W", "a << (x & W'(1))"), "bits_and": ("1", "x[0] & x[W-1] & x[H]"), "bits_or": ("1", "~x[0] | ~x[W-1]"),
    "bits_xor": ("1", "x[W-1] ^ x[H] ^ x[0]"), "shr_low": ("H", "H'(x >> H)"), "not": ("W", "~x"), "reverse": ("W", "{<<{x}}")}
CONSTANT = {"K_zero": "W'(0)", "K_one": "W'(1)", "K_two": "W'(2)", "K_three": "W'(3)", "K_eight": "W'(8)", "K_top": "W'(1) << (W-1)", "K_all": "~W'(0)", "K_all_but_one": "~W'(1)", "K_low_half": "~W'(0) >> H",
            "K_high_half": "~W'(0) << H", "K_middle": "W'(6) << (H-1)", "K_last": "W'(W-1)", "K_wide": "W'(W)", "K_minus_eight": "-W'(8)", "K_same": "W'(5)", "K_bit_h": "W'(1) << H"}
AGAINST = {   # the other operand is an expression that Verilator can take apart: a choice, a concatenation, a piece of a value, a sum
    "power": ("W", "x ** s"), "power_wide": ("2*W", "(2*W)'(x) ** s"), "spower": ("W", "y ** s"), "exponent": ("W", "b ** x"), "mul": ("W", "a * x"), "mul_sum": ("W", "(a + b) * x"), "smul": ("2*W", "$signed(a) * y"),
    "div": ("W", "x == 0 ? a : a / x"), "mod": ("W", "x == 0 ? a : a % x"), "sdiv": ("W", "x == 0 || &x ? b : $signed(a) / y"), "smod": ("W", "x == 0 || &x ? b : $signed(a) % y"),
    "shr": ("W", "(c ? a : b) >> x"), "shr_cat": ("2*W", "{a, b} >> x"), "shr_sel": ("W", "W'({a, b} >> 1) >> x"), "shr_shr": ("W", "(a >> s) >> x"), "shr_and": ("W", "(a & b) >> x"),
    "shl": ("W", "(c ? a : b) << x"), "shl_cat": ("2*W", "{a, b} << x"), "shl_shl": ("W", "(a << s) << x"), "shl_or": ("W", "(a | b) << x"), "sra": ("W", "$signed(a) >>> x"), "shifted": ("W", "x >> s"), "shifted_l": ("W", "x << s"),
    "shifted_s": ("W", "y >>> s"), "amount": ("W", "a >> (x + s)"), "and": ("W", "(a | b) & x"), "and_cat": ("W", "{a[H-1:0], b[W-1:H]} & x"), "or": ("W", "(a & b) | x"), "or_cat": ("W", "{a[H-1:0], b[W-1:H]} | x"),
    "xor": ("W", "(c ? a : b) ^ x"), "add": ("W+1", "(W+1)'(a) + (W+1)'(x)"), "sub": ("W", "x - (a - b)"), "less": ("1", "{a[H-1:0], b[W-1:H]} < x"), "sless": ("1", "$signed(a) < y"), "gte": ("1", "x >= (a | b)"),
    "sgte": ("1", "y >= $signed(b)"), "less_ext": ("1", "W'(a[H-1:0]) < x"), "equal": ("1", "{a[H-1:0], b[W-1:H]} == x"), "equal_ext": ("1", "W'(a[H-1:0]) == x"), "equal_sext": ("1", "W'($signed(a[H-1:0])) == x"),
    "equal_mux": ("1", "(c ? x : b) == x"), "differs": ("1", "(a & x) != x"), "masked_any": ("1", "|(a & x)"), "masked_all": ("1", "&(a | x)"), "masked_odd": ("1", "^(a & x)"), "choose": ("W", "c ? x : (d ? a : x)"),
    "choose_bits": ("W", "(a & x) | (b & ~x)"), "join": ("2*W", "{x, a} + {b, x}"), "piece": ("W", "{x[H-1:0], a[W-1:H]} ^ {b[H-1:0], x[W-1:H]}"), "sext": ("2*W", "(2*W)'(y) ^ (2*W)'($signed(a))"), "minus": ("W", "-(a & x)")}
CARRY = {   # @: number of the pair, O: width of its result, MAKE and USE: the two expressions
    "wire": "  wire [W-1:0] x@ = MAKE; wire signed [W-1:0] y@ = x@;\n  assign q@ = USE;\n",
    "comb_local": "  always_comb begin automatic logic [W-1:0] x@; automatic logic signed [W-1:0] y@; x@ = MAKE; y@ = x@; q@ = USE; end\n",
    "edge_local": "  always_ff @(posedge clk) begin automatic logic [W-1:0] x@; automatic logic signed [W-1:0] y@; x@ = MAKE; y@ = x@; q@ <= USE; end\n",
    "edge_module": "  logic [W-1:0] x@; logic signed [W-1:0] y@;\n  always_ff @(posedge clk) begin x@ = MAKE; y@ = x@; q@ <= USE; end\n",
    "function": "  function automatic [O-1:0] f@(input [W-1:0] x@); logic signed [W-1:0] y@; y@ = x@; return USE; endfunction\n  assign q@ = f@(MAKE);\n",
    "function_edge": "  function automatic [O-1:0] f@(input [W-1:0] x@); logic signed [W-1:0] y@; y@ = x@; return USE; endfunction\n  always_ff @(posedge clk) if (c | d) q@ <= f@(MAKE);\n",
    "element": "  logic [W-1:0] x@ [0:1]; wire signed [W-1:0] y@ = x@[1];\n  always_comb begin x@[0] = '0; x@[1] = MAKE; end\n  assign q@ = USE;\n",
    "field": "  struct packed {logic k; logic [W-1:0] v; logic [2:0] z;} x@; wire signed [W-1:0] y@ = x@.v;\n  always_comb begin x@ = '0; x@.v = MAKE; end\n  assign q@ = USE;\n",
    "bus": "  wire [W+4:0] x@ = {s[0], 1'b1, MAKE, d, c}; wire [W-1:0] v@ = x@[W+1:2]; wire signed [W-1:0] y@ = v@;\n  assign q@ = USE;\n",
    "register": "  logic [W-1:0] x@; wire signed [W-1:0] y@ = x@;\n  always_ff @(posedge clk) x@ <= MAKE;\n  assign q@ = USE;\n",
    "port": "  logic [W-1:0] t@; assign t@ = MAKE;\n  use_@ u@(.x(t@), .*, .q(q@));\n"}


NAME = {"element": "x@[1]", "field": "x@.v", "bus": "v@"}   # how the use reads the value, where it is not x@


def fill(text, names):
    """the whole words of `text` that are in `names`, replaced"""
    return re.sub(r"\b(" + "|".join(map(re.escape, names)) + r")\b", lambda x: names[x[0]], text)


def circuit(top, carrier, w, pairs):
    """the text of a circuit with one output for each (maker, use)"""
    sizes = {"W": str(w), "H": str(w // 2)}
    common = f"input clk, input [{w - 1}:0] a, b, input c, d, input [{max(1, w.bit_length() - 1) - 1}:0] s"
    ports, body, below = [], [], []
    for k, (m, u) in enumerate(pairs):
        wide, use = (USE if m in MAKE else AGAINST)[u]; o = eval(wide, {"W": w, "H": w // 2}); ports.append(f"output logic [{o - 1}:0] q{k}")
        if carrier == "port": below.append(f"module use_{k}({common}, input [{w - 1}:0] x, output [{o - 1}:0] q);\n  wire signed [{w - 1}:0] y = x;\n  assign q = {fill(use, sizes)};\nendmodule\n")
        text = re.sub(r"@(?!\(posedge)", str(k), CARRY[carrier])
        text = fill(text, {"MAKE": (MAKE.get(m) or CONSTANT[m]), "USE": fill(use, {"x": NAME.get(carrier, "x@").replace("@", str(k)), "y": f"y{k}"}), "O": str(o)}); body.append(fill(text, sizes))
    return "".join(below) + f"module {top}({common}, input we, input [1:0] i, " + ", ".join(ports) + ");\n" + f"  logic [{w - 1}:0] m [0:3], ra; logic [7:0] e [0:3];\n" \
        + "  always_ff @(posedge clk) begin ra <= b; if (we) begin m[i] <= a; e[i] <= 8'(b); end end\n" + "".join(body) + "endmodule\n"


def packs(constants):
    """[pairs]: every (maker, use) once, and never the same maker twice in a circuit"""
    for makers, uses in ((list(MAKE), list(USE)), (list(CONSTANT), list(AGAINST))):
        if (makers[0] in MAKE) == constants: continue
        for shift in range(len(uses)):
            pairs = [(m, uses[(k + shift) % len(uses)]) for k, m in enumerate(makers)]
            for k in range(0, len(pairs), PACK): yield pairs[k:k + PACK]


def check(name, text):
    folder = os.path.join(run.OUT, f"sweep-{os.getpid()}");   # its own folder: with and without -k the circuits have the same names
    os.makedirs(folder, exist_ok=True); path = os.path.join(folder, name + ".sv")
    with open(path, "w") as h: h.write(text)
    return run.judge(("sweep", name, "-", "clk=2", path))[5:]


def job(carrier, w, number, pairs, end):
    if time.time() > end: return None
    name = f"{carrier}_{w}_{number}"
    outcome, line = check(name, circuit(name, carrier, w, pairs))
    if outcome == "equal" and "NOTE" not in line: return [(p, "equal", "") for p in pairs]
    out = [(p, *check(n := f"{carrier}_{w}_{p[0]}__{p[1]}", circuit(n, carrier, w, [p]))) for p in pairs]
    if outcome not in {o for _, o, _ in out} | {"equal"}: out.append((("pack", str(number)), outcome, line))   # none of its pairs does it alone: the pack is the circuit to look at
    return out


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("-j", type=int, default=4); ap.add_argument("-c", default=",".join(CARRY)); ap.add_argument("-w", default=",".join(map(str, WIDTHS))); ap.add_argument("-s", type=float, default=1e9)
    ap.add_argument("-o"); ap.add_argument("-k", action="store_true"); ap.add_argument("-Os", action="store_true"); o = ap.parse_args(); end = time.time() + o.s; score, full, cut, missed = {}, {}, set(), 0
    run.ready()
    if o.Os: run.other_judge("-Os")
    with concurrent.futures.ThreadPoolExecutor(o.j) as pool:
        jobs = {pool.submit(job, c, w, k, pairs, end): (c, w) for w in map(int, o.w.split(",")) for c in o.c.split(",") for k, pairs in enumerate(packs(o.k))}
        for f in concurrent.futures.as_completed(jobs):
            c, w = jobs[f]
            if f.result() is None: missed += 1; cut.add((c, w)); continue
            for (m, u), outcome, line in f.result():
                if m != "pack" or outcome not in ("two answers", "stopped", "no reference"):   # a whole circuit is not one more pair: it counts only when nobody warns
                    score.setdefault(c, {}).setdefault(outcome, 0); score[c][outcome] += 1
                    t = full.setdefault((c, w), {}); t[outcome] = t.get(outcome, 0) + 1
                if outcome != "equal": print(f"{c}\t{w}\t{m}\t{u}\t{outcome}\t{line}", flush=True)
    if o.o:   # adds to the table: one line for each carrier and width, the last run counts
        old = {}
        if os.path.exists(o.o):
            with open(o.o) as h: old = {tuple(x.split("\t")[:2]): x for x in h.read().split("\n")[1:] if x}
        for (c, w), s in full.items():
            if (c, w) not in cut: old[c, str(w)] = "\t".join([c, str(w), *(str(s.get(k, 0)) for k in KINDS)])
        with open(o.o, "w") as h: h.write("\t".join(["carrier", "width", *KINDS]) + "\n" + "".join(old[k] + "\n" for k in sorted(old, key=lambda k: (k[0], int(k[1])))))
    for c, s in sorted(score.items()): print("#", c, " ".join(f"{k}={v}" for k, v in sorted(s.items())))
    print("# circuits not tried for lack of time:", missed)


if __name__ == "__main__": main()
