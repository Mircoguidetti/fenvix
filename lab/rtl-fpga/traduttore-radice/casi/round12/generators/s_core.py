"""random core circuits: two/three clocks, iff, latches in every shape, resets made inside, memories, functions that read signals, wide registers, first values"""
def make(name, r):
    per=[(2,0),(2,0),(4,0),(4,1),(6,1),(6,2)]; nc=r.choice([1,1,2,2,3]); C=["clk","en","ck"][:nc]
    L=["//C "+",".join(f"{c}={p}@{f}" for c,(p,f) in ((c,r.choice(per)) for c in C)), f"module {name}("+", ".join(f"input {c}" for c in C)+", input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);"]
    bits=[*C,"f","a[0]","b[1]"]; regs=["a","b"]
    mem=r.random()<.5
    if mem: L.append("logic [7:0] m [%d];"%r.choice([4,5,8]))
    bit=lambda: r.choice([r.choice(bits),"!"+r.choice(bits),f"({r.choice(bits)} {r.choice('&|^')} {r.choice(bits)})","^"+r.choice(regs), f"{r.choice(regs)}[{r.randrange(8)}]", "g(%s)"%r.choice(regs) if fn else "f"])
    fn=r.random()<.4
    if fn: L.append(f"function automatic logic g(input logic [7:0] x); if ({r.choice(C+['f'])}) return x[{r.randrange(8)}]; return {r.choice(['^x','x[0]','f','1'])}; endfunction")
    val=lambda: r.choice([r.choice(regs),f"{r.choice(regs)} + {r.choice(regs)}",f"{r.choice(regs)} ^ {{8{{{bit()}}}}}",f"{{{r.choice(regs)}[6:0], {bit()}}}",f"({bit()} ? {r.choice(regs)} : {r.choice(regs)})", *( [f"m[{r.choice(regs)}[2:0]]"] if mem else [])])
    k=0
    for _ in range(r.randint(3,7)):
        k+=1; w=r.choice(["bit","latch","vlatch","reg","reg","div","wire","reg8","two","arr"])
        ini=r.choice([""]*3+[" = 0"," = 1"," = '1"])
        if w=="bit" : L.append(f"wire w{k} = {bit()};"); bits.append(f"w{k}")
        elif w=="wire": L.append(f"wire [7:0] v{k} = {val()};"); regs.append(f"v{k}")
        elif w=="latch": L.append(f"logic l{k}{ini}; always_latch if ({bit()}) l{k} = {bit()};"); bits.append(f"l{k}")
        elif w=="vlatch": L.append(f"logic [7:0] l{k}{ini}; always_latch if ({bit()}) l{k}{r.choice(['','','[3:0]'])} = {val()};"); regs.append(f"l{k}")
        elif w=="arr": L.append(f"logic [7:0] t{k} [2]; always_ff @({r.choice(['posedge','negedge'])} {r.choice(C)}) if ({bit()}) t{k}[{r.choice(['0','1',r.choice(bits)])}] <= {val()};"); regs+= [f"t{k}[0]",f"t{k}[1]"]
        elif w=="div": L.append(f"logic d{k}{ini}; always_ff @({r.choice(['posedge','negedge'])} {r.choice(C+bits[-1:])}) d{k} {r.choice(['<=','<=','<=','='])} {r.choice([f'~d{k}',bit()])};"); bits.append(f"d{k}")
        else:
            e=f"{r.choice(['posedge','negedge','edge'] if r.random()<.2 else ['posedge','negedge'])} {r.choice([*C,*C,r.choice(bits)])}"
            if r.random()<.25: e+=f" iff {bit()}"
            n=f"q{k}"; body=f"{n} <= {val()};"
            if r.random()<.4: body=f"if ({bit()}) {body}" + (f" else {n}[{r.randrange(4)}] <= {bit()};" if r.random()<.4 else "")
            if r.random()<.3 : s=r.choice(["rst",r.choice(bits)]); p=r.random()<.5; e+=f" or {'posedge' if p else 'negedge'} {s}"; body=f"if ({'' if p else '!'}{s}) {n} <= {r.choice(['0','5','255',r.choice(regs)])}; else begin {body} end"
            if mem and r.random()<.3: body=f"begin {body} if ({bit()}) m[{r.choice(regs)}[2:0]]{r.choice(['','','[3:0]'])} <= {val()}; end"; mem_w=1
            L.append(f"logic [7:0] {n}{ini}; always_ff @({e}) begin {body} end"); regs.append(n)
    x=r.choice(C); L.append(f"always_ff @(posedge {x}) y0 <= {val()};"); L.append(f"always_ff @(negedge {r.choice(C)} iff {bit()}) y1 <= y1 + {val()};" if r.random()<.5 else f"always_comb y1 = {val()};")
    L.append(f"assign y2 = {val()} ^ {regs[-1]};"); L.append("endmodule"); return "\n".join(L)+"\n"
