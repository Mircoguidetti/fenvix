"""Every small shape of statements (assignments, if, if-else, jumps), in every kind of process, through front/check.py.

  python3 -I shapes.py [-j PROCESSES] [-n SIZE] [-k KIND,...] [-s SECONDS] [-p PART/PARTS] [-hold or -Os] [-o TABLE]
Nothing here is random. A shape of size N has N statements; all of them up to SIZE are tried. PACK shapes, each one with its own process and its own output, make a circuit; when
a circuit is not plainly equal its shapes are tried again one by one, and only those verdicts are printed (not "two answers": there the translator does warn). -hold and -Os: see run.py. -o adds a line for each kind to TABLE."""
import argparse
import concurrent.futures
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import run  # noqa: E402

PACK = 12
OUTCOMES = [o for o, _ in run.OUTCOMES] + ["slow", "broken"]
# A: an assignment, J: a jump, (i S): an if, (e S S): an if with an else. The conditions are c[0], c[1]... in the order of the text


def lists(n, jump):
    """the lists of statements of n statements; nothing comes after a jump"""
    if n == 0: yield (); return
    for k in range(1, n + 1):
        for first in one(k, jump):
            if first == "J" and k < n: continue
            for rest in lists(n - k, jump): yield (first, *rest)


def one(n, jump):
    if n == 1: yield "A"
    if n == 1 and jump: yield "J"
    if n > 1:
        for body in lists(n - 1, jump): yield ("i", body)
        for k in range(1, n - 1):
            for a in lists(k, jump):
                for b in lists(n - 1 - k, jump): yield ("e", a, b)


def count(s, what): return sum((x == what) if isinstance(x, str) else (what == "if") + sum(count(y, what) for y in x[1:]) for x in s)


def text(s, assign, jump, seen):
    """the statements of the shape s; assign(k) is the k-th assignment, seen counts the assignments and the conditions"""
    out = []
    for x in s:
        if x == "A": out.append(assign(seen[0])); seen[0] += 1
        elif x == "J": out.append(jump + ";")
        else:
            c = seen[1]; seen[1] += 1
            out.append(f"if (c[{c}]) begin {text(x[1], assign, jump, seen)} end" + (f" else begin {text(x[2], assign, jump, seen)} end" if x[0] == "e" else ""))
    return " ".join(out)


# every assignment depends on the ones before it, in a different way, so that a wrong path gives another value
def blocking(v): return lambda k: (f"{v} = {v} * 3 + {k + 1};", f"{v}[3:0] = {v}[7:4] ^ 4'd{k + 5};", f"{v} = {{{v}[4:0], a[2:0]}} - 8'd{k};")[k % 3]
def plain(v): return lambda k: (f"{v} = a + 8'd{k + 1};", f"{v}[3:0] = b[3:0] ^ 4'd{k + 5};", f"{v}[7:2] = a[5:0] - 6'd{k};")[k % 3]
def later(v): return lambda k: (f"{v} <= {v} * 3 + {k + 1};", f"{v}[3:0] <= {v}[7:4] ^ 4'd{k + 5};", f"{v} <= {{{v}[4:0], a[2:0]}} - 8'd{k};")[k % 3]
def two(v, t): return lambda k: (f"{t} = {t} + a + {k};", f"{v} = {t} ^ {v};", f"{t}[5:2] = {v}[3:0] - 4'd{k};")[k % 3]


KINDS = {   # name -> (does it have jumps, the text of a process; @: number of the shape, S(assign, jump): its statements)
    "comb": (False, lambda S: f"always_comb begin q@ = a; {S(blocking('q@'))} end"),
    "comb_two": (False, lambda S: f"logic [7:0] t@; always_comb begin t@ = b; q@ = a; {S(two('q@', 't@'))} q@ = q@ + t@; end"),
    "latch": (False, lambda S: f"always_latch begin {S(plain('q@'))} end"),
    "edge": (False, lambda S: f"always_ff @(posedge clk) begin {S(later('q@'))} end"),
    "edge_blocking": (False, lambda S: f"always @(posedge clk) begin : p@ logic [7:0] t; t = b; {S(two('q@', 't'))} q@ = q@ - t; end"),
    "reset": (False, lambda S: f"always_ff @(posedge clk or negedge r) if (!r) q@ <= 8'h{{@}}; else begin {S(later('q@'))} end".replace("{@}", "5a")),
    "return": (True, lambda S: f"function automatic [7:0] f@(input [7:0] a, b, input [7:0] c); f@ = b; {S(blocking('f@'), 'return f@')} f@ = f@ ^ 8'h3c; endfunction assign q@ = f@(a, b, c);"),
    "return_edge": (True, lambda S: f"function automatic [7:0] f@(input [7:0] a, b, input [7:0] c); f@ = b; {S(blocking('f@'), 'return f@')} f@ = f@ ^ 8'h3c; endfunction always_ff @(posedge clk) q@ <= f@(a, q@, c);"),
    "disable": (True, lambda S: f"always_comb begin q@ = a; begin : p@ {S(blocking('q@'), 'disable p@')} q@ = q@ ^ 8'h3c; end q@ = q@ + b; end"),
    "disable_edge": (True, lambda S: f"always_ff @(posedge clk) begin : p@ {S(later('q@'), 'disable p@')} q@[0] <= ^b; end"),
    "break": (True, lambda S: f"always_comb begin q@ = a; for (int i = 0; i < 3; i++) begin {S(blocking('q@'), 'break').replace('c[', 'c[i+')} q@ = q@ ^ 8'h3c; end end"),
    "continue": (True, lambda S: f"always_comb begin q@ = a; for (int i = 0; i < 3; i++) begin {S(blocking('q@'), 'continue').replace('c[', 'c[i+')} q@ = q@ ^ 8'h3c; end end"),
    "break_long": (True, lambda S: f"always_comb begin q@ = a; for (int i = 0; i < 70; i++) begin {S(blocking('q@'), 'break').replace('c[', 'l[i+')} q@ = q@ ^ 8'h3c; end end"),
    "break_edge": (True, lambda S: f"always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) begin {S(later('q@'), 'break').replace('c[', 'c[i+')} q@[1] <= q@[7]; end end"),
}


