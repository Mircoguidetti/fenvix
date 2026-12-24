"""Every small shape of statements (assignments, if, if-else, jumps), in every kind of process, through front/check.py.

  python3 -I shapes.py [options of packs.py]
Nothing here is random: all the shapes of 1 to 5 statements, or of 6 in the groups that end with _6. Each one has its own process and its own output."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import packs  # noqa: E402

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
    "comb_own": (False, lambda S: f"always_comb begin q@ = a; {S(blocking('q@')).replace('c[', 'q@[')} end"),   # _own: the conditions are bits of what the process writes
    "two_own": (False, lambda S: f"logic [7:0] t@; always @(posedge clk) begin t@ = b; {S(two('q@', 't@')).replace('c[', 't@[')} end"),
    "edge_own": (False, lambda S: f"always_ff @(posedge clk) begin {S(later('q@')).replace('c[', 'q@[')} q@[7:6] <= q@[1:0] ^ a[1:0]; end"),
    "memory_own": (False, lambda S: f"logic [7:0] m@ [0:1]; always @(posedge clk) begin m@[a[0]] = b; {S(blocking('m@[a[1]]')).replace('c[', 'm@[1][')} q@ <= m@[0]; end"),
    "return": (True, lambda S: f"function automatic [7:0] f@(input [7:0] a, b, input [7:0] c); f@ = b; {S(blocking('f@'), 'return f@')} f@ = f@ ^ 8'h3c; endfunction assign q@ = f@(a, b, c);"),
    "return_edge": (True, lambda S: f"function automatic [7:0] f@(input [7:0] a, b, input [7:0] c); f@ = b; {S(blocking('f@'), 'return f@')} f@ = f@ ^ 8'h3c; endfunction always_ff @(posedge clk) q@ <= f@(a, q@, c);"),
    "disable": (True, lambda S: f"always_comb begin q@ = a; begin : p@ {S(blocking('q@'), 'disable p@')} q@ = q@ ^ 8'h3c; end q@ = q@ + b; end"),
    "disable_edge": (True, lambda S: f"always_ff @(posedge clk) begin : p@ {S(later('q@'), 'disable p@')} q@[0] <= ^b; end"),
    "break": (True, lambda S: f"always_comb begin q@ = a; for (int i = 0; i < 3; i++) begin {S(blocking('q@'), 'break').replace('c[', 'c[i+')} q@ = q@ ^ 8'h3c; end end"),
    "continue": (True, lambda S: f"always_comb begin q@ = a; for (int i = 0; i < 3; i++) begin {S(blocking('q@'), 'continue').replace('c[', 'c[i+')} q@ = q@ ^ 8'h3c; end end"),
    "break_long": (True, lambda S: f"always_comb begin q@ = a; for (int i = 0; i < 70; i++) begin {S(blocking('q@'), 'break').replace('c[', 'l[i+')} q@ = q@ ^ 8'h3c; end end"),
    "break_edge": (True, lambda S: f"always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) begin {S(later('q@'), 'break').replace('c[', 'c[i+')} q@[1] <= q@[7]; end end"),
}


def circuit(top, group, some):
    make = KINDS[group.removesuffix("_6")][1]
    body = ["  " + make(lambda assign, jump="", s=s: text(s, assign, jump, [0, 0])).replace("@(posedge", "\1").replace("@", str(k)).replace("\1", "@(posedge") + "\n" for k, s in enumerate(some)]
    ports = ", ".join(f"output logic [7:0] q{k}" for k in range(len(some)))
    return f"module {top}(input clk, r, input [7:0] a, b, c, input [79:0] l, {ports});\n" + "".join(body) + "endmodule\n"


def pieces(group):
    jumps = KINDS[group.removesuffix("_6")][0]
    return [s for n in ([6] if group.endswith("_6") else range(1, 6)) for s in lists(n, jumps) if count(s, "if") and count(s, "A") and (not jumps or count(s, "J"))]


def show(s): return "".join(x if isinstance(x, str) else f"if({show(x[1])})" + (f"else({show(x[2])})" if x[0] == "e" else "") for x in s)


GROUPS = [*KINDS, *(f"{k}_6" for k in KINDS)]


if __name__ == "__main__": packs.main("shapes", GROUPS, pieces, circuit, 12, show=show, resets=("reset", "reset_6"))
