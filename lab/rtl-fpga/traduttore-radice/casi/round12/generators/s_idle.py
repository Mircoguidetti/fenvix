"""clocks that turn out not to be needed, with processes that write with =, iff, memories, latches in vectors"""
def make(name, r):
    per=[(2,0),(2,0),(4,0),(4,1),(6,1),(6,2)]; C=["clk","en","ck"][:r.choice([1,2,2,2,3])]
    L=["//C "+",".join(f"{c}={p}@{f}" for c,(p,f) in ((c,r.choice(per)) for c in C)), f"module {name}("+", ".join(f"input {c}" for c in C)+", input f, input [7:0] a, output logic [7:0] o, output [7:0] y);"]
    S=list(C); D=["f","a[0]","a[1]","1","0"]; ini=lambda: r.choice([""," = 0"," = 1"," = 1"])
    ed=lambda: r.choice(["posedge","posedge","negedge"])
    for k in range(r.randint(2,5)):
        q=r.random()
        if q<.35: L.append(f"logic l{k}{ini()}; always_latch if ({r.choice(['','!'])}{r.choice(S)}{r.choice(['','',' & '+r.choice(D[:3]),' ^ '+r.choice(S)])}) l{k} = {r.choice(['','!'])}{r.choice(D+S)};"); S.append(f"l{k}"); D.append(f"l{k}")
        elif q<.45: L.append(f"logic [1:0] l{k}; always_latch if ({r.choice(S)}) l{k}[{r.randrange(2)}] = {r.choice(D)}; always_latch if (!{r.choice(S)}) l{k}[1] = {r.choice(D)};" if r.random()<.0 else f"logic [1:0] l{k}{ini()}; always_latch if ({r.choice(S)}) l{k} = {{{r.choice(D)}, {r.choice(D)}}};"); S+= [f"l{k}[0]",f"l{k}[1]"]; D.append(f"^l{k}")
        elif q<.6: L.append(f"wire w{k} = {r.choice(S)} {r.choice('&|^')} {r.choice(D+S)};"); S.append(f"w{k}"); D.append(f"w{k}")
        elif q<.8: L.append(f"logic d{k}{ini()}; always @({ed()} {r.choice(S)}) d{k} {r.choice(['=','<='])} {r.choice(['~d'+str(k),*D])};"); S.append(f"d{k}"); D.append(f"d{k}")
        else: L.append(f"logic [1:0] n{k}; logic z{k}; always @({ed()} {r.choice(S)}) begin n{k} = n{k} + {r.choice(D)}; z{k} <= n{k}[1]; end"); S.append(r.choice([f"n{k}[0]",f"z{k}",f"n{k}[1]"])); D.append(f"z{k}")
    if r.random()<.6: L.append(f"logic [7:0] dead; always @({ed()} {r.choice(C)}) dead <= {r.choice(['dead','0'])};")
    mem=r.random()<.35
    if mem: L.append(f"logic [7:0] m [8]; always @({ed()} {r.choice(S)}{r.choice([' iff '+r.choice(D+S),'',''])}) if ({r.choice(D)}) m[a[2:0]]{r.choice(['','[3:0]'])} <= o + a;")
    v=lambda: r.choice(["o + 1","a","q","o ^ a",*(["m[a[5:3]]"]*3 if mem else []),"{q[6:0], "+r.choice(S+D)+"}"])
    L.append("logic [7:0] q;")
    for t in "oq":
        s=r.choice(S[len(C):] or S); e=f"{ed()} {s}"
        if r.random()<.3: e+=" iff "+r.choice(D+S)
        b=f"if ({r.choice(D+S)}) {t} <= {v()};"
        if r.random()<.25: x=r.choice(D[:3]+S); 
        else: x=None
        if x and x!=s: e+=f" or posedge {x}"; b=f"if ({x}) {t} <= {r.choice(['0','7'])}; else {b}"
        L.append(f"always @({e}) {b}")
    L.append(f"assign y = {r.choice(['q','q ^ o','{q[6:0], '+r.choice(S+D)+'}'])};"); return "\n".join(L+["endmodule"])+"\n"
