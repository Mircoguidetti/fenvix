"""the clock generator of the repo without the two shapes already found (memories on two clocks, incomplete lists), longer circuits"""
import re, sys
sys.path.insert(0, "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front")
import gen_clocks as G
KINDS = [k for k in G.Circuit.KINDS if k not in ("memory", "short_list")] + ["divider", "choose", "latch", "gate", "reset"]
def module(name, r, n, clocks, known):
    old = G.Circuit.KINDS; G.Circuit.KINDS = KINDS
    try: t = G.module(name, r, n)
    finally: G.Circuit.KINDS = old
    t = re.sub(r"\bclk2\b", "ck1" if clocks > 1 else "clk", t).replace("input clk, input clk,", "input clk,"); return re.sub(r"\bclk\b", "ck0", t).replace("input ck0, input ck0,", "input ck0,")
