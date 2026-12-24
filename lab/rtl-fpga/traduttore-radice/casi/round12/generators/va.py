"""reader A, seventh pass: small arrays used at constant places (Verilator makes plain variables of them), in every kind of process, with loops that stay loops and functions that stay functions"""
def make(name, r):
    D=[]; B=[]; outs=[]; regs=[]; wires=["a","b"]; n=[0]; bits=["s","a[0]","b[3]"]
    def new(p): n[0]+=1; return f"{p}{n[0]}"
    h=lambda: f"8'h{r.randrange(256):02x}"
    def atom(own=()):
        return r.choice([*wires,*regs,*own,*own,h()])
    def ex(own=(),d=0):
        k=r.random()
        if d>1 or k<.35: return atom(own)
        if k<.45: x=atom(own); return f"{{{x}[3:0],{x}[7:4]}}" if x[0]!='8' else x
        if k<.55: return f"({bit(own)} ? {ex(own,d+1)} : {ex(own,d+1)})"
        return f"({ex(own,d+1)} {r.choice(['+','^','&','|','-'])} {ex(own,d+1)})"
    def bit(own=()):
        x=r.choice([*wires,*regs,*own]); return r.choice(bits+[f"{x}[{r.randrange(8)}]",f"({x} > {h()})"])
    def arr():
        k=r.randrange(2,5); m=new("m"); D.append(f"logic [7:0] {m} [{k}];" if r.random()<.75 else f"typedef struct packed {{logic [2:0] h; logic [4:0] l;}} {m}_t; {m}_t {m} [{k}];")
        return m,[f"{m}[{i}]" for i in range(k)]
    def stmts(own,op,depth,loc=()):
        out=[]
        for _ in range(r.randrange(1,4)):
            k=r.random(); x=r.choice(own); see=[*own,*loc]
            if loc and r.random()<.4: x=r.choice(loc); o="="
            else: o=op
            part=r.choice(["","","","[3:0]","[7:4]","[2]"])
            if k<.55 or depth>1: out.append(f"{x}{part} {o} {'8' if part=='' else '4' if ':' in part else '1'}'({ex(see)});")
            elif k<.75: out.append(f"if ({bit(see)}) begin {stmts(own,op,depth+1,loc)} end"+(f" else begin {stmts(own,op,depth+1,loc)} end" if r.random()<.5 else ""))
            elif k<.9 and loc:
                i=new("i"); out.append(r.choice([f"for (int {i}=0;{i}<cnt;{i}++) begin {stmts(own,op,2,loc)} end", f"/*verilator unroll_disable*/ for (int {i}=0;{i}<3;{i}++) begin {stmts(own,op,2,loc)} end", f"for (int {i}=0;{i}<3;{i}++) begin {stmts(own,op,2,loc)} end"]))
            elif loc and fn: out.append(f"{r.choice(loc)} = {r.choice(fn)}(2'd{r.randrange(3)}, {ex(see)});")
            else: out.append(f"{x} {o} {ex(see)};")
        return " ".join(out)
    fn=[]
    def seq():
        ms=[arr() for _ in range(r.randrange(1,3))]; own=[e for _,es in ms for e in es]
        if r.random()<.6:
            f=new("f"); e=r.choice(own); e2=r.choice(own); D.append(f"function automatic logic [7:0] {f}(input [1:0] n, input [7:0] x); return n == 0 ? x ^ {e2} : {f}(n-2'd1, x + {e}); endfunction"); fn.append(f)
        l1,l2=new("t"),new("t"); loc=[l1,l2]; op=r.choice(["<=","<=","<=","="])
        init="" if op!="<=" or r.random()<.5 else ""
        body=f"logic [7:0] {l1}, {l2}; {l1} = {ex(own)}; {l2} = {ex(own)}; "+stmts(own,op,0,loc)+" "+stmts(own,op,0,loc)+f" {r.choice(own)} {op} {r.choice(loc)};"
        rst=""
        if r.random()<.4 and op=="<=": m,es=r.choice(ms); rst=f"if (s) {m} <= '{{default:0}}; else "
        if fn: fn.clear()
        B.append(f"always_ff @(posedge clk) {rst}begin {body} end")
        for e in own: outs.append(e); regs.append(e) if op=="<=" else None
        if op=="=": pass
    def comb():
        m,es=arr(); 
        body=" ".join(f"{e} = {ex()};" for e in es)+" "+stmts(es,"=",0,[])
        B.append(f"always_comb begin {body} end")
        for e in es: outs.append(e); wires.append(e)
    def latch():
        m,es=arr(); B.append(f"always_latch begin "+" ".join(f"if ({r.choice(['s','a[0]','b[1]'])}) {e} = {ex()};" for e in es)+" end")
        for e in es: outs.append(e); wires.append(e)
    def split():
        m,es=arr()
        for e in es: B.append(r.choice([f"always_ff @(posedge clk) {e} <= {ex()};", f"always_ff @(posedge clk) if ({bit()}) {e}[3:0] <= 4'({ex()}); else {e}[7:4] <= 4'({ex()});"])); outs.append(e)
        regs.extend(es)
    for _ in range(r.randrange(2,5)): r.choice([seq,seq,seq,comb,comb,latch,split])()
    p=", ".join(f"output logic [7:0] o{i}" for i in range(len(outs)))
    return f"//C clk=2@0\nmodule {name}(input clk, s, input [7:0] a, b, input [1:0] cnt, {p});\n"+"\n".join(D+B)+"\n"+"\n".join(f"assign o{i} = {x};" for i,x in enumerate(outs))+"\nendmodule\n"
