"""One vector driven in three parts, in every way, through front/check.py: the second part reads the first one, the third reads both.

  python3 -I drivers.py [options of packs.py]
Nothing here is random. A group is the place of the three parts in the vector (210: the first part is the lowest); a piece is the kind of process that drives each part (see KINDS)."""
import itertools
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import packs  # noqa: E402

# D: the part driven, E: its value (4 bits, unsigned), S: its low half, T: its high half, F: the value to start from
KINDS = {
    "assign": "assign D = E;",
    "comb": "always_comb begin D = F; if (c) D = E; end",
    "star": "always @* begin D = E; if (d) D = ~D; end",
    "halves": "assign S = (E) & 4'h3; always_comb T = (E) >> 2;",
    "bits": "always_comb for (int i = 0; i < 4; i++) D[i] = 1'((E) >> (3 - i));",
    "long_loop": "always @* begin D = 0; for (int i = 0; i < 70; i++) if (l[i]) D = D ^ (E) ^ 4'(i); end",
    "task": "task tK@(output logic [3:0] o); o = E; if (c) o = o + 4'd1; endtask always @* tK@(D);",
    "instance": "part uK@(.i(E), .c(c), .o(D));",
    "register": "always_ff @(posedge clk) D <= E;",
    "latch": "always_latch if (d) D = E;",
}
GROUPS = {"".join(map(str, p)): p for p in itertools.permutations(range(3))}


KNOWN = ("comb", "long_loop")   # they write their part before they read another one: findings/comb_chain.sv, already found


def pieces(group): return ((a, b, c) for a in KINDS for b in KINDS for c in KINDS if b not in KNOWN and c not in KNOWN)


def circuit(top, group, some):
    place = GROUPS[group]; body = []
    for n, kinds in enumerate(some):
        text = ["  logic [11:0] x@;"]
        part = lambda k, high=3, low=0: f"x@[{place[k] * 4 + high}:{place[k] * 4 + low}]"   # noqa: E731
        values = ["a[3:0] + 4'd5", f"{part(0)} ^ b[3:0]", f"{part(1)} + {part(0)} + a[7:4]"]
        for k, kind in enumerate(kinds):
            s = KINDS[kind].replace("D[i]", f"x@[{place[k] * 4} + i]")
            for old, new in (("tK@", f"t{k}@"), ("uK@", f"u{k}@"), ("D", part(k)), ("E", values[k]), ("S", part(k, 1)), ("T", part(k, 3, 2)), ("F", f"b[{k + 3}:{k}]")): s = s.replace(old, new) if len(old) > 1 else re.sub(rf"\b{old}\b", lambda _: new, s)
            text.append(s)
        text.append(f"assign q@ = x@; assign s@ = x@[{n % 3 + 2} +: 7] + 7'd1;"); body.append("  " + "\n  ".join(text).replace("@(posedge", "\1").replace("@*", "\2").replace("@", str(n)).replace("\1", "@(posedge").replace("\2", "@*") + "\n")
    ports = ", ".join(f"output [11:0] q{k}, output [6:0] s{k}" for k in range(len(some)))
    return "module part(input [3:0] i, input c, output [3:0] o); assign o = c ? i : i + 4'd3; endmodule\n" + f"module {top}(input clk, c, d, input [7:0] a, b, input [69:0] l, {ports});\n" + "".join(body) + "endmodule\n"


if __name__ == "__main__": packs.main("drivers", GROUPS, pieces, circuit, 10, show=" ".join)
