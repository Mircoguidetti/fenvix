"""clocks, resets, processes with many registers. python3 -I gend.py COUNT SEED [CLOCKS;..] [SIZE]"""
import sys, os, random, collections, time
from concurrent.futures import ThreadPoolExecutor
FRONT = os.environ.get("FRONT", "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front")
sys.dont_write_bytecode = True
sys.path.insert(0, FRONT)
import check
OUT = "/tmp/rev_g9_a/genD"
class C:
    def __init__(s, r, two):
        s.r, s.L, s.n = r, [], 0; s.clk = ["clk"] * 5 + (["clk2"] * 3 if two else []); s.bit = ["en", "sel", "rst", "rst_n", "d[0]"]; s.w = {"d": 6, "e": 4, "k": 3}; s.rs = [("rst_n", 0)] * 3 + [("rst", 1)] * 3; s.outs = []
    def nm(s, k): s.n += 1; return f"{k}{s.n}"
    def word(s, w=None):
        r = s.r; k = r.random(); names = list(s.w)
        a = r.choice(names)
        if k < .25: return a
        if k < .45: return f"({a} {r.choice(['+', '-', '^', '&', '|', '*'])} {s.word()})"
        if k < .55: return f"({s.b()} ? {s.word()} : {s.word()})"
        if k < .65: return f"{{{a}, {r.choice(names)}}}"
        if k < .72: return f"$signed({a})"
        if k < .8: return f"({a} {r.choice(['>>', '<<', '>>>'])} {r.choice(names)})"
        if k < .9: return f"{r.randrange(1, 7)}'d{r.randrange(64)}".replace("'d", "'d") if False else f"6'd{r.randrange(64)}"
        return f"(~{a})"
    def b(s, deep=0):
        r = s.r; k = r.random()
        if k < .5 or deep > 2: return r.choice(s.bit)
        if k < .65: a = r.choice(list(s.w)); return f"({a} {r.choice(['==', '!=', '<', '>='])} {r.randrange(8)})"
        if k < .75: a = r.choice(list(s.w)); return f"({r.choice('^|&')}{a})"
        return f"({s.b(deep+1)} {r.choice(['&', '|', '^', '&&', '||'])} {s.b(deep+1)})" if k < .92 else f"(!{s.b(deep+1)})"
    def edge(s, c=None): return f"{s.r.choice(['posedge'] * 5 + ['negedge'])} {c or s.r.choice(s.clk)}"
    def proc(s):
        r = s.r; regs = []
        for _ in range(r.randrange(1, 4)): w = r.randrange(1, 9); q = s.nm("q"); regs.append((q, w)); s.L.append(f"  reg {r.choice(['', '', 'signed '])}[{w-1}:0] {q}{r.choice(['', '', f' = {r.randrange(1 << w)}'])};")
        tmp = s.nm("t"); s.L.append(f"  reg [5:0] {tmp};") if r.random() < .3 else None
        use_tmp = s.L[-1].endswith(f" {tmp};")
        if r.random() < .6: s.w.update({q: w for q, w in regs}); new = True
        else: new = False
        def st(depth=0):
            q, w = r.choice(regs); k = r.random()
            if k < .5 or depth > 2: return f"{q}{'' if w == 1 or r.random() < .75 else f'[{r.randrange(w)}]'} <= {s.word()};"
            if k < .8: return f"if ({s.b()}) begin {st(depth+1)} end" + (f" else begin {st(depth+1)} end" if r.random() < .5 else "")
            if k < .9: return f"case ({r.choice(list(s.w))}) 0: begin {st(depth+1)} end 1, 2: begin {st(depth+1)} end 5: begin {st(depth+1)} end {'default: begin ' + st(depth+1) + ' end' if r.random() < .5 else ''} endcase"
            return st(depth+1) + " " + st(depth+1)
        body = " ".join(st() for _ in range(r.randrange(1, 4)))
        if use_tmp: body = f"{tmp} = {s.word()}; " + body + f" {regs[0][0]} <= {tmp} ^ {s.word()};"
        e = s.edge(); k = r.random()
        def rv(q, w): return f"{q} <= {r.randrange(1 << w) if r.random() < .85 else s.word()};"
        some = regs if r.random() < .8 else regs[:1]
        if k < .25: s.L.append(f"  always @({e}) begin {body} end")
        elif k < .75:
            n, lv = r.choice(s.rs); edge = "posedge" if lv ^ (r.random() < .04) else "negedge"; test = n if lv else f"!{n}"
            if r.random() < .3:
                m2, l2 = r.choice(s.rs)
                if m2 != n: s.L.append(f"  always @({e} or {edge} {n} or {'posedge' if l2 else 'negedge'} {m2}) if ({test}) begin {' '.join(rv(*x) for x in some)} end else if ({m2 if l2 else '!' + m2}) begin {' '.join(rv(*x) for x in some)} end else begin {body} end")
                else: s.L.append(f"  always @({e} or {edge} {n}) begin {body} if ({test}) begin {' '.join(rv(*x) for x in some)} end end")
            else: s.L.append(f"  always @({e} or {edge} {n}) if ({test}) begin {' '.join(rv(*x) for x in some)} end else begin {body} end")
        elif k < .85: s.L.append(f"  always_ff @({e} iff {s.b()}) begin {body} end")
        else: n, lv = r.choice(s.rs); s.L.append(f"  always @({e}) if ({n if lv else '!' + n}) begin {' '.join(rv(*x) for x in some)} end else begin {body} end")
        if not new: s.w.update({q: w for q, w in regs})
        s.outs += regs
        for q, w in regs:
            if w == 1:
                s.bit.append(q)
                if r.random() < .25: s.clk.append(q)
                if r.random() < .25: s.rs.append((q, r.randrange(2)))
            elif r.random() < .1: s.clk.append(f"{q}[{r.randrange(w)}]")
    def comb(s):
        r = s.r; w = r.randrange(1, 8); q = s.nm("c"); k = r.random()
        if k < .4: s.L.append(f"  wire [{w-1}:0] {q} = {s.word()};")
        elif k < .7: s.L.append(f"  reg [{w-1}:0] {q}; always @* begin {q} = {s.word()}; if ({s.b()}) {q} = {s.word()}; end")
        elif k < .85: s.L.append(f"  reg [{w-1}:0] {q}; always @* if ({s.b()}) {q} = {s.word()};")
        else: a, b = r.choice(list(s.w)), r.choice(list(s.w)); s.L.append(f"  reg [{w-1}:0] {q}; always @({a}{' or ' + b if r.random() < .5 else ''}) {q} = {a} + {b} - {r.choice(list(s.w))};")
        s.w[q] = w; s.outs.append((q, w))
    def rst(s):
        r = s.r; q = s.nm("r"); k = r.random(); (a, l), (b, m) = r.choice(s.rs), r.choice(s.rs); lv = r.randrange(2)
        A, B = a if l else f"~{a}", b if m else f"~{b}"
        if k < .4: x = f"({A}) | ({B})"
        elif k < .6: x = f"({A}) & {s.b()}"
        elif k < .8: x = f"({A}) | {s.b()}"
        else:
            c = s.edge(); s.L.append(f"  reg [1:0] {q}s{r.choice(['', ' = 3', ' = 0'])}; always @({c} or {'posedge' if l else 'negedge'} {a}) if ({a if l else '!' + a}) {q}s <= 3; else {q}s <= {q}s << 1;"); x = f"{q}s[1]"
        s.L.append(f"  wire {q} = {'' if lv else '~'}({x});"); s.rs.append((q, lv)); s.bit.append(q)
    def gate(s):
        r = s.r; q = s.nm("g"); c = r.choice(s.clk); k = r.random()
        if k < .5: s.L.append(f"  reg {q}l; always @* if ({'!' if r.random() < .8 else ''}{c}) {q}l = {s.b()}; wire {q} = {c} & {q}l;")
        elif k < .7: s.L.append(f"  wire {q} = {r.choice(['~', ''])}{c};")
        elif k < .85: s.L.append(f"  wire {q} = {s.b()} ? {c} : {r.choice(s.clk)};")
        else: s.L.append(f"  wire {q} = {c} {r.choice('&|^')} {r.choice(s.bit)};")
        s.clk.append(q)
