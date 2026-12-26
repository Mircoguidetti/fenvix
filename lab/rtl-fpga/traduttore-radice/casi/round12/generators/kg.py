"""clock trees of real chips on two or three clocks: clocks in a vector, in a struct, in an interface, made by a counter compared with a number, by a rom, by a function, by a generate chain; reset trees; registers that see clocks as data; `iff` with clocks and latches"""
def make(name,r):
    P=lambda *x:r.choice(x); ins=["clk","ck","c3"][:P(1,2,2,2,3)]; per={"clk":P("2@0","4@0","4@1","2@0"),"ck":P("2@0","6@1","6@2","10@3","4@0","4@1"),"c3":P("6@0","10@1","8@3","14@5","2@0")}
    B=["en","f","a[0]","a[3]"]; CK=[*ins]; W=["a","b"]; L=[]; pre=[]; O=[]; n=[0]; RS=["rst"]
    def id(k): n[0]+=1; return f"{k}{n[0]}"
    def ck(): return P(*CK)
    def bit(d=0): return P(*B) if r.random()<.45 or d>1 else P(f"{P(*W)}[{r.randrange(4)}]",f"({bit(d+1)} {P('&','|','^')} {bit(d+1)})",f"!{bit(d+1)}",f"({P(*W)} {P('==','<','>=')} {P(*W)})",ck(),f"(^{P(*W)})")
    def val(d=0): return P(*W) if r.random()<.4 or d>1 else P(f"({val(d+1)} {P('+','^','-','&')} {val(d+1)})",f"({bit(d+1)} ? {val(d+1)} : {val(d+1)})",f"{{{P(*W)}[2:0], {bit(d+1)}}}",f"({P(*W)} + 4'd1)")
    def ed(c=None): return f"{P('posedge','posedge','negedge')} {c or ck()}"
    def sens(): 
        c=ed(); q=r.random(); iff=f" iff ({bit()})" if r.random()<.2 else ""
        if q<.5: return f"@({c}{iff})",None
        x=P(*RS); return (f"@({c}{iff} or {P('posedge','posedge')} {x})",x)
    def reg():
        q=id("q"); s,x=sens(); L.append(f"logic [3:0] {q}{P('','',f' = {r.randrange(16)}')};"); d=f"{f'if ({bit()}) ' if r.random()<.4 else ''}{q} <= {val()};"; L.append(f"always_ff {s} {f'if ({x}) {q} <= {r.randrange(16)}; else ' if x else ''}{d}"); W.append(q); O.append((q,4))
    def lat():
        q=id("l"); g=P(ck(),ck(),f"({ck()} & {bit()})",f"({ck()} | {bit()})",bit()); L.append(f"logic [3:0] {q}; always_latch if ({P('','!')}{g}) {q} = {val()};"); W.append(q); O.append((q,4))
    def icg():
        q=id("g"); c=ck(); k=P(0,0,1)
        if k: pre.append(f"module {q}_m(input c, e, t, output z); reg l; always @(*) if (!c) l = e | t; assign z = c & l; endmodule"); L.append(f"wire {q}; {q}_m u_{q}({c}, {bit()}, {bit()}, {q});")
        else: L.append(f"logic {q}e; always_latch if (!{c}) {q}e = {bit()}; wire {q} = {c} && {q}e;"); B.append(q+"e")
        CK.append(q); O.append((q,1))
    def vec():
        q=id("v"); m=P(2,3); L.append(f"wire [{m-1}:0] {q}; "+" ".join(f"assign {q}[{j}] = {P(ck(),ck(),'~'+ck(),f'{ck()} & {bit()}',f'{ck()} ^ f',bit())};" for j in range(m))); CK.extend(f"{q}[{j}]" for j in range(m)); O.append((q,m))
    def st():
        q=id("s"); L.append(f"struct packed {{logic c, i; logic [1:0] r;}} {q}; assign {q}.c = {ck()}; assign {q}.i = ~{ck()}; assign {q}.r = {{2{{{bit()}}}}};"); CK.extend([q+".c",q+".i"]); B.append(q+".r[1]"); O.append((q,4))
    def itf():
        q=id("i"); pre.append(f"interface {q}_if(input logic c, input logic r); logic d2 = 0; logic en; wire gc = c & en; always_ff @({P('posedge','negedge')} c or posedge r) if (r) d2 <= 0; else d2 <= ~d2; endinterface\nmodule {q}_m({q}_if p, input [3:0] x, output logic [3:0] y); always_ff @(posedge p.{P('d2','c','gc')}{P('',' or posedge p.r')}) {'if (p.r) y <= 0; else ' if 0 else ''}y <= x + p.en; endmodule"); L.append(f"{q}_if {q}(.c({ck()}), .r({P(*RS)})); logic {q}n; always_ff @({ed()}) {q}n <= {bit()}; assign {q}.en = {q}n; wire [3:0] {q}y; {q}_m u_{q}({q}, {val()}, {q}y);"); CK.extend([q+".d2",q+".gc"]); W.append(q+"y"); O.append((q+"y",4))
    def cnt():
        q=id("n"); w=P(2,3,4); c=ck(); L.append(f"logic [{w-1}:0] {q} = {P(0,1)}; always_ff @({ed(c)}) {q} <= {P(f'{q} + 1',f'{q} == {w} ? 0 : {q} + 1',f'{{{q}[{w-2}:0], ~{q}[{w-1}]}}')}; wire {q}c = {P(f'{q}[{w-1}]',f'{q} == {r.randrange(1,3)}',f'{q} < 2',f'^{q}')}; "+P("",f"logic {q}d = 0; always_ff @({ed(c)}) {q}d <= {q}c;")); CK.append(q+"c"); B.append(q+"[0]"); O.append((q,w)); CK.extend([q+"d"] if q+"d = 0" in L[-1] else [])
    def chain():
        q=id("h"); m=P(2,3); L.append(f"wire [{m}:0] {q}; assign {q}[0] = {ck()}; for (genvar g = 0; g < {m}; g++) begin : {q}g logic t = 0; always_ff @(posedge {q}[g]) t <= ~t{P('',f' ^ {bit()}')}; assign {q}[g+1] = t; end"); CK.append(f"{q}[{m}]"); CK.append(f"{q}[1]"); O.append((q,m+1))
    def fun():
        q=id("u"); L.append(f"function automatic logic {q}f(input logic x, y, s); return {P('s ? x : y','x & y | s','x ^ (y & s)')}; endfunction logic {q}s; always_ff @(negedge {ck()}) {q}s <= {bit()}; wire {q} = {q}f({ck()}, {ck()}, {q}s);"); CK.append(q); O.append((q,1))
    def rs():
        q=id("r"); c=ck(); L.append(f"logic [1:0] {q}s; always_ff @(posedge {c} or posedge {P(*RS)}) ".replace("RS","")+f"XX {q}s <= '1; else {q}s <= {{{q}s[0], {P(chr(39)+'0',bit())[:0]}1'b0}}; wire {q} = {q}s[1]{P('',' | '+bit())};"); L[-1]=L[-1].replace("XX","if ("+L[-1].split("or posedge ")[1].split(")")[0]+")"); RS.append(q); O.append((q,1))
    def cdc():
        q=id("d"); L.append(f"logic {q}t = 0; always_ff @(posedge {ck()}) if ({bit()}) {q}t <= ~{q}t; logic [2:0] {q}; always_ff @({ed()}) {q} <= {{{q}[1:0], {q}t}}; wire {q}p = {q}[2] ^ {q}[1];"); B.append(q+"p"); O.append((q,3))
    def seen():
        q=id("z"); L.append(f"logic [3:0] {q}; always_ff @({ed()}) {q} <= {{{ck()}, {ck()}, {bit()}, {bit()}}};"); W.append(q); O.append((q,4))
    def mem():
        q=id("m"); d=P(4,16,64); a={4:"[1:0]",16:"",64:""}[d]; L.append(f"logic [3:0] {q} [{d}]; always_ff @({ed()}) if ({bit()}) {q}[{P(*W)}{a}] <= {val()}; logic [3:0] {q}o; "+P(f"always_ff @({ed()}) {q}o <= {q}[{P(*W)}{a}];",f"assign {q}o = {q}[{P(*W)}{a}];")); W.append(q+"o"); O.append((q+"o",4))
    for _ in range(r.randint(1,3)): P(icg,vec,st,itf,cnt,chain,fun,rs)()
    for _ in range(r.randint(2,6)): P(reg,reg,reg,lat,icg,vec,cnt,rs,cdc,seen,mem,itf,fun)()
    reg(); O=O[-12:]
    return "\n".join([f"//C {','.join(f'{c}={per[c]}' for c in ins)} rst",*pre,f"module {name}(input {', '.join(ins)}, rst, en, f, input [3:0] a, b, "+", ".join(f"output [{w-1}:0] o_{o}" for o,w in O)+");",*L,*(f"assign o_{o} = {o};" for o,w in O),"endmodule",""])
