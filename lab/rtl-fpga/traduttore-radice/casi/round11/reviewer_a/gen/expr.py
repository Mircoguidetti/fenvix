"""expr: 30 expressions for each circuit, operands of any width up to 140 bits, signed or not, positions and amounts of any width, on wires and on registers"""
import random


class E:
    def __init__(s, r):
        s.r = r; s.v = []   # (name, width, signed)
        for i in range(7): w = r.choice([1, 2, 3, 5, 7, 8, 9, 15, 16, 17, 24, 31, 32, 33, 40, 47, 63, 64, 65, 70, 95, 96, 97, 128, 129, 140]); s.v.append((f"i{i}", w, r.random() < .4))

    def leaf(s):
        r = s.r; k = r.random()
        if k < .75: return r.choice(s.v)[0]
        if k < .9:
            w = r.choice([1, 3, 4, 8, 16, 31, 32, 33, 64, 65, 100]); return f"{w}'{r.choice(['', 's'])}h{r.choice([r.getrandbits(w), (1 << w) - 1, 1 << w - 1, 0, 1]):x}"
        return str(r.choice([0, 1, 2, 7, 31, 32, 33, 63, 64, 100, -1, -5]))

    def sel(s):
        r = s.r; n, w, _ = r.choice(s.v)
        if w == 1: return n
        k = r.random()
        if k < .3: lo = r.randrange(w); hi = r.randrange(lo, w); return f"{n}[{hi}:{lo}]"
        if k < .55: return f"{n}[{r.choice([x for x, _, sg in s.v if not sg] or ['i0[0]'])} % {w}]"
        m = r.randrange(1, min(w, 40) + 1); u = [x for x, _, sg in s.v if not sg] or ["i0[0]"]; b = f"{r.choice(u)} % {w - m + 1}"; return f"{n}[{b} +: {m}]" if r.random() < .7 else f"{n}[({b}) + {m - 1} -: {m}]"

    def x(s, d=0):
        r = s.r; k = r.random()
        if d > 2 or k < .16: return s.leaf()
        if k < .28: return s.sel()
        a = s.x(d + 1)
        if k < .6: return f"({a} {r.choice(['+', '-', '*', '&', '|', '^', '~^', '+', '-', '/', '%'])} {s.x(d + 1)})"
        if k < .72: return f"({a} {r.choice(['<<', '>>', '>>>', '<<<', '>>>'])} {r.choice([s.leaf(), s.leaf(), str(r.randrange(0, 70))])})"
        if k < .8: return f"({a} {r.choice(['<', '<=', '>', '>=', '==', '!=', '===', '!==', '&&', '||'])} {s.x(d + 1)})"
        if k < .86: return f"({a} ? {s.x(d + 1)} : {s.x(d + 1)})"
        if k < .91: return f"({r.choice(['~', '-', '!', '&', '|', '^', '~&', '~|', '~^', '+'])}{a if a[0] not in '-+~&|^!' else '(' + a + ')'})"
        if k < .94: return f"{{{a}, {s.leafw()}}}" if not a.lstrip('-').isdigit() else a
        if k < .96: return f"{{{r.randrange(1, 4)}{{{s.leafw()}}}}}"
        if k < .98: return f"{r.choice(['$signed', '$unsigned'])}({a})"
        return r.choice([f"{r.choice([4, 9, 33, 66])}'({a})", f"$countones({s.leafw()})", f"$clog2({s.leafw()})", f"{{<<{r.choice(['', '3', '8'])}{{{s.leafw()}}}}}" if False else f"$onehot({s.leafw()})"])

    def leafw(s): return s.r.choice(s.v)[0]


def module(name, r):
    s = E(r); outs = []; body = []
    for j in range(26):
        w = r.choice([1, 4, 8, 16, 31, 32, 33, 48, 64, 65, 80, 128, 135]); sg = r.random() < .3; reg = r.random() < .35
        outs.append(f"output {'reg ' if reg else ''}{'signed ' if sg else ''}[{w - 1}:0] o{j}"); e = s.x()
        body.append(f"  always @(posedge clk) o{j} <= {e};" if reg else f"  assign o{j} = {e};")
    ins = ", ".join(f"input {'signed ' if sg else ''}[{w - 1}:0] {n}" for n, w, sg in s.v)
    return f"module {name}(input clk, {ins}, {', '.join(outs)});\n" + "\n".join(body) + "\nendmodule\n"
