"""small processes of logic, latches and clocks with cases that look full, values read half way, one-bit conditions"""
def make(name,r):
    ins=["a","b","c","d"]; P=["input clk","input a,b,c,d","input [1:0] s","input [2:0] t"]; out=[]
    np=r.randint(1,3)
    for p in range(np):
        kind=r.choice(["comb","comb","latch","latch","ff","ffb"]); vs=[(f"v{p}{k}",r.choice([1,1,2,3])) for k in range(r.randint(1,3))]
        rd=ins+["s[0]","s[1]","t[2]","(&s)","(|t[1:0])","(s==2)","(s!=1)","(t<5)","(t>=6)"]+[v if w==1 else f"{v}[{r.randrange(w)}]" for v,w in vs]
        loc=r.random()<.3
        def c(d=2):
            k=r.random()
            if d==0 or k<.35: return r.choice(rd)
            if k<.55: return f"({c(d-1)} {r.choice(['&','&&'])} {c(d-1)})"
            if k<.75: return f"({c(d-1)} {r.choice(['|','||'])} {c(d-1)})"
            if k<.85: return f"!({c(d-1)})" 
            if k<.93: return f"({c(d-1)} ^ {c(d-1)})"
            return f"({c(d-1)} ? {c(d-1)} : {c(d-1)})"
        def e(w):
            k=r.random()
            if kind=="latch" and r.random()<.7: return r.choice([f"{w}'(s)",f"{w}'(t)",f"{w}'(a)",f"{w}'d{r.randrange(1<<w)}",f"{w}'({{c,d,b}})"])
            if w==1: return c(2)
            if k<.25: return f"{w}'({r.choice(['s','t'])})"
            if k<.5: v,x=r.choice(vs); return f"{w}'({v})"
            if k<.7: return "{"+",".join(c(1) for _ in range(w))+"}"
            if k<.85: v,x=r.choice(vs); return f"{w}'({v} + {r.choice(['s','t',v])})"
            return f"{w}'d{r.randrange(1<<w)}"
        op="<=" if kind=="ff" else "="
        def st(d):
            k=r.random(); v,w=r.choice(vs); blk=lambda: "begin "+" ".join(st(d-1) for _ in range(r.choice((1,1,2))))+" end"
            if d==0 or k<.4:
                if w>1 and r.random()<.25: return f"{v}[{r.randrange(w)}] {op} {e(1)};"
                return f"{v} {op} {e(w)};"
            if k<.7: q=c(1); return f"if ({q}) {blk()}"+(f" else {blk()}" if r.random()<.5 else f" else if (!({q})) {blk()}" if r.random()<.5 else "")
            if k<.9:
                x=r.choice(["s","{a,b}","{b,"+(vs[0][0] if vs[0][1]==1 else vs[0][0]+"[0]")+"}"]); it=[0,1,2,3]; r.shuffle(it); 
                if r.random()<.25: it=it[:3]
                if r.random()<.25 and len(it)==4: return f"case({x}) {it[0]},{it[1]}: {blk()} {it[2]}: {blk()} {it[3]}: {blk()} endcase"
                return f"{r.choice(['case','case','unique case' if len(it)==4 else 'case','casez'])}({x}) "+" ".join(f"2'd{i}: {blk()}" for i in it)+(f" default: {blk()}" if r.random()<.2 else "")+" endcase"
            x=[c(1) for _ in range(2)]; return f"case(1'b1) {x[0]}: {blk()} {x[1]}: {blk()} default: {blk()} endcase"
        body="\n  ".join(st(2) for _ in range(r.randint(2,3)))
        init=" ".join(f"{v} = {r.choice(["s","t","a","0","{c,d}"])};" for v,w in vs if r.random()<.85) if kind=="comb" else ""
        for v,w in vs: P.append(f"output logic [{w-1}:0] {v}")
        en=r.choice(["","","if (d) ","if (clk) "]) if kind=="latch" else ""
        h={"comb":r.choice(["always_comb","always @*"]),"latch":r.choice(["always_latch","always @*"]),"ff":"always_ff @(posedge clk)","ffb":r.choice(["always @(posedge clk)","always @(posedge clk or posedge d)"])}[kind]
        out.append(f" {h} {en}begin {init}\n  {body}\n end\n")
    return f"//C clk=2\nmodule {name}("+", ".join(P)+");\n"+"".join(out)+"endmodule\n"
