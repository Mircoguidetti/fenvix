"""un grafo di bit senza giri veri, sparso a caso in pochi vettori, struct e array: per Verilator (che guarda le variabili intere) e' pieno di giri. I bit sono scritti da assign, always_comb a gruppi, sottomoduli, funzioni; qualcuno e' un latch, un registro o fa da clock/reset"""
def module(name, r):
    nv = r.choice([1, 1, 2, 3]); W = r.choice([4, 6, 8, 12, 40]); kinds = [r.choice(["vec", "vec", "arr", "str"]) for _ in range(nv)]; slots = []
    dec = []
    for k, kd in enumerate(kinds):
        if kd == "vec": dec.append(f"  logic [{W-1}:0] v{k};"); slots += [f"v{k}[{i}]" for i in range(W)]
        if kd == "arr": dec.append(f"  logic [{W//2-1}:0] v{k} [0:1];"); slots += [f"v{k}[{j}][{i}]" for j in range(2) for i in range(W // 2)]
        if kd == "str": dec.append(f"  struct packed {{logic x; logic [{W-2}:0] y;}} v{k};"); slots += [f"v{k}.x"] + [f"v{k}.y[{i}]" for i in range(W - 1)]
    r.shuffle(slots); n = min(len(slots), r.randrange(4, 26)); known = [f"a[{i}]" for i in range(4)] + [f"b[{i}]" for i in range(4)]; body = []; group = []
    rate = r.choice([0, .05, .15]); seq = 0; clk2 = 0
    def e(k, d=0):
        if d > 1 or r.random() < .35: return r.choice(k[-r.choice([3, 6, 40]):])
        x = r.random()
        return f"(~{e(k, d+1)})" if x < .15 else f"({e(k, d+1)} ? {e(k, d+1)} : {e(k, d+1)})" if x < .35 else f"({e(k, d+1)} {r.choice('&|^')} {e(k, d+1)})" if x < .9 else f"f({e(k, d+1)}, {e(k, d+1)})"
    C = ["clk"]
    for t in slots[:n]:
        x = r.random()
        if x < rate: body.append(f"  always_latch if ({e(known)}) {t} = {e(known)};")
        elif x < rate + seq: body.append(f"  always @({r.choice(['posedge', 'posedge', 'negedge'])} {r.choice(C)}) {t} <= {e(known + [t])};")
        elif x < rate + seq + clk2: body.append(f"  assign {t} = {r.choice(C)} {r.choice('&|')} {e(known)};"); C.append(t); continue
        elif x < .55: body.append(f"  assign {t} = {e(known)};")
        elif x < .65: body.append(f"  {name}_n u{len(body)}(.i({{{e(known)}, {e(known)}}}), .o({t}));")
        else: group.append((t, e(known)))
        known.append(t)
    while group:   # gruppi nello stesso ordine del grafo
        g = r.randrange(1, 7); pick = sorted(r.sample(range(len(group)), min(g, len(group)))); part = [group[i] for i in pick]; group = [x for i, x in enumerate(group) if i not in pick]
        s = " ".join(f"{t} = {x};" if r.random() < .7 else f"if ({x}) {t} = 1; else {t} = 0;" if r.random() < .5 else f"{t} = 0; if ({x}) {t} = 1;" for t, x in part)
        body.append(f"  {r.choice(['always_comb', 'always @*'])} begin {s} end")
    r.shuffle(body); used = slots[:n]
    for t in slots[n:]: body.append(f"  assign {t} = {r.choice(['0', '1', 'a[0]'])};")
    return "\n".join([f"module {name}_n(input [1:0] i, output o); assign o = ^i; endmodule", f"module {name}(input clk, input [3:0] a, input [3:0] b, output [{n-1}:0] z);", "  function automatic logic f(input logic p, input logic q); if (p) return q; return ~q & p | q; endfunction", *dec, *body, f"  assign z = {{{', '.join(used)}}};", "endmodule"]) + "\n", "clk=2"
