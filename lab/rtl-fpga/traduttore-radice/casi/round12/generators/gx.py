"""clocks made inside (= and <=), wires of them used on both edges, resets, latches, memories"""


def make(r, name):
    two = r.random() < .25; roots = ["clk"] + (["ck2"] if two else []); decl, body, sig, ports = [], [], [], []
    for k in range(r.choice((1, 2, 2, 3))):
        op = r.choice(("=", "=", "<=")); src = r.choice(roots + sig[-2:]); e = r.choice(("posedge", "posedge", "negedge")); n = f"c{k}"
        body.append(f"  always @({e} {src}{' or posedge rst' if (rs := r.random() < .35) else ''}) {'if (rst) ' + n + ' ' + op + ' 0; else ' if rs else ''}{n} {op} {r.choice(('~' + n, '~' + n, n + ' ^ d[0]', '~(' + n + ' & en)', 'd[' + str(k) + ']'))};"); sig.append(n); decl.append(f"  logic {n};")
    pool = lambda: r.choice(sig + sig + roots + ["en", "d[1]"])
    for k in range(r.choice((1, 2, 2))):
        n = f"m{k}"; a, b, c = r.choice(sig), pool(), pool()
        decl.append(f"  wire {n} = {r.choice((f'{a} & {b}', f'{a} ^ {b}', f'{a} | {b}', f'~{a} & {b}', f'{b} ? {a} : {c}', f'~({a} & {b} & {c})', f'{a}'))};"); sig.append(n)
    regs, mem = [], r.random() < .3
    if mem: decl.append("  logic [3:0] mm [0:3];")
    lat = r.random() < .3
    nq = r.choice((2, 3, 3, 4)); names = [f"q{k}" for k in range(nq)]
    rd = lambda: r.choice(names + names + ["d", "w0", "w1"] + (["l"] if lat else []) + (["mm[d[1:0]]"] if mem else []) + [f"{{3'b0,{r.choice(sig)}}}"])
    decl.append(f"  logic [3:0] {', '.join(names)}{', l' if lat else ''}; wire [3:0] w0 = {r.choice(names)} + 1; wire [3:0] w1 = {r.choice(names)} ^ {r.choice(names + ['d'])};")
    one = r.choice(sig)
    for n in names:
        s = one if r.random() < .5 else r.choice(sig + roots); e = r.choice(("posedge", "negedge")); op = "<=" if r.random() < .85 else "="; z = r.random()
        ex = r.choice((rd(), f"{rd()} + {rd()}", f"{rd()} ^ {n}", f"{r.choice(['en', 'd[0]'])} ? {rd()} : {rd()}"))
        if z < .15: x = r.choice(sig + ["rst"]); body.append(f"  always @({e} {s} or posedge {x}) if ({x}) {n} {op} {r.choice(('0', '5'))}; else {n} {op} {ex};")
        elif z < .22: body.append(f"  always @({e} {s} iff {r.choice(sig + ['en'])}) {n} {op} {ex};")
        else: body.append(f"  always @({e} {s}) {'if (' + r.choice(sig + ['en']) + ') ' if r.random() < .3 else ''}{n} {op} {ex};")
    if mem: body.append(f"  always @({r.choice(('posedge', 'negedge'))} {r.choice(sig)}) {'if (en) ' if r.random() < .5 else ''}mm[{r.choice(('d[1:0]', names[0] + '[1:0]'))}] <= {rd()};")
    if lat: body.append(f"  always_latch if ({r.choice(sig)}) l {r.choice(('=', '<='))} {r.choice(names + ['d'])};")
    r.shuffle(body); outs = names + (["l"] if lat else [])
    return f"module {name}(input clk, {'ck2, ' if two else ''}rst, en, input [3:0] d, {', '.join(f'output [3:0] o{n}' for n in outs)});\n" + "\n".join(decl + body + [f"  assign o{n} = {n};" for n in outs]) + "\nendmodule\n", "clk=2,ck2=" + r.choice(("4", "6@1")) if two else "clk=2"