def circuit(top, kind, shapes):
    body = []
    for k, s in enumerate(shapes): body.append("  " + KINDS[kind][1](lambda assign, jump="", s=s: text(s, assign, jump, [0, 0])).replace("@(posedge", "\1").replace("@", str(k)).replace("\1", "@(posedge") + "\n")
    ports = ", ".join(f"output logic [7:0] q{k}" for k in range(len(shapes)))
    return f"module {top}(input clk, r, input [7:0] a, b, c, input [79:0] l, {ports});\n" + "".join(body) + "endmodule\n"


def check(name, kind, shapes):
    folder = os.path.join(run.OUT, "shapes"); os.makedirs(folder, exist_ok=True); path = os.path.join(folder, name + ".sv")
    with open(path, "w") as h: h.write(circuit(name, kind, shapes))
    return run.judge(("shapes", name, "r" if kind == "reset" else "-", "clk=2", path))[5:]


def job(kind, number, shapes, end):
    if time.time() > end: return None
    outcome, line = check(f"{kind}_{number}", kind, shapes)
    if outcome == "equal" and "NOTE" not in line: return [(s, "equal", "") for s in shapes]
    out = [(s, *check(f"{kind}_{number}_{k}", kind, [s])) for k, s in enumerate(shapes)]
    if outcome not in {o for _, o, _ in out} | {"equal"}: out.append(("pack", outcome, line))   # none of its shapes does it alone: the pack is the circuit to look at
    return out


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("-j", type=int, default=4); ap.add_argument("-n", type=int, default=5); ap.add_argument("-k", default=",".join(KINDS)); ap.add_argument("-s", type=float, default=1e9)
    ap.add_argument("-p", default="0/1"); ap.add_argument("-hold", action="store_true"); ap.add_argument("-Os", action="store_true"); ap.add_argument("-o"); o = ap.parse_args()
    judge = "-hold" if o.hold else "-Os" if o.Os else ""; end = time.time() + o.s; part, parts = map(int, o.p.split("/")); lines = []
    if judge: run.other_judge(judge)
    with concurrent.futures.ThreadPoolExecutor(o.j) as pool:
        for kind in o.k.split(","):
            jumps = KINDS[kind][0]; shapes = [s for n in range(1, o.n + 1) for s in lists(n, jumps) if count(s, "if") and count(s, "A") and (not jumps or count(s, "J")) and count(s, "if") <= 5]
            packs = [shapes[k:k + PACK] for k in range(0, len(shapes), PACK)][part::parts]; score, missed = {}, 0
            for f in concurrent.futures.as_completed([pool.submit(job, kind, k * parts + part, p, end) for k, p in enumerate(packs)]):
                if f.result() is None: missed += 1; continue
                for s, outcome, line in f.result():
                    noted = outcome == "equal" and "NOTE" in line; score[outcome] = score.get(outcome, 0) + 1
                    if outcome not in ("equal", "two answers"): print(f"{kind}\t{s}\t{outcome}\t{line[:300]}", flush=True)
                    if noted: score["(with a note)"] = score.get("(with a note)", 0) + 1
            print("#", kind, f"shapes={len(shapes)}", " ".join(f"{k}={v}" for k, v in sorted(score.items())), f"circuits not tried={missed}", flush=True)
            lines.append("\t".join([kind, judge or "normal", str(o.n), o.p, *(str(score.get(k, 0)) for k in OUTCOMES), str(missed)]))
    if o.o:
        new = not os.path.exists(o.o)
        with open(o.o, "a") as h: h.write(("\t".join(["kind", "judge", "size", "part", *OUTCOMES, "circuits not tried"]) + "\n" if new else "") + "".join(x + "\n" for x in lines))


if __name__ == "__main__": main()
