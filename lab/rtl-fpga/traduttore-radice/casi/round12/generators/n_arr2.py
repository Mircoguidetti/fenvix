"""arrays used inside one process with =, half written and read again, copied whole, given to submodules, on derived clocks, with latches; local arrays in combinational processes; arrays of structs through functions"""
import random
def make(r,top):
    ck={"clk":(2,0)}
    if r.random()<.25: ck["clk2"]=r.choice([(6,1),(4,0),(10,3)])
    W=r.choice([2,4,8,8,16,40]); D=r.choice([2,3,4,4,5,8]); aw=max(1,(D-1).bit_length()); L=[]; outs=[]; P=[]; n=[0]; H=W//2
    def nm(p): n[0]+=1; return f"{p}{n[0]}"
    cl=list(ck); mems=[]; vals=["d","e"]; bits=["s[0]","s[1]","s[2]","we","(d<e)"]
    if r.random()<.4: g=nm("g"); L.append(f"logic {g}l; always_latch if (!clk) {g}l = we | s[3]; wire {g} = clk & {g}l;"); cl.append(g)
    if r.random()<.3: g=nm("g"); L.append(f"logic {g}; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {g} <= 0; else {g} <= ~{g};"); cl.append(g)
    clk=lambda: f"{r.choice(['posedge','posedge','posedge','negedge'])} {r.choice(cl)}"
    A=lambda: r.choice(["a","b","c","a",str(r.randrange(D)),"a^c"]+(["a+1'b1"] if D in(2,4,8) else []))
    def V(m=None,d=0):
        k=r.randrange(9)
        if m and k<4: return f"{m}[{A()}]"
        if k<6 or d: return r.choice(vals)
        return r.choice([f"({V(m,1)} + {V(m,1)})",f"({V(m,1)} ^ {V(m,1)})",f"({r.choice(bits)} ? {V(m,1)} : {V(m,1)})"])
    def piece(): return r.choice(["","","",f"[{H-1}:0]",f"[{W-1}:{H}]",f"[{r.randrange(W)}]",f"[s[0]]"])
    def stm(m,op,k): 
        out=[]
        for _ in range(k):
            q=r.randrange(8); x=f"{m}[{A()}]{piece()} {op} {V(m)};"
            if q<3: out.append(x)
            elif q<6: out.append(f"if ({r.choice(bits)}) {x}"+(f" else {m}[{A()}]{piece()} {op} {V(m)};" if r.random()<.4 else ""))
            elif q==6: i=nm("i"); out.append(f"for (int {i}=0;{i}<{D};{i}++) "+r.choice([f"if ({i} != a) {m}[{i}] {op} {m}[{i}] ^ d;",f"if (s[{i}%4]) {m}[{i}]{piece()} {op} {V(m)};",f"{m}[{i}] {op} {m}[({i}+1)%{D}];",f"if ({m}[{i}] == e) begin {m}[{i}] {op} d; break; end"]))
            else: i=nm("i"); out.append(f"for (int {i}={D-1};{i}>0;{i}--) {m}[{i}] {op} {m}[{i}-1]; {m}[0] {op} {V()};")
        return " ".join(out)
    for _ in range(r.choice([1,2,2,3])):
        m=nm("m"); k=r.randrange(8); q=nm("q"); L.append(f"logic [{W-1}:0] {m} [0:{D-1}]; logic [{W-1}:0] {q};"); o=q
        rst=r.random()<.4; cz=clk(); hd=f"always @({cz}{' or negedge rst_n' if rst else ''}) "+(f"if (!rst_n) begin for (int i=0;i<{D};i++) {m}[i] OP {r.choice(['0','i'])}; end else " if rst else "")
        if k<2: L.append(hd.replace("OP","=")+f"begin {stm(m,'=',r.randint(1,3))} end always_ff @({cz.replace('posedge','X').replace('negedge','posedge').replace('X','negedge') if r.random()<.5 else cz}) {q} <= {V(m)};")
        elif k==2: L.append(hd.replace("OP","=")+f"begin {stm(m,'=',r.randint(1,3))} {q} = {V(m)}; end")
        elif k<5: L.append(hd.replace("OP","<=")+f"begin {stm(m,'<=',r.randint(1,4))} end assign {q} = {V(m)};")
        elif k==5: L.append(f"always_comb begin for (int i=0;i<{D};i++) {m}[i] = {r.choice(['d + i','e >> i','0'])}; {stm(m,'=',r.randint(1,4))} {q} = {V(m)}; end")
        elif k==6: L.append(f"always_latch if ({r.choice(['clk','!clk','we'])}) begin "+r.choice([f"for (int i=0;i<{D};i++) if (s[i%4]) {m}[i] = d ^ i;",f"{m}[a] = d;",f"{m}[a]{piece()} = e; {m}[b] = d;"])+f" end assign {q} = {m}[{A()}];")
        else: 
            z=nm("sub"); P.append(f"module {top}_{z}(input clk, input [{W-1}:0] x [0:{D-1}], input [{aw-1}:0] a, output logic [{W-1}:0] y [0:{D-1}], output [{W-1}:0] o); always_ff @(posedge clk) begin y <= x; y[a] <= x[0]; end assign o = y[a]; endmodule")
            src=r.choice(mems) if mems else None
            if src is None: src=nm("w"); L.append(f"wire [{W-1}:0] {src} [0:{D-1}]; for (genvar i=0;i<{D};i++) assign {src}[i] = d + i;")
            L.append(f"{top}_{z} u{z}({r.choice(cl)}, {src}, b, {m}, {q});")
        mems.append(m); vals.append(q); outs.append(q)
    return "\n".join(P)+f"\nmodule {top}({', '.join('input '+c for c in ck)}, input rst_n, we, input [3:0] s, input [{aw-1}:0] a, b, c, input [{W-1}:0] d, e, "+", ".join(f"output [{W-1}:0] o{q}" for q in outs)+f", output logic [{W-1}:0] all);\n  "+"\n  ".join(L)+"\n  "+" ".join(f"assign o{q} = {q};" for q in outs)+f" always_comb begin all = 0; for (int i=0;i<{D};i++) all = all*3 + {mems[0]}[i]; end\nendmodule\n",ck
