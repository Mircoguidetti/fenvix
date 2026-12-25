"""What processes start from: variables with a value of their declaration or of an `initial`, that logic, a latch or a clock writes afterwards; wires behind them; both edges"""
def make(name, r):
    L=[]; V=[]
    for k in range(r.choice((1,2,2,3))):
        v=f"v{k}"; init=r.choice((0,1,1)); how=r.choice(("decl","init","both")); d=f" = {init}" if how!="init" else ""
        L.append(f"logic {v}{d};"+(f" initial {v} = {r.choice((init,1))};" if how!="decl" else ""))
        src=r.choice(["en","f","a[0]","!en","en & f"]+V)
        kind=r.choice(("latch","latch","comb","star","ff"))
        if kind=="latch": L.append(f"always_latch if ({r.choice(('!clk','clk','en','!en','!f'))}) {v} = {src};")
        elif kind=="comb": L.append(f"always @* {v} = {src};" if how!="decl" else f"always_comb {v} = {src};")
        elif kind=="star": L.append(f"always @* if ({r.choice(('en','!f'))}) {v} = {src}; else {v} = {r.choice(('0','1','f'))};")
        else: L.append(f"always_ff @(posedge clk) {v} <= {src};" if how=="decl" else f"always @(posedge clk) {v} <= {src};")
        V.append(v)
    W=[]
    for k in range(r.choice((1,2))):
        e=r.choice(("{x}","~{x}","{x} & {y}","{x} | {y}","{x} ^ {y}","~{x} & ~{y}")).format(x=r.choice(V+W),y=r.choice(V+W+["clk","!clk","en","!en"])); L.append(f"wire w{k} = {e};"); W.append(f"w{k}")
    c=r.choice(W+V[:1]); edge=r.choice(("negedge","negedge","posedge"))
    L.append(r.choice((f"always_ff @({edge} {c}) o <= o + 1;", f"always_ff @(posedge clk or {edge} {c}) if ({'!' if edge=='negedge' else ''}{c}) o <= 8'h5; else o <= o + a;")))
    return f"module {name}(input clk, input en, input f, input [7:0] a, output logic [7:0] o);\n"+"\n".join(L)+"\nendmodule\n"
