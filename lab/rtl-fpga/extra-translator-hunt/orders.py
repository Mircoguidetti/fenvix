"""Every small pair of processes that share registers and wires, through front/check.py: who reads the old value and who the new one.

  python3 -I orders.py [options of packs.py]
Nothing here is random. A piece has a clocked process of two statements and another process of one; a group is the kind of the second process. Left out: a process that reads a wire after it has changed its source with =,
which is the error of findings/wire_after_blocking.sv."""
import itertools
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import packs  # noqa: E402

# x, y, z: registers; w, v: wires made of them; l: a latch or a wire that the second process drives; m: a memory. @: number of the piece
FIRST = ["x@ = a;", "x@ <= a;", "x@ = x@ + b;", "x@ <= x@ + w@;", "x@[3:0] <= y@[7:4];", "y@ = x@;", "y@ <= x@;", "y@ <= w@;", "y@ <= v@;", "y@ = w@ + y@;", "y@ <= l@;", "if (w@[0]) y@ <= a;", "if (x@[1]) x@ <= y@;", "m@[a[1:0]] <= x@;", "m@[x@[1:0]] <= w@;", "y@ <= m@[b[1:0]];",
         "if (a[2]) x@ = l@;", "{x@, y@} <= {y@, x@};"]
SECOND = ["l@ = x@ ^ b;", "l@ = w@;", "l@ = y@ + v@;", "l@ = m@[y@[1:0]];", "if (x@[0]) l@ = a;", "if (y@[1]) l@ = w@; else l@ = b;"]
GROUPS = {"comb": "always_comb begin l@ = 0; {} end", "latch": "always_latch begin if (b[3]) begin {} end end", "same_edge": "always @(posedge clk) begin {} end", "other_edge": "always @(negedge clk) begin {} end",
          "derived": "always @(posedge x@[7]) begin {} end", "gated": "wire g@ = clk & y@[0]; always @(posedge g@) begin {} end", "any_change": "always @(x@) begin {} end", "edges": "always @(posedge clk) begin z@ <= l@; end always @(negedge clk) begin {} end"}
WIRES = {"w@": "x@", "v@": "xy@"}


def known(a, b):
    """the second statement reads a wire that depends on what the first one writes with ="""
    changed = {"x"} if a.lstrip("if (a[2]) ").startswith("x@ =") else {"y"} if a.startswith("y@ =") else set()
    right = b.split("=", 1)[1] if not b.startswith("if") else b
    return "x" in changed and ("w@" in right or "v@" in right) or "y" in changed and "v@" in right


def pieces(group):
    for a, b in itertools.product(FIRST, repeat=2):
        if known(a, b) or known(b, a) and False: continue
        for c in SECOND: yield a, b, c


def circuit(top, group, some):
    ports = ", ".join(f"output logic [7:0] x{k}, y{k}, z{k}, l{k}" for k in range(len(some))); body = []
    for k, (a, b, c) in enumerate(some):
        second = GROUPS[group].format(c if group in ("comb", "latch") else c.replace("l@ =", "l@ <="))
        body.append(f"  logic [7:0] m@ [0:3]; wire [7:0] w@ = x@ + 8'd1, v@ = w@ ^ y@;\n  always @(posedge clk) begin {a} {b} end\n  {second}\n".replace("@(", "\1").replace("@", str(k)).replace("\1", "@("))
    return f"module {top}(input clk, input [7:0] a, b, {ports});\n" + "".join(body) + "endmodule\n"


if __name__ == "__main__": packs.main("orders", GROUPS, pieces, circuit, 8, show=" ".join)
