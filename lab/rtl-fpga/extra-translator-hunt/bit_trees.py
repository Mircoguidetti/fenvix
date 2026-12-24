"""Every small tree of single bits, through front/check.py: Verilator joins them into one mask and one comparison (V3Const.cpp, ConstBitOpTreeVisitor).

  python3 -I bit_trees.py [-j PROCESSES] [-w WIDTH,...] [-s SECONDS] [-p PART/PARTS] [-hold or -Os] [-o TABLE]
Nothing here is random: all the triples (term, term, term) joined by &, | or ^, for vectors of WIDTH bits. PACK trees with an output each make a circuit; when a circuit is not
plainly equal its trees are tried again one by one, and only those verdicts are printed (not "two answers": there the translator does warn). -hold and -Os: see run.py."""
import argparse
import concurrent.futures
import itertools
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import run  # noqa: E402

PACK = 64
OUTCOMES = [o for o, _ in run.OUTCOMES] + ["slow", "broken"]
WIDTHS = [7, 8, 16, 29, 32, 33, 40, 64, 70, 96]
# one bit each. W: width, T: its top bit, K: a middle bit; a: input, r: register, m: memory, f: field of a struct, s: with sign, n: a number of 4 bits
TERMS = ["a[0]", "a[1]", "~a[2]", "a[T]", "!a[K]", "r[0]", "~r[T]", "r[K]", "(a[4:3] == 2'b10)", "(a[6:5] != 2'b11)", "&r[3:1]", "~|a[T:T-2]", "^r[2:0]", "m[1][0]", "~m[1][T]", "f.v[K]", "(s < 0)", "a[n]", "1'(r >> 2)", "1'(a >> T)", "(c ? a[0] : r[1])", "c",
         "((a & (W'(1) << K)) != 0)", "((r | W'(6)) == ~W'(0))", "(a[3:0] == r[3:0])", "~(a[1] ^ r[1])"]
JOIN = {"and": "{0} & {1} & {2}", "or": "{0} | {1} | {2}", "xor": "{0} ^ {1} ^ {2}", "and_or": "{0} & ({1} | {2})", "or_and": "{0} | {1} & {2}", "xor_and": "{0} ^ ({1} & {2})", "not_and": "~({0} & {1}) & {2}", "mux": "({0} & {1}) | (~{0} & {2})",
        "wide_and": "{{{0}, {1}, {2}}} == 3'b111", "wide_or": "|{{{0}, {1}, {2}}}", "wide_xor": "^{{{0}, {1}, {2}}}", "logic": "{0} && ({1} || !{2})"}


def trees(w):
    """[(join, terms)]; the terms that a vector of w bits does not have are left out"""
    for (k, (a, b, c)), join in itertools.product(enumerate(itertools.combinations(range(len(TERMS)), 3)), JOIN): yield join, ((a, b, c), (b, c, a), (c, a, b))[k % 3]   # each term comes in every place


def circuit(top, w, some):
    fill = lambda t: t.replace("W'", f"{w}'").replace("T-2", str(w - 3)).replace("T", str(w - 1)).replace("K", str(w // 2)).replace("a[n]", f"a[n % {w}]")   # noqa: E731
    out = "".join(f"  assign q[{k}] = {JOIN[j].format(*(fill(TERMS[t]) for t in ts))};\n" for k, (j, ts) in enumerate(some))
    return f"module {top}(input clk, c, input [{w - 1}:0] a, b, input [{max(4, w.bit_length()) - 1}:0] n, output [{len(some) - 1}:0] q);\n  logic [{w - 1}:0] r, m [0:3]; struct packed {{logic x; logic [{w - 1}:0] v; logic [2:0] y;}} f; wire signed [{w - 1}:0] s = a;\n" \
        f"  always_ff @(posedge clk) begin r <= b; m[n[1:0]] <= a; end\n  assign f = {{c, r ^ a, 3'b101}};\n{out}endmodule\n"


def check(name, w, some):
    folder = os.path.join(run.OUT, "bit_trees"); os.makedirs(folder, exist_ok=True); path = os.path.join(folder, name + ".sv")
    with open(path, "w") as h: h.write(circuit(name, w, some))
    return run.judge(("bit_trees", name, "-", "clk=2", path))[5:]


def job(w, number, some, end):
    if time.time() > end: return None
    outcome, line = check(f"bits_{w}_{number}", w, some)
    if outcome == "equal": return [(x, "equal", "") for x in some]
    out = [(x, *check(f"bits_{w}_{number}_{k}", w, [x])) for k, x in enumerate(some)]
    if outcome not in {o for _, o, _ in out}: out.append(("pack", outcome, line))   # no tree does it alone: the pack is the circuit to look at
    return out


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("-j", type=int, default=4); ap.add_argument("-w", default=",".join(map(str, WIDTHS))); ap.add_argument("-s", type=float, default=1e9); ap.add_argument("-p", default="0/1")
    ap.add_argument("-hold", action="store_true"); ap.add_argument("-Os", action="store_true"); ap.add_argument("-o"); o = ap.parse_args()
    judge = "-hold" if o.hold else "-Os" if o.Os else ""; end = time.time() + o.s; part, parts = map(int, o.p.split("/")); lines = []
    if judge: run.other_judge(judge)
    with concurrent.futures.ThreadPoolExecutor(o.j) as pool:
        for w in map(int, o.w.split(",")):
            every = list(trees(w)); packs = [every[k::(len(every) + PACK - 1) // PACK] for k in range((len(every) + PACK - 1) // PACK)]; score, missed = {}, 0
            for f in concurrent.futures.as_completed([pool.submit(job, w, k, p, end) for k, p in enumerate(packs) if k % parts == part]):
                if f.result() is None: missed += 1; continue
                for x, outcome, line in f.result():
                    score[outcome] = score.get(outcome, 0) + 1
                    if outcome not in ("equal", "two answers"): print(f"{w}\t{x if x == 'pack' else (x[0], *(TERMS[t] for t in x[1]))}\t{outcome}\t{line[:300]}", flush=True)
            print("#", w, f"trees={len(every)}", " ".join(f"{k}={v}" for k, v in sorted(score.items())), f"circuits not tried={missed}", flush=True)
            lines.append("\t".join([str(w), judge or "normal", o.p, *(str(score.get(k, 0)) for k in OUTCOMES), str(missed)]))
    if o.o:
        new = not os.path.exists(o.o)
        with open(o.o, "a") as h: h.write(("\t".join(["width", "judge", "part", *OUTCOMES, "circuits not tried"]) + "\n" if new else "") + "".join(x + "\n" for x in lines))


if __name__ == "__main__": main()
