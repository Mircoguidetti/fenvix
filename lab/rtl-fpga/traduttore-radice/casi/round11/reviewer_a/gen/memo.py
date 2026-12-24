"""memo: memories. 1-3 arrays of odd depth and width, one or two unpacked dimensions, ascending or descending ranges that do not start at 0, elements that are packed arrays;
written by 1-3 processes (bytes, slices, one bit, loops, copies between arrays, = and <=, with or without reset), read by registers, by logic and inside addresses; addresses can be past the end"""
import random


def module(name, r):
    nm = r.randint(1, 3); two = r.random() < .3; clocks = ["clk", "clk2"] if two else ["clk"]; mems = []; decl = []; body = []; outs = []
    for k in range(nm):
        depth = r.choice([2, 3, 4, 5, 7, 8, 11, 16, 17, 32]); lo = r.choice([0, 0, 0, 0, 1, 3]); up = r.random() < .6; hi = lo + depth - 1; rng = f"[{lo}:{hi}]" if up else f"[{hi}:{lo}]"
        two_d = r.random() < .2; packed = r.random() < .25
        if packed: a, b = r.choice([(4, 8), (2, 16), (3, 5), (8, 4), (2, 33)]); w = a * b; t = f"[{a - 1}:0][{b - 1}:0]"
        else: a = b = 0; w = r.choice([1, 3, 8, 13, 16, 31, 32, 33, 40, 64, 65, 72]); t = f"[{w - 1}:0]"
        second = f"[0:{r.choice([1, 2, 3])}]" if two_d else ""; n2 = int(second[3:-1]) + 1 if two_d else 1
        lazy = r.random() < .25
        decl.append(f" reg {t} m{k} {rng}{second};"); mems.append(dict(n=f"m{k}", lo=lo, hi=hi, d=depth, w=w, a=a, b=b, n2=n2, two=two_d))
        if lazy: decl.append(f" integer q{k}; initial for (q{k}={lo}; q{k}<={hi}; q{k}=q{k}+1) " + (f"begin " + " ".join(f"m{k}[q{k}][{j}] = q{k}*{r.randint(1, 99)}+{j};" for j in range(n2)) + " end" if two_d else f"m{k}[q{k}] = q{k}*{r.randint(1, 9999)};"))
    A = [f"a{i}" for i in range(4)]; WA = [r.choice([1, 2, 3, 4, 5, 6]) for _ in A]; D = [f"d{i}" for i in range(3)]; WD = [r.choice([1, 8, 16, 32, 40, 72]) for _ in D]
    ins = [f"input [{w - 1}:0] {n}" for n, w in zip(A + D, WA + WD)] + ["input [7:0] en"]
    regs = []
    for i in range(3): w = r.choice([2, 3, 4, 8, 33]); regs.append((f"r{i}", w)); decl.append(f" reg [{w - 1}:0] r{i};")
    def adr(m):
        k = r.random(); n = r.choice(A + ["r0", "r1", "r2"])
        if k < .45: return f"{n}"
        if k < .6: return f"({n} % {m['d']}) + {m['lo']}"
        if k < .7: return str(r.randint(m['lo'], m['hi']))
        if k < .8: return f"{n} ^ {r.choice(A)}"
        if k < .9: return f"{n} + {r.randint(0, 5)}"
        o = r.choice(mems); return f"{o['n']}[{r.choice(A)}]" + (f"[{r.randrange(o['n2'])}]" if o['two'] else "") + ("[0]" if o["a"] else "") + (f"[{min(o['b'] or o['w'], 3) - 1}:0]" if (o['b'] or o['w']) > 1 else "")
    def el(m): return f"{m['n']}[{adr(m)}]" + (f"[{r.choice([str(r.randrange(m['n2'])), r.choice(A) + '[0]'])}]" if m["two"] else "")
    def val():
        k = r.random()
        if k < .4: return r.choice(D)
        if k < .6: return el(r.choice(mems))
        if k < .8: return f"({r.choice(D)} ^ {el(r.choice(mems))})"
        return f"({r.choice(['r0', 'r1', 'r2'])} + {r.choice(D)})"
    def write(m, op, i):
        k = r.random(); w = m["w"]; e = el(m)
        if m["a"] and k < .4: return f"{e}[{r.choice([str(r.randrange(m['a'])), r.choice(A) + '[0]'])}] {op} {val()};"
        if k < .45: return f"{e} {op} {val()};"
        if k < .6 and w >= 8 and not m["a"]: n = w // 8; return " ".join(f"if (en[{j % 8}]) {e}[{j * 8} +: 8] {op} {r.choice(D)};" for j in range(min(n, 4)))
        if k < .7 and not m["a"]: return f"{e}[{r.choice(A)}{'' if w > 1 else '[0]'} % {w}] {op} {r.choice(D)}[0];"
        if k < .8 and not m["a"] and w > 4: s = r.randint(1, w // 2); return f"{e}[({r.choice(A)} % {w - s + 1}) +: {s}] {op} {val()};"
        if k < .9: return f"for ({i}={m['lo']}; {i}<={m['hi']}; {i}={i}+1) if ({r.choice(A)} == {i} || en[{r.randrange(8)}] && {i} == {r.randint(m['lo'], m['hi'])}) {m['n']}[{i}]{'[0]' if m['two'] else ''} {op} {val()};"
        if not m["two"]: return f"for ({i}={m['lo']}; {i}<{m['hi']}; {i}={i}+1) {m['n']}[{i}] {op} {m['n']}[{i}+1];" + f" {m['n']}[{m['hi']}] {op} {r.choice(D)};"
        return f"{e} {op} {val()};"
    owner = {}
    for p in range(r.randint(1, 3)):
        ck = r.choice(clocks); i = f"i{p}"; decl.append(f" integer {i};"); L = []; ar = r.random() < .3
        for _ in range(r.randint(1, 3)):
            m = r.choice(mems); op = owner.setdefault((m["n"]), (r.choice(["<=", "<=", "<=", "="]), p)); 
            if op[0] == "=" and op[1] != p: continue
            if op[1] != p and not (r.random() < .5): continue
            L.append(f"if (en[{r.randrange(8)}]) begin {write(m, op[0], i)} end" if r.random() < .8 else write(m, op[0], i))
        rg = regs[p]
        L.insert(r.randrange(len(L) + 1), f"{rg[0]} <= {val()};")
        if ar:
            m0 = [m for m in mems if owner.get(m["n"], ("", -1))[1] == p and r.random() < .6]
            rs = f"{rg[0]} <= {r.randint(0, 3)}; " + " ".join(f"for ({i}={m['lo']}; {i}<={m['hi']}; {i}={i}+1) " + (" ".join(["begin"] + [f"{m['n']}[{i}][{j}] {owner[m['n']][0]} {i};" for j in range(m['n2'])] + ["end"]) if m["two"] else f"{m['n']}[{i}] {owner[m['n']][0]} {r.choice(['0', i])};") for m in m0)
            kind = r.choice([" or posedge rst", ""]); body.append(f" always @(posedge {ck}{kind}) if (rst) begin {rs} end else begin " + " ".join(L) + " end")
        else: body.append(f" always @(posedge {ck}) begin " + "\n   ".join(L) + " end")
    for j in range(4):
        e = el(r.choice(mems)) if r.random() < .8 else val(); outs.append(f"output [71:0] o{j}")
        if r.random() < .8: body.append(f" assign o{j} = {e};")
        else: body.append(f" reg [71:0] t{j}; always @* begin t{j} = {val()}; if (en[{j}]) t{j} = {e}; end assign o{j} = t{j};")
    m = r.choice(mems); outs.append("output [71:0] ox"); decl.append(" integer ix; reg [71:0] tx;")
    body.append(f" always @* begin tx = 0; for (ix={m['lo']}; ix<={m['hi']}; ix=ix+1) tx = (tx << 1) ^ {m['n']}[ix]{'[0]' if m['two'] else ''}; end assign ox = tx;")
    outs.append("output [31:0] rr"); body.append(" assign rr = r0 ^ r1 ^ r2;")
    return f"module {name}({', '.join('input ' + c for c in clocks)}, input rst, {', '.join(ins)}, {', '.join(outs)});\n" + "\n".join(decl + body) + "\nendmodule\n"
