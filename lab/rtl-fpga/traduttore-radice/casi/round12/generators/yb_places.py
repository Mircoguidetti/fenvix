"""positions: vectors and arrays that begin anywhere and go up or down, read and written at places worked out in many ways; the text is one that Icarus reads too"""
import random
def make(n, r):
    d, b, o = [], [], []
    ivs = [("i", 3, 0), ("j", 4, 0), ("s", 3, 1), ("t", 4, 1), ("ri", 3, 0), ("rs", 4, 1), ("k", 6, 0)]
    def ix(deep=1):
        v, w, sg = r.choice(ivs); K = r.randrange(1, 9); x = r.random()
        if x < .3: return v
        if x < .42: return f"{v} + {K}"
        if x < .5: return f"{v} - {K}"
        if x < .56: return f"{K} - {v}"
        if x < .62: return f"{v} + {w}'d{K % (1 << w)}"
        if x < .67: return f"{v} + {w}'sd{K % (1 << w - 1)}"
        if x < .71: return f"-{v}"
        if x < .75: return f"{v} * 2"
        if x < .79: return f"{{{v}, 1'b{r.randrange(2)}}}"
        if x < .83: return f"$signed({v})"
        if x < .86: return f"$unsigned({v})"
        if x < .9: return f"({r.choice(['e', 'f'])} ? {v} : {r.choice(ivs)[0]})"
        if x < .93: return f"{v}[{w-1}:1]"
        if x < .96: return f"({v} >> 1)"
        return f"({v} ^ {r.choice(ivs)[0]})"
    full = ix
    for q in range(1):
        one = r.random() < .5; calls = [0]
        def ix(full=full, one=one, calls=calls): calls[0] += 1; return full() if (calls[0] == 1) == one else "h"
        lo = r.choice([0, 0, 1, 2, -1, -4, -3, 5]); W = r.choice([8, 16, 16, 24, 40, 70]); lo = r.choice([0, 1, -8, -8, -16, -9, 3]); hi = lo + W - 1; up = r.random() < .4; rg = f"[{lo}:{hi}]" if up else f"[{hi}:{lo}]"; sg = r.choice(["", "", "signed "])
        kind = r.choice(["v", "v", "v", "m", "p", "mv"]); y = f"y{q}"; e = r.choice(["e", "f", "(i < 5)", "(s > -2)"])
        w = r.choice([1, 1, 2, 3]); src = r.choice(["a", "c", "{a, c}"])
        sel = lambda v: f"{v}[{ix()}]" if w == 1 else f"{v}[{ix()} {r.choice(['+:', '-:'])} {w}]"
        if kind == "v":
            d.append(f"  reg {sg}{rg} v{q};"); b.append(f"  always @(posedge clk) begin if ({e}) v{q} <= {{{(W + 7)//8}{{a}}}}; {r.choice(['', 'else '])}{sel(f'v{q}')} <= {src}; end")
            o.append((y, w)); b.append(f"  assign {y} = {sel(f'v{q}')};")
        elif kind in ("m", "mv"):
            M = r.choice([16, 24, 32]); l2 = r.choice([-8, -8, -16, 0, 1, -4]); rm = r.choice([f"[{l2}:{l2+M-1}]", f"[{l2+M-1}:{l2}]"]); wr = r.choice(["[7:0]", "[0:7]", "[8:1]"])
            d.append(f"  reg {sg}{wr} m{q} {rm};"); lane = f"m{q}[{ix()}]" + (f"[{ix()}]" if kind == "mv" else ""); b.append(f"  always @(posedge clk) if ({e}) {lane} <= {src};")
            o.append((y, 8)); b.append(f"  assign {y} = m{q}[{ix()}]{r.choice(['', '', f'[{ix()}]'])};")
        else:
            M = r.choice([8, 16, 24]); l2 = r.choice([0, 1, -8, -4, -16]); rm = r.choice([f"[{l2}:{l2+M-1}]", f"[{l2+M-1}:{l2}]"]); wr = r.choice(["[3:0]", "[0:3]", "[4:1]", "[1:-2]"])
            d.append(f"  reg {rm}{wr} p{q};"); b.append(f"  always @(posedge clk) if ({e}) p{q}[{ix()}] <= {src};")
            o.append((y, 4)); b.append(f"  assign {y} = p{q}[{ix()}]{r.choice(['', f'[{ix()}]'])};")
    return f"""module {n}(input clk, input e, f, input [2:0] i, input [3:0] j, input signed [2:0] s, input signed [3:0] t, input [5:0] k, input [7:0] a, c{''.join(f', output [{w-1}:0] {y}' for y, w in o)});
  reg [2:0] ri; reg signed [3:0] rs; integer h; always @(posedge clk) h <= a[7:4] - 4; always @(posedge clk) begin ri <= i ^ j; rs <= t; end
""" + "\n".join(d + b) + "\nendmodule\n"
