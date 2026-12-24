"""wild: processes with event lists of any kind (edges of any signal of one bit, both edges, iff), bodies made at random without the usual shape of a reset,
variables with = and <= in the same process, latches, wires; every variable goes out"""
import random

W = 4


class G:
    def __init__(s, r, loops=0.0, clocks=1):
        s.r, s.bits, s.words, s.lines, s.n, s.loops = r, ["en", "sel", "rst_n"], ["d", "e"], [], 0, loops
        s.clk = ["clk"] * 4 + (["clk2"] * 2 if clocks > 1 else []); s.outs = []; s.later_words = []

    def bit(s, d=0):
        r = s.r; k = r.random()
        if k < .4: return r.choice(s.bits)
        if k < .6: return f"{r.choice(s.words)}[{r.randrange(W)}]"
        if k < .68: return f"(^{r.choice(s.words)})"
        if k < .75: return f"({r.choice(s.words)} {r.choice(['==', '<', '!=', '>='])} {r.choice([*s.words, f'4{chr(39)}d{r.randrange(16)}'])})"
        if k < .8: return f"{r.choice(s.words)}[{r.choice(s.words)}[1:0]]"
        if d > 1: return r.choice(s.bits)
        if k < .9: return f"({s.bit(d + 1)} {r.choice('&|^')} {s.bit(d + 1)})"
        return f"(~{s.bit(d + 1)})"

    def word(s, d=0, own=()):
        r = s.r; k = r.random(); w = [*s.words, *own, *own]
        if k < .3 or d > 1: return r.choice(w)
        if k < .4: return f"4'd{r.randrange(16)}"
        if k < .65: return f"({s.word(d + 1, own)} {r.choice(['+', '-', '^', '&', '|'])} {s.word(d + 1, own)})"
        if k < .75: return f"({s.bit(1)} ? {s.word(d + 1, own)} : {s.word(d + 1, own)})"
        if k < .82: return f"{{{r.choice(w)}[{r.randrange(1, 4)}:1], {', '.join(s.bit(1) for _ in range(1))}, 2'b{r.choice(['01', '10', '00'])}}}[3:0]" if False else f"{{{r.choice(w)}[2:0], {s.bit(1)}}}"
        if k < .9: return f"({r.choice(w)} {r.choice(['<<', '>>', '>>>'])} {r.choice(w)}[{r.choice(['1:0', '2:0', '0'])}])"
        return f"(~{r.choice(w)})"

    def stmt(s, own, d=0):
        r = s.r; k = r.random()
        if d < 3 and k < .42:
            a = s.stmt(own, d + 1); b = f" else {s.stmt(own, d + 1)}" if r.random() < .6 else ""
            return f"if ({s.bit()}) {a}{b}" if not (b and a.startswith("if")) else f"if ({s.bit()}) begin {a} end{b}"
        if d < 2 and k < .52:
            sel = r.choice(s.words); its = r.sample(range(4), r.randrange(1, 4)); return f"case ({sel}[1:0]) " + " ".join(f"{i}: {s.stmt(own, d + 1)}" for i in its) + (f" default: {s.stmt(own, d + 1)}" if r.random() < .5 else "") + " endcase"
        if d < 3 and k < .62: return "begin " + " ".join(s.stmt(own, d + 1) for _ in range(2)) + " end"
        v, how, w = r.choice(own)
        names = [x for x, _, z in own if z == W]
        if w == 1: return f"{v} {how} {s.bit()};"
        q = r.random()
        if q < .75: return f"{v} {how} {s.word(0, names)};"
        if q < .85: return f"{v}[{r.randrange(W)}] {how} {s.bit()};"
        if q < .93: return f"{v}[{r.choice(s.words)}[1:0]] {how} {s.bit()};"
        return f"{v}[{r.choice(['1:0', '3:2', '2:1'])}] {how} {r.choice(s.words)}[1:0];"

    def event(s):
        r = s.r; x = r.choice(s.clk) if r.random() < .6 else r.choice([*s.bits, *s.bits, *(f"{w}[{r.randrange(W)}]" for w in s.words)])
        return f"{r.choice(['posedge', 'posedge', 'posedge', 'negedge', 'edge'] if r.random() < .3 else ['posedge', 'posedge', 'negedge'])} {x}"

    def clocked(s):
        r = s.r; s.n += 1; own = []; decl = ""
        for j in range(r.choice([1, 1, 2, 3])):
            w = r.choice([1, W, W]); v = f"r{s.n}_{j}"; how = r.choice(["<=", "<=", "="]); own.append((v, how, w)); decl += f"reg {'[3:0] ' if w > 1 else ''}{v}{r.choice(['', ' = 0', ' = 1'])}; "
        ev = [f"posedge {r.choice(s.clk)}" if r.random() < .75 else s.event()]; 
        while r.random() < .35 and len(ev) < 4:
            x = s.event()
            if x not in ev: ev.append(x)
        if r.random() < .12: ev[0] += f" iff {s.bit(1)}"
        s.lines.append(f"  {decl}always @({' or '.join(ev)}) begin " + " ".join(s.stmt(own) for _ in range(r.choice([1, 1, 2]))) + " end")
        for v, _, w in own: (s.bits if w == 1 else s.words).append(v); s.outs.append(v)
        if r.random() < .15 and own[0][2] == 1: s.clk.append(own[0][0])

    def comb(s):
        r = s.r; s.n += 1; own = []; decl = ""
        for j in range(r.choice([1, 1, 2])):
            w = r.choice([1, W]); v = f"c{s.n}_{j}"; own.append((v, "=", w)); decl += f"reg {'[3:0] ' if w > 1 else ''}{v}; "
        sure = r.random() < .75
        head = " ".join(f"{v} = {s.bit() if w == 1 else s.word()};" for v, _, w in own) if sure else ""
        gate = "" if sure else r.choice([f"if ({r.choice(['', '!'])}{r.choice(s.clk)}) ", f"if ({s.bit()}) ", f"if ({r.choice(['', '!'])}{r.choice(s.clk)} & {s.bit(1)}) "])
        body = " ".join(s.stmt(own, 1) for _ in range(r.choice([0, 1, 2]) if sure else 1))
        if not sure: body = " ".join(f"{v} = {s.bit() if w == 1 else s.word()};" for v, _, w in own) if r.random() < .8 else body
        s.lines.append(f"  {decl}always @* {gate}begin {head} {body} end")
        for v, _, w in own: (s.bits if w == 1 else s.words).append(v); s.outs.append(v)
        if r.random() < .2 and own[0][2] == 1: s.clk.append(own[0][0])

    def wire(s):
        r = s.r; s.n += 1
        if r.random() < .5:
            v = f"b{s.n}"; s.lines.append(f"  wire {v} = {s.bit() if r.random() < .7 else r.choice(s.clk) + r.choice([' & ', ' | ', ' ^ ']) + s.bit(1)};"); s.bits.append(v)
            if r.random() < .25: s.clk.append(v)
        else: v = f"w{s.n}"; s.lines.append(f"  wire [3:0] {v} = {s.word()};"); s.words.append(v)
        s.outs.append(v)


