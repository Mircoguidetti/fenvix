import random
def make(name, r):
    n = r.choice((1, 2, 4, 8)); k = r.randrange(4, 11); names = [f"s{i}" for i in range(k)]; body = []
    back = r.random() < .5
    def src(i, w=None):
        ch = ["a", "b", *names[:i]] + (names[i+1:] if back and r.random() < .15 else [])
        x = r.choice(ch); return x if r.random() < .7 else f"({x} {r.choice('&|^+')} {r.choice(ch)})"
    def bit(i): return r.choice(["en", "a[0]", "clk", "!clk", "clk", "!clk", f"{r.choice(['a','b',*names[:i]])}[0]"])
    i = 0
    while i < k:
        t = r.random(); s = names[i]
        if t < .4:
            c = bit(i); c2 = f" else if ({bit(i)}) {s} = {src(i)};" if r.random() < .2 else ""
            body.append(f" always_latch if ({c}) {s} = {src(i)};{c2}")
        elif t < .5 and i + 1 < k:   # a latch and a wire in one process
            q = names[i+1]; body.append(f" always @* begin {q} = {src(i)}; if ({bit(i)}) {s} = {src(i)}; end"); i += 1
        elif t < .6 and i + 1 < k:
            q = names[i+1]; body.append(f" always_latch begin if ({bit(i)}) {s} = {src(i)}; if ({bit(i)}) {q} = {src(i)}; end"); i += 1
        elif t < .8: body.append(f" assign {s} = {src(i)};")
        else:
            c = r.choice(("clk", "clk", "clk", f"g{i}"))
            if c != "clk": body.append(f" logic e{i}; always_latch if (!clk) e{i} = {r.choice(['en', *(x + '[0]' for x in names[:i])])}; wire g{i} = clk & e{i};")
            body.append(f" always_ff @({r.choice(('posedge','posedge','negedge')) if c=='clk' else 'posedge'} {c}) {s} <= {src(i)};")
        i += 1
    r.shuffle(body)
    return f"module {name}(input clk, en, input [{n-1}:0] a, b, output [{k*n-1}:0] o);\n logic [{n-1}:0] {', '.join(names)};\n" + "\n".join(body) + f"\n assign o = {{{', '.join(names)}}};\nendmodule\n"
