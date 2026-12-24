"""Two clocked processes that write two different parts of one variable, in every small way, through front/check.py.

  python3 -I two_writers.py [options of packs.py]
Nothing here is random. A piece is the variable, how each process writes its own part and what it writes: an input (free) or something made of the part of the other process (cross).
A group is the second clock."""
import itertools
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import packs  # noqa: E402

# declaration, a piece of the part h (0 or 1) chosen by i (0 or 1), the whole part h if it has a name, width of a piece
VARIABLES = {
    "bits": ("logic [3:0] x@;", "x@[{h}*2+{i}]", 1), "nibbles": ("logic [15:0] x@;", "x@[({h}*2+{i})*4 +: 4]", 4), "packed": ("logic [3:0][3:0] x@;", "x@[{h}*2+{i}]", 4), "array": ("logic [3:0] x@ [0:3];", "x@[{h}*2+{i}]", 4),
    "wide": ("logic [279:0] x@;", "x@[({h}*2+{i})*70 +: 70]", 70), "struct_array": ("struct packed {{ logic k; logic [3:0] d; }} x@ [0:3];", "x@[{h}*2+{i}].d", 4), "array_2d": ("logic [3:0] x@ [0:1][0:1];", "x@[{h}][{i}]", 4),
}
# P0, P1: the two pieces of the part; PD: the one chosen by an input; V: the value
FORMS = {
    "later": "P0 <= V;", "later_if": "if (b[0]) P0 <= V;", "later_twice": "P0 <= V; if (b[1]) P0 <= ~V;", "later_index": "PD <= V;", "later_index_over": "P1 <= V; PD <= ~V;", "later_loop": "for (int i = 0; i < 2; i++) PI <= V ^ i;",
    "later_add": "P0 <= P0 + V;", "now": "P0 = V;", "now_index": "PD = V;", "now_add": "P0 = P0 + V; P1 = P0;", "now_loop": "for (int i = 0; i < 2; i++) if (b[i]) PI = V;",
}
GROUPS = {"same_edge": "posedge clk", "other_edge": "negedge clk", "clock2": "posedge ck2", "clock2_together": "posedge ck2", "reset_too": "posedge clk or negedge r"}
CLOCKS = {"clock2": "clk=2,ck2=6@1", "clock2_together": "clk=2,ck2=4"}


def pieces(group): return (p for p in itertools.product(VARIABLES, FORMS, ("free", "cross"), FORMS, ("free", "cross")) if p[1][:3] == p[3][:3])   # = in one process and <= in the other: always stopped with a message (86 of 86 tried)


def process(edge, variable, form, value, h):
    _, name, width = VARIABLES[variable]; part = lambda half, i: name.format(h=half, i=i)   # noqa: E731
    v = f"({width}'({'a' if h else 'b'})" + (f" ^ {part(1 - h, 'b[2]' if h else 0)})" if value == "cross" else ")")
    s = FORMS[form]
    for old, new in (("P0", part(h, 0)), ("P1", part(h, 1)), ("PD", part(h, "a[0]")), ("PI", part(h, "i")), ("V", v)): s = re.sub(rf"\b{old}\b", lambda _: new, s)
    return f"always @({edge}) begin {s} end"


def circuit(top, group, some):
    body, ports = [], []
    for n, (variable, f0, v0, f1, v1) in enumerate(some):
        _, name, width = VARIABLES[variable]; ports.append(f"output [{4 * width - 1}:0] q{n}"); r = " or negedge r" if group == "reset_too" else ""
        text = [VARIABLES[variable][0].replace("{{", "{").replace("}}", "}"), process("posedge clk", variable, f0, v0, 0), process(GROUPS[group], variable, f1, v1, 1).replace("begin ", "if (!r) begin " + " ".join(f"{name.format(h=1, i=i)} <= 0;" for i in (0, 1)) + " end else begin " if r and "=" in FORMS[f1] and "<=" in FORMS[f1] else "begin ", 1),
                f"assign q{n} = {{" + ", ".join(name.format(h=h, i=i) for h in (0, 1) for i in (0, 1)) + "};"]
        body.append("  " + "\n  ".join(t.replace("x@", f"x{n}") for t in text) + "\n")
    return f"module {top}(input clk, ck2, r, input [69:0] a, b, {', '.join(ports)});\n" + "".join(body) + "endmodule\n"


if __name__ == "__main__": packs.main("two_writers", GROUPS, pieces, circuit, 8, show=" ".join, resets=("reset_too",), clocks=CLOCKS)