def module(name, r, n=4):
    clocks = 2 if r.random() < .3 else 1; g = G(r, clocks=clocks)
    for k in r.choices(["clocked", "comb", "wire"], [6, 3, 2], k=n + r.randrange(n)): getattr(g, k)()
    g.clocked(); r2 = g.r; lines = g.lines[:]
    if r.random() < .5: r.shuffle(lines)
    decl = []
    import re
    out = []
    for l in lines:   # declarations first, so that the order of the text is free
        m = re.match(r"  ((?:reg [^;]*; )+)(always.*)$", l)
        if m: decl.append("  " + m.group(1)); out.append("  " + m.group(2)); continue
        m = re.match(r"  wire (\[3:0\] )?(\w+) = (.*)$", l); decl.append(f"  wire {m.group(1) or ''}{m.group(2)};"); out.append(f"  assign {m.group(2)} = {m.group(3)}")
    wid = {v: (4 if v in g.words else 1) for v in g.outs}
    ports = "".join(f", output {'[3:0] ' if wid[v] > 1 else ''}o_{v}" for v in g.outs); ass = " ".join(f"assign o_{v} = {v};" for v in g.outs)
    return f"module {name}(input clk{', input clk2' if clocks > 1 else ''}, input rst_n, en, sel, input [3:0] d, e{ports});\n" + "\n".join(decl + out) + f"\n  {ass}\nendmodule\n"
