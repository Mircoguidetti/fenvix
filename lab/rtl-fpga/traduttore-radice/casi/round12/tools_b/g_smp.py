"""assertions with actions on the values that the circuit uses, $past/$rose/$fell/$stable/$changed with gates and depth, on clocks from outside and made inside, functions and tasks that write variables of the module, several processes that share them, immediate assertions, cover, properties with |=> and ##"""
import random
def make(r,top):
    n=r.randint; two=r.random()<.45; cl=["clk"]+["ck2"]*two; B=[]; V={"a":1,"b":1,"rn":1,"v":4,"w":8}; o=[]
    B.append(f" reg dv; always @(posedge {r.choice(cl)} or negedge rn) if(!rn) dv<=0; else dv<=~dv; reg lt; always_latch if(!clk) lt=a|v[0]; wire gk=clk&lt; wire [3:0] sm=v+w[3:0]; wire any=|w; reg rs; always @(posedge clk or negedge rn) if(!rn) rs<=0; else rs<=1;")
    V.update(sm=4,any=1); cks=cl*3+["dv","gk","~"+cl[0]]
    B.append(" reg [7:0] cn; reg [3:0] tm; function automatic [7:0] bump(input [7:0] x); bump=x+cn; cn=cn+x[1:0]; endfunction task lay(input [3:0] x); begin tm=tm^x; if(x[0]) cn=cn-1; end endtask")
    def bit():
        x=r.choice(list(V)); w=V[x]; t=x if w==1 else f"{x}[{n(0,w-1)}]"; c=r.random()
        return t if c<.5 else f"({x}=={n(0,min(3,(1<<w)-1))})" if c<.7 else f"!{t}" if c<.8 else f"({t}{r.choice(['&&','||','^'])}{r.choice(['a','b'])})"
    def smp():
        x=r.choice([y for y in V if y not in("sm","any")] if r.random()<.85 else list(V)); c=n(0,6)
        return [f"$past({x})",f"$past({x},{n(1,3)})",f"$rose({x})",f"$fell({x})",f"$stable({x})",f"$changed({x})",f"$past({x},1,{r.choice(['a','b'])})"][c]
    for k in range(n(3,6)):
        q=f"q{k}"; w=r.choice([1,4,8]); c=n(0,8); ck=r.choice(cks); e=r.choice(["posedge","posedge","negedge"]); o.append((q,w)); V[q]=w
        if c<=2: B.append(f" reg [{w-1}:0] {q}; always @({e} {ck}) {'if('+bit()+') ' if r.random()<.4 else ''}{q}<={r.choice([smp(),smp()+'+'+r.choice(list(V)),bit()+'?'+smp()+':'+q])};")
        elif c==3: B.append(f" reg [{w-1}:0] {q}; ap{k}: assert property (@({e} {ck}) {'disable iff(!rn) ' if r.random()<.5 else ''}{bit()} {r.choice(['|->','|=>','|-> ##1'])} {r.choice([bit(),smp()])}) {q}<={q}+1; else {q}<={r.choice(['w','v','sm',q+'-1'])};")
        elif c==4: B.append(f" reg [{w-1}:0] {q}; always @({e} {ck}) begin assert({bit()}) {q}<={q}+1; else {q}<=w; if({bit()}) as{k}: assume({bit()}) else {q}<=~{q}; end")
        elif c==5: B.append(f" reg [{w-1}:0] {q}; always @({e} {r.choice(cl)}) begin {q}<=bump(w); if({bit()}) lay(v); end") if not any("lay(v)" in x for x in B) else B.append(f" reg [{w-1}:0] {q}; always @({e} {ck}) {q}<=cn+tm;")
        elif c==6: B.append(f" reg [{w-1}:0] {q}; always @({e} {ck} or negedge rs) if(!rs) {q}<=0; else {q}<={q}+{smp()};")
        elif c==7: B.append(f" reg [{w-1}:0] {q}; property p{k}(x,y); @({e} {ck}) x |-> y; endproperty assert property(p{k}({bit()},{smp()})) else {q}<={q}^{r.choice(['w','cn'])};")
        else: B.append(f" reg [{w-1}:0] {q}; sequence s{k}; {bit()} ##1 {bit()}; endsequence assert property(@(posedge {r.choice(cl)}) s{k} |-> {bit()}) else {q}<={q}+1;")
    B.append(" initial begin cn=0; tm=0; end" if r.random()<.5 else "")
    outs=o+[("cn",8),("tm",4),("dv",1)]
    ports=[f"input {c}" for c in cl]+["input rn,a,b,input [3:0] v,input [7:0] w"]+[f"output [{w-1}:0] o_{x}" for x,w in outs]
    return f"module {top}({', '.join(ports)});\n"+"\n".join(B)+"\n"+"".join(f" assign o_{x}={x};\n" for x,_ in outs)+"endmodule\n",{"clk":(2,0),**({"ck2":r.choice([(2,0),(6,1),(4,0),(6,2)])} if two else {})}
