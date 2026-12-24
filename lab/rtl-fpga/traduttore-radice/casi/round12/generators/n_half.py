"""procedural code: temporaries written on some paths, or in pieces, and read in the middle; nested loops with break/continue/return/disable; functions and tasks (automatic and static) that write several things"""
import random
def make(r,top):
    ck={"clk":(2,0)}; W=r.choice([4,5,8,8,16,33,64,65]); L=[]; outs=[]; F=[]; n=[0]
    src=["a","b","c"]; bits=["x[0]","x[1]","x[2]","x[3]","(a<b)","(a==c)","b[0]","^a"]
    def nm(p): n[0]+=1; return f"{p}{n[0]}"
    def E(v,d=0):
        k=r.randrange(12); x=r.choice(v)
        if d>1 or k<3: return x
        return [f"({x} + {E(v,d+1)})",f"({x} ^ {E(v,d+1)})",f"({r.choice(bits)} ? {x} : {E(v,d+1)})",f"({x} - {W}'d{r.randrange(8)})",f"({x} & {E(v,d+1)})",f"({x} >> 1)",f"{{{x}[{W-2}:0],{r.choice(bits)}}}",f"({x} | {E(v,d+1)})",f"(~{x})"][k-3]
    def lhs(t):
        k=r.randrange(7); h=W//2
        return [t,t,t,f"{t}[{h-1}:0]",f"{t}[{W-1}:{h}]",f"{t}[{r.randrange(W)}]",f"{t}[x[1:0]]"][k]
    def body(tmps,rd,depth,loop,init):
        "statements; init: set of tmps that are surely written"
        out=[]
        for _ in range(r.randint(1,3)):
            k=r.randrange(14); t=r.choice(tmps); v=rd+sorted(init)
            if k<4: l=lhs(t); out.append(f"{l} = {E(v)};"); 
            elif k<7 and depth<3: 
                i1=set(init); out.append(f"if ({r.choice(bits)}) begin {body(tmps,rd,depth+1,loop,i1)} end"+(f" else begin {body(tmps,rd,depth+1,loop,set(init))} end" if r.random()<.6 else ""))
            elif k==7 and depth<2 and loop<2:
                i=nm("i"); lb=nm("L"); N=r.choice([2,3,4]); b=body(tmps,rd+[f"{W}'({i})"],depth+1,loop+1,set(init)); 
                j=r.choice([f"if ({r.choice(bits)}) break;",f"if ({r.choice(bits)} && {i}==1) continue;",f"if (a[{i}]) break;",f"if (b[{i}]) continue;",""]); b2=r.choice(["",f"{r.choice(tmps)}[{i}] = {r.choice(bits)};",f"{r.choice(tmps)} = {r.choice(sorted(init) or rd)} + {i};"])
                out.append(f"for (int {i}=0; {i}<{N}; {i}++) begin : {lb} {b} {j} {b2} "+(f"if (c[{i}]) disable {lb};" if r.random()<.15 else "")+" end")
            elif k==8: out.append(f"case (x[2:1]) 2'd0: {lhs(t)} = {E(v)}; 2'd1,2'd3: begin {lhs(r.choice(tmps))} = {E(v)}; end "+(f"default: {t} = {E(v)};" if r.random()<.5 else "")+" endcase")
            elif k==9: q=r.choice(tmps); out.append(f"{lhs(t)} = {q}[{r.randrange(W)}];" if q in init else f"{t} = {E(v)};")
            elif k==10 and init: q=r.choice(sorted(init)); out.append(f"{{{t}[0], {q}}} = {{{q}[0], {E(v)}}};" if t!=q else f"{q}[{W-1}:1] = {q}[{W-2}:0];")
            elif k==11 and F: f,arity=r.choice(F); out.append(f"{t} = {f}({', '.join(E(v,1) for _ in range(arity))});")
            elif k==12: out.append(f"{t} {r.choice(['+=','^=','|=','-='])} {E(v)};" if t in init else f"{t} = {E(v)};")
            else: out.append(f"{t} = {E(v)};"); init.add(t)
            if out[-1].startswith(f"{t} ="): init.add(t)
        return " ".join(out)
    for _ in range(r.choice([0,1,1,2])):
        f=nm("f"); ar=r.choice([1,2]); auto=r.choice(["automatic","automatic","","static"]); ret=r.randrange(3)
        i=nm("i")
        b=[f"logic [{W-1}:0] t; t = p0; for (int {i}=0;{i}<{r.choice([2,3,4])};{i}++) begin if (t[{i}]) return t + {i}; t = t ^ (p0 >> 1); end return t;",f"{f} = p0; if (p0[0]) {f} = {f} + 1; if (p0[1]) return {f}; {f}[0] = p0[{W-1}];",f"logic [{W-1}:0] t; {'t = 0; ' if r.random()<.8 else ''}if (p0[0]) t = p0; else t[{W//2}:0] = p0[{W//2}:0]; {f} = t;"][ret]
        L.append(f"function {auto} logic [{W-1}:0] {f}("+", ".join(f"input logic [{W-1}:0] p{k}" for k in range(ar))+f"); {b} endfunction"); F.append((f,ar))
    rd=list(src)
    for _ in range(r.randint(1,4)):
        k=r.randrange(4); T=[nm("t") for _ in range(r.choice([1,2,3]))]; o=nm("o"); outs.append(o)
        L.append(f"logic [{W-1}:0] {', '.join(T)};"); init=set()
        pre=" ".join(f"{t} = {E(rd)};" for t in T if r.random()<(.8 if k!=2 else .4) and not init.add(t))
        b=body(T,rd,0,0,init)
        if k<2: L.append(f"always_comb begin {pre} {b} {o} = {E(rd+T)}; end")
        elif k==2: L.append(f"always_ff @(posedge clk) begin {pre} {b} {o} <= {E(rd+T+[o])}; end")
        else: L.append(f"always_ff @(posedge clk or negedge rst_n) if (!rst_n) {o} <= {r.randrange(4)}; else begin {pre} {b} {o} <= {E(rd+T+[o])}; end")
        if r.random()<.25: q=nm("o"); outs.append(q); L.append(f"assign {q} = {T[0]};")
        rd.append(o)
    return f"module {top}(input clk, rst_n, input [{W-1}:0] a, b, c, input [3:0] x, "+", ".join(f"output logic [{W-1}:0] {o}" for o in outs)+");\n  "+"\n  ".join(L)+"\nendmodule\n",ck
