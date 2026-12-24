"""reader B, sixth pass: what happens at time zero when a parameter has switched something off: constant logic, `initial`, tied resets and enables, tables, functions that stay functions"""
def make(name, r):
    D=["wire k0 = 1'b0, k1 = 1'b1;"]; B=[]; one=["k0","k1","EN","!EN","rn","a[0]"]; vec=["a","b"]; outs=[]; n=[0]
    def new(p): n[0]+=1; return f"{p}{n[0]}"
    h=lambda: f"8'h{r.randrange(256):02x}"
    def v(const=None):
        k=r.random()
        if const or k<.3: return r.choice([h(),"8'(W)",f"(EN ? a : {h()})",f"({h()} & {{8{{1'(EN)}}}})"])
        if k<.7: return r.choice(vec)
        return f"({r.choice(vec)} {r.choice('+^&|')} {r.choice(vec+[h()])})"
    def b(): return r.choice(one) if r.random()<.6 else f"({r.choice(one)} {r.choice('&|^')} {r.choice(one)})"
    def comb():
        x=new("c"); D.append(f"reg [7:0] {x}{r.choice(['',' = '+h()])};"); 
        if r.random()<INI: B.append(f"initial {x} = {h()};")
        k=r.randrange(5)
        if k==0: B.append(f"always @(*) {x} = {v(True)};")
        elif k==1: B.append(f"always @(*) {x} = {v()};")
        elif k==2: B.append(f"always @(*) begin {x} = {v(True)}; if ({b()}) {x} = {v(r.random()<.5)}; end")
        elif k==3: B.append(f"always @(*) {x}[3:0] = 4'({v(True)}); always @(*) {x}[7:4] = 4'({v()});")
        else: B.append(f"always @({r.choice(one[:2])} or {r.choice(['a','b'])}) {x} = {r.choice(['a','b'])} & {v(True)};" if 0 else f"always @(*) if ({b()}) {x} = {v(True)}; else {x} = {v()};")
        vec.append(x); outs.append((x,8))
    def bit():
        x=new("t"); D.append(f"reg {x};"); 
        if r.random()<INI: B.append(f"initial {x} = {r.randrange(2)};")
        B.append(f"always @(*) {x} = {r.choice(['EN ? rn : ','','!EN | '])}1'b{r.randrange(2)};" if r.random()<.6 else f"always @(*) {x} = {b()};"); one.append(x); outs.append((x,1))
    def ff():
        x=new("q"); D.append(f"reg [7:0] {x}{r.choice(['',' = '+h()])};")
        if r.random()<.6: B.append(f"initial {x} = {h()};")
        rs=r.choice(one); k=r.random(); e=f"if ({b()}) " if r.random()<.4 else ""
        if k<.35: B.append(f"always @(posedge clk or negedge {rs}) if (!{rs}) {x} <= {h()}; else {e}{x} <= {v()};" if rs[0]!='!' and rs!='EN' and '[' not in rs else f"always @(posedge clk) {e}{x} <= {v()};")
        elif k<.5: B.append(f"always @(posedge clk) if ({b()}) {x} <= {h()}; else {e}{x} <= {x} + {v()};")
        else: B.append(f"always @(posedge clk) {e}{x} <= {v()} ^ {x};")
        vec.append(x); outs.append((x,8))
    def rom():
        m,q=new("m"),new("r"); D.append(f"reg [7:0] {m} [4]; integer {m}i; wire [7:0] {q} = {m}[{r.choice(['a[1:0]','2','b[3:2]'])}];"); B.append(f"initial for ({m}i=0;{m}i<4;{m}i={m}i+1) {m}[{m}i] = {m}i*{r.randrange(3,60)};" if r.random()<.6 else "initial begin "+" ".join(f"{m}[{i}] = {h()};" for i in range(4))+" end")
        if r.random()<.4: B.append(f"always @(posedge clk) if (a[0]) {m}[b[1:0]] <= {v()};")
        vec.append(q); outs.append((q,8))
    def func():
        f,q=new("f"),new("g"); src=r.choice(["8'd3"]+vec[2:]) if FN else "8'd3"
        D.append(f"function automatic [7:0] {f}(input [2:0] n, input [7:0] x); {f} = x ^ {src}; if (n != 0) {f} = {f}(n-3'd1, x + 8'd1) + 8'(n); endfunction"); D.append(f"wire [7:0] {q} = {f}(3'd{r.randrange(4)}, {v(r.random()<.5)});"); vec.append(q); outs.append((q,8))
    def ini():
        x=new("i"); D.append(f"reg [7:0] {x};"); B.append(f"initial begin {x} = {h()}; if (EN) {x} = 0; {x}[2:0] = 3'(W); end"); vec.append(x); outs.append((x,8))
    def latch():
        x=new("l"); D.append(f"reg [7:0] {x};"); B.append((f"initial {x} = {h()}; " if r.random()<.6 else "")+f"always @(*) if ({b()}) {x} = {v()};"); vec.append(x); outs.append((x,8))
    INI=r.choice([0,.6]); FN=r.random()<.5
    for _ in range(r.randrange(3,8)): r.choice([comb,comb,bit,bit,ff,ff,ff,rom,func,ini,latch])()
    if r.random()<.5: r.shuffle(B)
    p=", ".join(f"output [{w-1}:0] o{i}" for i,(_,w) in enumerate(outs))
    return f"//C clk=2@0 rn\nmodule {name} #(parameter EN = {r.choice([0,0,1])}, parameter W = {r.randrange(1,200)})(input clk, rn, input [7:0] a, b, {p});\n"+"\n".join(D+B)+"\n"+"\n".join(f"assign o{i} = {x};" for i,(x,_) in enumerate(outs))+"\nendmodule\n"
