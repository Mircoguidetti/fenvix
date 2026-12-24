"""reader A, seventh pass: functions and tasks that call themselves, with input, output, inout, ref and const ref arguments, locals, globals, arrays, called with the same variable twice, in every kind of statement"""
def make(name, r):
    n=[0]; F=[]; B=[]; D=["logic [7:0] g0, g1, g2, r0, r1, r2, w0;","logic [7:0] m [4];","logic [7:0] k [2];","assign w0 = r0 ^ {r1[3:0], r1[7:4]};"]; fs=[]
    def new(p): n[0]+=1; return f"{p}{n[0]}"
    h=lambda: f"8'h{r.randrange(256):02x}"
    def ex(vs,d=0):
        q=r.random()
        if d>1 or q<.35: return r.choice([*vs,*vs,h()])
        if q<.45: return f"({ex(vs,d+1)} > {ex(vs,d+1)} ? {ex(vs,d+1)} : {ex(vs,d+1)})"
        return f"({ex(vs,d+1)} {r.choice('+-^&|')} {ex(vs,d+1)})"
    def func():
        f=new("f"); task=r.random()<.55; args=[]; own=r.choice(["g0","g1","g2"])
        for _ in range(r.randrange(1,4)): args.append((r.choice(["input","input","output","inout","inout","ref","const ref"] if task else ["input","input","const ref"]),new("p")))
        rd=[a for d,a in args if d!="output"]; wr=[a for d,a in args if d in("output","inout","ref")]; loc=new("l"); see=[*rd,loc]
        glob=r.random()<.4
        if glob: see.append(own); wr.append(own)
        if r.random()<.2: see.append(r.choice(["r0","w0","k[0]","k[1]"]))
        st=[f"{a} = {ex(see)};" for d,a in args if d=="output"]; see+= [a for d,a in args if d=="output"]; wr.append(loc)
        def stm(d=0):
            q=r.random(); x=r.choice(wr)
            if q<.6 or d: return f"{x}{r.choice(['','','','[3:0]'])} = 8'({ex(see)});"
            if q<.85: return f"if ({ex(see)} > {h()}) begin {stm(1)} {stm(1)} end"+(f" else {stm(1)}" if r.random()<.5 else "")
            i=new("i"); return f"for (int {i}=0;{i}<3;{i}++) begin {stm(1)} if ({x}[{i}]) {stm(1)} end"
        st+=[stm() for _ in range(r.randrange(1,4))]
        inner=[r.choice([a,a,*(b for e,b in args if e not in("output","const ref","input"))]) if d in("inout","ref","output") else (r.choice(rd) if d=="const ref" else ex(see)) for d,a in args]
        used=set()
        rec=f"{f}(n-2'd1, {', '.join(inner)})"
        decl=", ".join(["input logic [1:0] n"]+[f"{d} logic [7:0] {a}" for d,a in args])
        cond=f"n != 0{' && '+ex(see)+' > '+h() if r.random()<.3 else ''}"
        if task: F.append(f"task automatic {f}({decl}); logic [7:0] {loc}; {loc} = {ex(rd or [h()])}; {' '.join(st)} if ({cond}) {rec}; {stm(1) if r.random()<.5 else ''} endtask")
        else: F.append(f"function automatic logic [7:0] {f}({decl}); logic [7:0] {loc}; {loc} = {ex(rd)}; {' '.join(st)} if ({cond}) return {rec} ^ {ex(see)}; return {ex(see)}; endfunction")
        fs.append((f,task,args,own if glob else None))
    for _ in range(r.randrange(1,4)): func()
    def call(f,vs,tg):
        nm,task,args,own=f; a=[r.choice(["1","2","3","a[1:0]"])]
        for d,_ in args: a.append(r.choice(tg) if d in("output","inout","ref") else r.choice([v for v in vs if v!='w0' and '(' not in v]) if d=="const ref" else ex(vs))
        return f"{nm}({', '.join(a)})",task
    gs=["g0","g1","g2"]; r.shuffle(gs); outs=[]
    for g in gs[:r.randrange(1,3)]:
        ff=r.random()<.7; t,u=new("t"),new("t"); mine=[f for f in fs if f[3] in (None,g)]
        if not mine: continue
        vs=["a","b",g,t,u]+(["r0","r1","w0"] if ff else []); tg=[g,t,u]+(["k[a[0]]"] if 0 else []); s=[f"{g} = {ex(['a','b'])}; {t} = {ex(['a','b'])}; {u} = {ex(['a','b'])};"]
        for _ in range(r.randrange(1,5)):
            c,task=call(r.choice(mine),vs,tg); x=r.choice(tg)
            if task: s.append(c+";" if r.random()<.7 else f"if ({ex(vs)} > {h()}) {c};")
            else: s.append(r.choice([f"{x} = {c} + {ex(vs)};",f"if ({c} > {h()}) {x} = {ex(vs)};",f"{x} = {ex(vs)} ^ {c};"]))
        o=new("o"); D.append(f"logic [7:0] {o};"); outs.append(o); outs.append(g)
        s.append(f"{o} {'<=' if ff else '='} {r.choice([t,u])} ^ {g};"); B.append(f"{'always_ff @(posedge clk)' if ff else 'always_comb'} begin logic [7:0] {t}, {u}; {' '.join(s)} end")
    B.append("always_ff @(posedge clk) begin r0 <= a ^ r1; r1 <= r2 + b; r2 <= a; k[0] <= r0; k[1] <= k[0]; end")
    p=", ".join(f"output [7:0] q{i}" for i in range(len(outs)))
    return f"//C clk=2@0\nmodule {name}(input clk, input [7:0] a, b, {p});\n"+"\n".join(D+F+B)+"\n"+"\n".join(f"assign q{i} = {x};" for i,x in enumerate(outs))+"\nendmodule\n"
