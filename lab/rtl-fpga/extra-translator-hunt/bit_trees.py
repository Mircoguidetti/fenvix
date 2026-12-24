"""Every small tree of single bits, through front/check.py: Verilator joins them into one mask and one comparison (V3Const.cpp, ConstBitOpTreeVisitor).

  python3 -I bit_trees.py [options of packs.py]      the groups are the widths of the vectors
Nothing here is random: all the triples (term, term, term) joined by &, | or ^, with every term in every place."""
import itertools
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import packs  # noqa: E402

WIDTHS = [7, 8, 16, 29, 32, 33, 40, 64, 70, 96]
# one bit each. W: width, T: its top bit, K: a middle bit; a: input, r: register, m: memory, f: field of a struct, s: with sign, n: a number of 4 bits
TERMS = ["a[0]", "a[1]", "~a[2]", "a[T]", "!a[K]", "r[0]", "~r[T]", "r[K]", "(a[4:3] == 2'b10)", "(a[6:5] != 2'b11)", "&r[3:1]", "~|a[T:T-2]", "^r[2:0]", "m[1][0]", "~m[1][T]", "f.v[K]", "(s < 0)", "a[n]", "1'(r >> 2)", "1'(a >> T)", "(c ? a[0] : r[1])", "c",
         "((a & (W'(1) << K)) != 0)", "((r | W'(6)) == ~W'(0))", "(a[3:0] == r[3:0])", "~(a[1] ^ r[1])"]
JOIN = {"and": "{0} & {1} & {2}", "or": "{0} | {1} | {2}", "xor": "{0} ^ {1} ^ {2}", "and_or": "{0} & ({1} | {2})", "or_and": "{0} | {1} & {2}", "xor_and": "{0} ^ ({1} & {2})", "not_and": "~({0} & {1}) & {2}", "mux": "({0} & {1}) | (~{0} & {2})",
        "wide_and": "{{{0}, {1}, {2}}} == 3'b111", "wide_or": "|{{{0}, {1}, {2}}}", "wide_xor": "^{{{0}, {1}, {2}}}", "logic": "{0} && ({1} || !({2}))"}


def trees(w):
    """[(join, terms)]; the terms that a vector of w bits does not have are left out"""
    for (k, (a, b, c)), join in itertools.product(enumerate(itertools.combinations(range(len(TERMS)), 3)), JOIN): yield join, ((a, b, c), (b, c, a), (c, a, b))[k % 3]   # each term comes in every place


def circuit(top, w, some):
    fill = lambda t: t.replace("W'", f"{w}'").replace("T-2", str(w - 3)).replace("T", str(w - 1)).replace("K", str(w // 2)).replace("a[n]", f"a[n % {w}]")   # noqa: E731
    out = "".join(f"  assign q[{k}] = {JOIN[j].format(*(fill(TERMS[t]) for t in ts))};\n" for k, (j, ts) in enumerate(some))
    return f"module {top}(input clk, c, input [{w - 1}:0] a, b, input [{max(4, w.bit_length()) - 1}:0] n, output [{len(some) - 1}:0] q);\n  logic [{w - 1}:0] r, m [0:3]; struct packed {{logic x; logic [{w - 1}:0] v; logic [2:0] y;}} f; wire signed [{w - 1}:0] s = a;\n" \
        f"  always_ff @(posedge clk) begin r <= b; m[n[1:0]] <= a; end\n  assign f = {{c, r ^ a, 3'b101}};\n{out}endmodule\n"


if __name__ == "__main__": packs.main("bit_trees", WIDTHS, trees, circuit, 64, show=lambda x: " ".join((x[0], *(TERMS[t] for t in x[1]))))
