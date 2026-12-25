"""arithmetic of 33..200 bits in the way people write it: carries, flags, saturation, abs, compare, min/max, in assign, function, always, if, case, index"""
def make(name, r):
    W = r.choice([33, 40, 60, 63, 64, 64, 64, 65, 66, 70, 80, 95, 96, 97, 100, 127, 128, 130]); n = [0]; body, outs = [], []
    ins = {f"a": W, "b": W, "c": W, "d": r.choice([W, 32, 8]), "s": 7, "p": 1, "t": 1, "e": 3}
    ports = ", ".join(f"input {'signed ' if r.random()<.25 and k in 'abcd' else ''}[{w-1}:0] {k}" for k, w in ins.items())
    wires = dict(ins)
    def lv(w):
        k = f"w{n[0]}"; n[0] += 1; wires[k] = w; return k
    def fit(k, w):
        x = wires[k]
        if x == w: return k
        if x > w: lo = r.choice([0, x - w, r.randint(0, x - w)]); return f"{k}[{lo+w-1}:{lo}]"
        return r.choice([f"{w}'({k})", f"{{{{{w-x}{{{k}[{x-1}]}}}},{k}}}", f"{{{w-x}'d0,{k}}}", f"{w}'($signed({k}))"])
    def bit(depth=2):
        c = r.random(); ks = list(wires)
        if depth == 0 or c < .25: k = r.choice(ks); w = wires[k]; return r.choice([f"{k}[{w-1}]", f"{k}[{w-1}]", f"{k}[{r.randrange(w)}]", r.choice("pt")])
        if c < .5: return f"({bit(depth-1)} {r.choice(['^','|','&','==','!=','||','&&','~^'])} {bit(depth-1)})"
        if c < .6: return f"{r.choice(['!','~'])}{bit(depth-1)}"
        w = r.choice([W, W, wires[r.choice(ks)]])
        if c < .8: return f"({fit(r.choice(ks), w)} {r.choice(['<','>=','==','!=','>'])} {fit(r.choice(ks), w)})"
        if c < .9: return f"({'$signed' if w>1 else ''}({fit(r.choice(ks), w)}) {r.choice(['<','>=','<=','>'])} {'$signed' if w>1 else ''}({fit(r.choice(ks), w)}))"
        return f"({r.choice(['&','|','^','~|'])}{fit(r.choice(ks), w)})"
    def ex(w, depth=2):
        c = r.random(); ks = list(wires)
        if w == 1: return bit(depth)
        if depth == 0 or c < .12: return fit(r.choice(ks), w)
        a, b = lambda: ex(w, depth - 1), lambda: ex(w, depth - 1)
        if c < .42: return f"({a()} {r.choice(['+','-','+','-','*','^','|','&'])} {b()})"
        if c < .5: return f"({r.choice(['-','~'])}{a()})"
        if c < .6: return f"({bit(1)} ? {a()} : {b()})"
        if c < .7: return f"({a()} {r.choice(['<<','>>','<<<'])} {r.choice(['s','e',str(r.randrange(w)), f'(s & {w-1})'])})"
        if c < .75: return f"$unsigned($signed({fit(r.choice(ks), w)}) >>> {r.choice(['s','e',str(r.randrange(w))])})"
        if c < .82: k = r.randint(1, w - 1); return f"{{{ex(k, depth-1)}, {ex(w-k, depth-1)}}}"
        if c < .88 and w > 2: return f"{{{w-1}'d0, {bit(1)}}}"
        if c < .93: return f"{{{w}{{{bit(1)}}}}}"
        return f"({fit(r.choice(ks), w)} + {w}'({bit(1)}))"
    use = lambda: r.choice(list(wires))   # noqa
    regs = []
    for _ in range(r.randint(4, 7)):
        w = r.choice([W, W + 1, W + 1, W + 2, 2 * W if W < 80 else W, 32, 33, 1, 8]); c = r.random()
        if c < .3: e = ex(w, 2); k = lv(w); body.append(f"wire [{w-1}:0] {k} = {e};")
        elif c < .5:
            e, f, b = ex(w), ex(w), bit(); k = lv(w); body.append(f"logic [{w-1}:0] {k}; always_comb if ({b}) {k} = {e}; else {k} = {f};")
        elif c < .62:
            x, y = r.choice(["+", "-"]), ex(w); s = w + 1; e = ex(w); b = bit(1); k = lv(w)
            body.append(f"logic [{w-1}:0] {k}; always_comb begin automatic logic [{s-1}:0] q; q = {{1'b0,{e}}} {x} {{1'b0,{y}}}; {k} = q[{s-1}] ^ {b} ? {r.choice([chr(39)+'1', chr(39)+'0', 'q['+str(w-1)+':0]'])} : q[{w-1}:0]; end")
        elif c < .85:
            e, b = ex(w), bit(); k = lv(w); regs.append(k); body.append(f"logic [{w-1}:0] {k}; always_ff @(posedge clk) if ({b}) {k} <= {e};" if r.random() < .6 else f"logic [{w-1}:0] {k}; always_ff @(posedge clk) begin {k} <= {e}; if ({b}) {k}[{r.randrange(w)}] <= {bit(1)}; end")
        else:
            e, f, g, h = ex(w), ex(w), bit(1), bit(1); k = lv(w); body.append(f"logic [{w-1}:0] {k}; always_comb case ({{{g},{h}}}) 2'd0: {k} = {e}; 2'd1: {k} = {f}; 2'd2: {k} = {fit('a', w)}; default: {k} = '0; endcase")
    for j in range(r.randint(2, 4)):
        w = r.choice([1, 1, 1, 2, 8, 32, 64, W, W + 1]); outs.append(f"output [{w-1}:0] y{j}"); body.append(f"assign y{j} = {ex(w, 3)};")
    for j, k in enumerate(regs[:2]): outs.append(f"output [{wires[k]-1}:0] z{j}"); body.append(f"assign z{j} = {k};")
    return f"module {name}(input clk, {ports},\n {', '.join(outs)});\n " + "\n ".join(body) + "\nendmodule\n"
