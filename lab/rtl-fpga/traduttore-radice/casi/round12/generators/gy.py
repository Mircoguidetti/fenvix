"""gy: like gx, but the signals are bits of vectors, elements, struct fields or modules' ports; self-clearing pulses; processes that start on the change of a wire or on two edges; processes with = and <= on several variables; derived resets; gates in modules"""
def make(r, name):
    decl, body, sig, outs = [], [], [], []
    vec = r.random() < .4; nc = r.choice((2, 3))
    if vec: decl.append(f"  logic [{nc-1}:0] c;")
    ref = (lambda k: f"c[{k}]") if vec else (lambda k: f"c{k}")
    kind = r.choice(("=", "<=", "mix"))
    for k in range(nc):
        op = kind if kind != "mix" else r.choice(("=", "<=")); n = ref(k); src = "clk" if k == 0 or r.random() < .3 else r.choice(sig); e = r.choice(("posedge", "negedge"))
        if not vec: decl.append(f"  logic {n};")
        x = r.random(); t = r.choice((f"~{n}", f"~{n}", f"{n} ^ en", f"d[{k}]"))
        if x < .2: body.append(f"  always @({e} {src} or negedge rn) if (!rn) {n} {op} {r.choice('01')}; else {n} {op} {t};")
        elif x < .3 and k: body.append(f"  always @({e} {src} or posedge {sig[0]}) if ({sig[0]}) {n} {op} 0; else {n} {op} {t};")
        else: body.append(f"  always @({e} {src}) {n} {op} {t};")
        sig.append(n)
    mods = set()
    for k in range(r.choice((1, 2, 3))):
        n = f"m{k}"; a, b = r.choice(sig), r.choice(sig + ["clk", "en", "d[1]"]); decl.append(f"  wire {n};"); x = r.random()
        if x < .2: mods.add("gate"); body.append(f"  gate_{name} u{k}(.clk({r.choice(['clk', a])}), .en({r.choice(['en', b, 'd[2]'])}), .g({n}));")
        elif x < .35: mods.add("mx"); body.append(f"  mx_{name} u{k}(.a({a}), .b({b}), .s({r.choice(['en', 'd[0]', r.choice(sig)])}), .y({n}));")
        else: body.append(f"  assign {n} = {r.choice((f'{a} & {b}', f'{a} ^ {b}', f'{a} | ~{b}', f'~{a} & ~{b}'))};")
        sig.append(n)
    nq = r.choice((2, 3, 4)); q = [f"q{k}" for k in range(nq)]; decl.append(f"  logic [3:0] {', '.join(q)};")
    if r.random() < .5: decl.append(f"  wire [3:0] w0 = {r.choice(q)} {r.choice('+^&')} {r.choice(q + ['d'])};"); rds = q + ["d", "w0"]
    else: rds = q + ["d"]
    rd = lambda: r.choice(rds + [f"{{2'b0,{r.choice(sig)},{r.choice(sig)}}}"])
    ex = lambda n: r.choice((rd(), f"{rd()} + {rd()}", f"{rd()} ^ {n}", f"{n} + 1", f"({r.choice(sig + ['en'])} ? {rd()} : {rd()})"))
    left = list(q); star = r.choice(sig)
    while left:
        mine = [left.pop() for _ in range(min(len(left), r.choice((1, 1, 2))))]; s = star if r.random() < .5 else r.choice(sig + ["clk"]); op = r.choice(("<=", "<=", "<=", "="))
        st = " ".join(f"{'if (' + r.choice(sig + ['en', 'd[0]']) + ') ' if r.random() < .35 else ''}{n} {op} {ex(n)};" for n in mine); x = r.random(); e = r.choice(("posedge", "negedge"))
        if x < .12: z = r.choice(sig); f = r.choice(("posedge", "negedge")); body.append(f"  always @({e} {s} or {f} {z}) begin if ({'!' if f == 'negedge' else ''}{z}) begin {' '.join(f'{n} {op} 0;' for n in mine)} end else begin {st} end end")
        elif x < .2: body.append(f"  always @({e} {s} or {r.choice(('posedge', 'negedge'))} {r.choice(sig)}) begin {st} end")
        elif x < .27: body.append(f"  always @(edge {s}) begin {st} end")
        elif x < .33: body.append(f"  always @({e} {s} iff {r.choice(sig + ['en', 'd[3]'])}) begin {st} end")
        elif x < .38: body.append(f"  always @({s} or {r.choice(q)}) begin {st} end")
        else: body.append(f"  always @({e} {s}) begin {st} end")
    if r.random() < .25: decl.append("  logic [3:0] l;"); body.append(f"  always_latch if ({r.choice(sig)}) l {r.choice(('=', '<='))} {r.choice(q)};"); q.append("l")
    r.shuffle(body); t = f"module {name}(input clk, rn, en, input [3:0] d, {', '.join(f'output [3:0] o{n}' for n in q)});\n" + "\n".join(decl + body + [f"  assign o{n} = {n};" for n in q]) + "\nendmodule\n"
    if "gate" in mods: t = f"module gate_{name}(input clk, en, output g); logic l; always_latch if (!clk) l <= en; assign g = clk & l; endmodule\n" + t
    if "mx" in mods: t = f"module mx_{name}(input a, b, s, output logic y); always_comb if (s) y = a; else y = b; endmodule\n" + t
    return t, "clk=2"
