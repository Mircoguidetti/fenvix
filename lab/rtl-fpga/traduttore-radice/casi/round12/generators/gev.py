"""tiny event soups: 2-5 processes with any event list (edges of inputs, registers, wires, bits of vectors; iff; level lists), = and <=, words, arrays, derived clocks, latches; 1-2 clocks"""
import random
def module(name,r):
    two=r.random()<.4; L=[]; b=["x","y"]; w=["d"]; outs=[]; n=[0]; ck=["clk"]+(["clk2"] if two else [])
    def nm(p): n[0]+=1; return f"{p}{n[0]}"
    def bit(): return r.choice([r.choice(b),r.choice(b),f"{r.choice(w)}[{r.randrange(2)}]",f"({r.choice(b)} {r.choice('&|^')} {r.choice(b)})",f"!{r.choice(b)}",f"({r.choice(w)} == {r.randrange(4)})"])
    def wd(): return r.choice([r.choice(w),r.choice(w),f"({r.choice(w)} + 1)",f"({r.choice(w)} ^ {r.choice(w)})",f"({bit()} ? {r.choice(w)} : {r.choice(w)})",f"{{{bit()}, {bit()}}}"])
    def ev(own=()):
        s=r.choice(ck+ck+[r.choice(b),r.choice(b),f"{r.choice(w)}[{r.randrange(2)}]"]); s=r.choice([s,s,s,f"({s} & {r.choice(b)})",f"({s} ^ {r.choice(b)})"]) ; e=f"{r.choice(['posedge','posedge','negedge','edge'])} {s}"
        if r.random()<.2: e+=f" iff {bit()}"
        return e
    def seq():
        q=nm("q"); isb=r.random()<.45; op=r.choice(["=","<=","<="]); e=ev(); rs=""
        if r.random()<.3: x=r.choice(b); p=r.random()<.5; e+=f" or {'posedge' if p else 'negedge'} {x}"; rs=f"if ({'' if p else '!'}{x}) {q} {op} {r.randrange(2 if isb else 4)}; else "
        elif r.random()<.12: e=" or ".join([r.choice(b),r.choice(w)])
        init=r.choice([""," = 0"," = 1"]); rhs=(r.choice([f"~{q}",bit(),bit()]) if isb else r.choice([f"{q} + 1",wd(),wd()])); g=r.choice(["",f"if ({bit()}) "]) if not rs else ""
        L.append(f"logic {'' if isb else '[1:0] '}{q}{init}; always @({e}) {rs}{g}{q} {op} {rhs};"); (b if isb else w).append(q); outs.append(q)
    def mem():
        m,q=nm("m"),nm("q"); op=r.choice(["=","<=","<="]); e=ev(); L.append(f"logic [1:0] {m} [0:{r.choice([1,3,3])}]; always @({e}) if ({bit()}) {m}[{r.choice(w)}] {op} {wd()}; "+r.choice([f"wire [1:0] {q} = {m}[{r.choice(w)}];",f"logic [1:0] {q}; always @({r.choice([e,ev()])}) {q} <= {m}[{r.choice(w)}];"])); w.append(q); outs.append(q)
    def comb():
        q=nm("w"); 
        if r.random()<.5: L.append(f"wire {q} = {bit()};"); b.append(q)
        else: L.append(f"logic [1:0] {q}; always_comb begin {q} = {wd()}; if ({bit()}) {q}[{r.randrange(2)}] = {bit()}; end"); w.append(q)
    def lat():
        q=nm("l"); L.append(f"logic {q}; always_latch if ({r.choice([r.choice(ck),'!'+r.choice(ck),bit()])}) {q} = {bit()};"); b.append(q); outs.append(q)
    def sam():
        q=nm("s"); L.append(f"logic [1:0] {q}; always @(posedge {r.choice(ck+b)}) {q} <= {r.choice([f'$past({r.choice(w)})',f'$past({r.choice(w)}, 2)',f'{{$rose({r.choice(b)}), $fell({r.choice(b)})}}',f'$sampled({r.choice(w)})'])};"); w.append(q); outs.append(q)
    def asr():
        q=nm("a"); L.append(f"logic [1:0] {q} = 0; assert property (@(posedge {r.choice(ck+b[:3])}) {bit()} {r.choice(['|->','|=>'])} {bit()}) {r.choice(['',f'{q} <= {q} + 1;'])} else {q} <= {wd()};"); w.append(q); outs.append(q)
    for f in [seq]+r.choices([seq,mem,comb,lat,sam,asr],weights=[6,2,3,2,1,1],k=r.randint(1,5)): f()
    if len(outs)<1: seq()
    return f"module {name}(input clk, input clk2, input x, y, input [1:0] d, output [{2*len(outs)-1}:0] o);\n  "+"\n  ".join(L)+f"\n  assign o = {{{', '.join('2'+chr(39)+'('+q+')' for q in outs)}}};\nendmodule\n","clk=2"+(",clk2="+r.choice(["2","4","6@1","6","4@1"]) if two else "")
