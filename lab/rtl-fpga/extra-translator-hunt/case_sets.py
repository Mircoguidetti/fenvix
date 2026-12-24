"""Every small set of case items, through front/check.py: Verilator turns a case into tables, trees of ifs or masks (V3Case.cpp).

  python3 -I case_sets.py [options of packs.py]
Nothing here is random. The items are all the ordered pairs (or a third of the triples) of patterns of 3 digits 0, 1, ?; a group is a way to write them (see GROUPS)."""
import itertools
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import packs  # noqa: E402

DIGITS = ["".join(x) for x in itertools.product("01?", repeat=3)]
VALUES = ["8'h11 + a", "a ^ b", "{b[3:0], 4'h7}", "8'hc3"]
SELECT = "{a[1:0], b[0]}"


def items(some, label=lambda p: f"3'b{p}"): return " ".join(f"{label(p)}: q@ = {VALUES[k]};" for k, p in enumerate(some))


GROUPS = {   # name -> (how many patterns, are ? allowed, text; @: number of the piece)
    "casez": (2, True, lambda p: f"always_comb casez ({SELECT}) {items(p)} default: q@ = b; endcase"),
    "casez_before": (2, True, lambda p: f"always_comb begin q@ = b; casez ({SELECT}) {items(p)} endcase end"),
    "casez_three": (3, True, lambda p: f"always_comb casez ({SELECT}) {items(p)} default: q@ = b; endcase"),
    "casez_latch": (2, True, lambda p: f"always_latch casez ({SELECT}) {items(p)} endcase"),
    "casez_hold": (2, True, lambda p: f"always_ff @(posedge clk) casez ({SELECT}) {items(p).replace(' = ', ' <= ')} endcase"),
    "casez_hold_three": (3, True, lambda p: f"always_ff @(posedge clk) casez ({SELECT}) {items(p).replace(' = ', ' <= ')} endcase"),
    "inside": (2, True, lambda p: f"always_comb case ({SELECT}) inside {items(p)} default: q@ = b; endcase"),
    "case": (2, False, lambda p: f"always_comb case ({SELECT}) {items(p)} default: q@ = b; endcase"),
    "case_x": (2, True, lambda p: f"always_comb casex ({SELECT}) {items(p, lambda x: chr(51) + chr(39) + 'b' + x.replace('?', 'x'))} default: q@ = b; endcase"),
    "one_hot": (2, True, lambda p: "always_comb case (1'b1) " + " ".join(f"({SELECT} ==? 3'b{x}): q@ = {VALUES[k]};" for k, x in enumerate(p)) + " default: q@ = b; endcase"),
    "wide": (2, True, lambda p: "always_comb casez ({a, 60'h123456789abcdef, b}) " + items(p, lambda x: f"{{4'b?{x}, 4'b????, 60'h123456789abcdef, 8'b{x[::-1]}?????}}") + " default: q@ = b; endcase"),
    "list": (3, True, lambda p: f"always_comb casez ({SELECT}) 3'b{p[0]}, 3'b{p[1]}: q@ = {VALUES[0]}; 3'b{p[2]}: q@ = {VALUES[1]}; default: q@ = b; endcase"),
    "piece": (2, True, lambda p: f"always_comb begin q@ = b; casez ({SELECT}) 3'b{p[0]}: q@[3:0] = a[7:4]; 3'b{p[1]}: q@[6:2] = 5'h15; endcase end"),
}


def pieces(group):
    n, free, _ = GROUPS[group]; every = itertools.product(DIGITS if free else [d for d in DIGITS if "?" not in d], repeat=n)
    return [p for k, p in enumerate(every) if n < 3 or k % 3 == sum(p[0] == d for d in DIGITS[:9]) % 3]


def circuit(top, group, some):
    ports = ", ".join(f"output logic [7:0] q{k}" for k in range(len(some)))
    return f"module {top}(input clk, input [7:0] a, b, {ports});\n" + "".join("  " + GROUPS[group][2](p).replace("@(posedge", "\1").replace("@", str(k)).replace("\1", "@(posedge") + "\n" for k, p in enumerate(some)) + "endmodule\n"


if __name__ == "__main__": packs.main("case_sets", GROUPS, pieces, circuit, 40, show=lambda p: "/".join(p))
