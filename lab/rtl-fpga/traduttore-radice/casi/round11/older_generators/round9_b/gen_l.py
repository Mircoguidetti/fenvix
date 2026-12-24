"""loops of logic that hold a value: set/reset latches over two or three wires, latches that feed latches, bits of one vector that depend on others"""
def module(name, r, n, clocks, known):
    L, W = [], []; n = r.randrange(2, 5)
    inp = ["s", "r", "e", "en", "d[0]", "d[1]", "~r", "~e", "ck0", "~ck0"]
    names = [f"x{i}" for i in range(n)]; style = r.random()
    decl = "  wire " + ", ".join(names) + ";" if style < .5 else "  reg " + ", ".join(names) + ";"
    def term(i):
        o = r.choice(names); a, b = r.choice(inp), r.choice(inp); k = r.random()
        if k < .3: return f"{a} | ({b} & {o})"
        if k < .5: return f"{a} & {o}"
        if k < .65: return f"{a} & ({b} | {o})"
        if k < .85: return f"{a} ? {b} : {r.choice([o, names[i]])}"
        return f"{a} | {o}"
    for i, x in enumerate(names):
        if style < .5: L.append(f"  assign {x} = {term(i)};")
        elif style < .8: L.append(f"  always @* if ({r.choice(inp)}) {x} = {r.choice(inp + names)};" if r.random() < .6 else f"  always @* {x} = {term(i)};")
        else: L.append(f"  always_latch if ({r.choice(inp)} & {r.choice(inp)}) {x} = {r.choice(inp + names)};")
    v = ""
    if r.random() < .4: v = "  wire [3:0] v;\n" + f"  assign v = {{v[2:0] & {{3{{{r.choice(inp)}}}}}, {r.choice(inp)}}} | {{4{{{r.choice(inp)}}}}};\n"; names = names + ["v[3]", "v[1]"]
    r.shuffle(L)
    return f"module {name}(input ck0, input rst_n, input s, input r, input e, input en, input [1:0] d, output [{len(names)-1}:0] o, output reg [3:0] q, output reg [3:0] z);\n{decl}\n{v}" + "\n".join(L) + f"\n  assign o = {{{', '.join(names)}}};\n  always @(posedge ck0) if ({names[0]}) q <= q + d + 1;\n  wire g = ck0 & {names[1]}; always @(posedge {'g' if r.random() < .4 else 'ck0'} or negedge rst_n) if (!rst_n) z <= 0; else z <= {{z[2:0], {names[-1]}}};\nendmodule\n"