def module(name, r, size=6):
    c = C(r, r.random() < .35)
    for k in r.choices(["proc"] * 6 + ["comb"] * 3 + ["rst"] * 2 + ["gate"] * 2, k=size): getattr(c, k)()
    c.proc(); outs = c.outs
    return f"module {name}(input clk, input clk2, input rst, input rst_n, input en, input sel, input [5:0] d, input signed [3:0] e, input [2:0] k, output [{sum(w for _, w in outs)-1}:0] o, output [{len(c.bit)-1}:0] p);\n" + "\n".join(c.L) + f"\n  assign o = {{{', '.join(q for q, _ in outs)}}}; assign p = {{{', '.join(c.bit)}}};\nendmodule\n"
if __name__ == "__main__":
    count, seed = int(sys.argv[1]), int(sys.argv[2]); clocks = (sys.argv[3] if len(sys.argv) > 3 else "clk=2,clk2=6@1;clk=2,clk2=2;clk=2,clk2=4").split(";"); size = int(sys.argv[4]) if len(sys.argv) > 4 else 6
    def one(s):
        name = f"d{s}"; name = "m" + name; f = f"{OUT}/{name}.sv"; open(f, "w").write(module(name, random.Random(f"d{s}"), size)); c = clocks[s % len(clocks)]
        r = check.apart(90, [f], name, ["rst_n", "rst"], c)
        if r[0] == "same" or r[0] == "stop": os.remove(f)
        return s, c, *r
    t = time.time(); tot = collections.Counter(); why = collections.Counter()
    with ThreadPoolExecutor(2) as pool:
        for s, c, o, x, sec in pool.map(one, range(seed, seed + count)):
            tot[o] += 1
            if o == "stop": why[x.split(": ", 1)[-1][:110]] += 1
            if o not in ("same", "stop"): print(s, c, o, x[:200], flush=True)
    print(dict(tot), f"{time.time()-t:.0f}s"); print("\n".join(f"  {n} {x}" for x, n in why.most_common(12)))
