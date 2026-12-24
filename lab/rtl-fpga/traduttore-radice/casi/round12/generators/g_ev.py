"""strange but legal event controls: incomplete lists, lists on data, edges of bits of registers, of comparisons, of struct fields and array elements, iff, latches, = and <= clocks, resets made of logic, initial blocks, functions with memory, hierarchical writes, assertions with actions, $past"""
import random
def make(r,top):
    n=r.randint; two=r.random()<.5
    ins=[("a",1),("b",1),("rst",1),("rst_n",1),("v",4),("w",8)]; clocks=["clk"]+["ck2"]*two
    D=[]; B=[]; regs=[]; V=dict(ins); order=[x for x,_ in ins]
    nm=[0]
    def new(p): nm[0]+=1; return f"{p}{nm[0]}"
    def ref(x):
        w=V[x]
        return x if w==1 or r.random()<.5 else f"{x}[{n(0,w-1)}]"
    def bit(av):
        c=r.random(); x=r.choice(av)
        if c<.45: return ref(x) if V[x]==1 else f"{x}[{n(0,V[x]-1)}]"
        if c<.55: return f"(^{x})"
        if c<.65: return f"({x}=={n(0,min(9,(1<<V[x])-1))})"
        if c<.75: return f"(~{bit(av)})"
        if c<.9: return f"({bit(av)} {r.choice('&|^')} {bit(av)})"
        return f"({x}<{r.choice(av)})"
    def ex(av,d=2):
        c=r.random(); x=r.choice(av)
        if d==0 or c<.3: return ref(x)
        if c<.7: return f"({ex(av,d-1)} {r.choice(['+','-','^','&','|'])} {ex(av,d-1)})"
        if c<.8: return f"({bit(av)} ? {ex(av,d-1)} : {ex(av,d-1)})"
        if c<.85: return f"{{{ref(x)},{ref(r.choice(av))}}}"
        if c<.9: return f"~{ref(x)}"
        return str(n(0,15))
    todo=[]
    names=[]
    for _ in range(n(3,7)):
        w=r.choice([1,1,4,4,8]); x=new("q"); V[x]=w; names.append(x); D.append(f" reg [{w-1}:0] {x}{' = '+str(n(0,(1<<w)-1)) if r.random()<.4 else ''};")
    wires=[]
    base=[x for x,_ in ins]
    done=list(names); r.shuffle(done)
    avail=base+names
    ck_av=base+names
    def clock():
        c=r.random()
        if c<.5: return r.choice(clocks)
        if c<.65: return f"g{n(0,1)}"
        x=r.choice(names); return x if V[x]==1 else f"{x}[{n(0,V[x]-1)}]"
    D.append(f" wire g0 = clk & {bit(avail)}; reg lt; always @(clk or {'a' if r.random()<.5 else 'b'}) if (!clk) lt {r.choice(['=','<='])} {'a' if r.random()<.5 else bit(avail)}; wire g1 = {r.choice(clocks)} & lt;")
    for z in range(n(1,3)):
        x=new("s"); w=r.choice([1,4,8]); V[x]=w; D.append(f" wire [{w-1}:0] {x} = {ex(avail,2)};"); wires.append(x)
    rd=avail+wires
    k=0
    while k<len(done):
        gr=done[k:k+n(1,2)]; k+=len(gr); c=r.random(); op="=" if r.random()<.35 else "<="
        def body():
            t=""
            for x in gr:
                q=r.random()
                if q<.5: t+=f"{x} {op} {ex(rd)}; "
                elif q<.75: t+=f"if ({bit(rd)}) {x} {op} {ex(rd)}; "
                elif V[x]>1: t+=f"{x}[{n(0,V[x]-1)}] {op} {bit(rd)}; "
                else: t+=f"{x} {op} ~{x}; "
            return t
        if c<.35: B.append(f" always @({r.choice(['posedge','posedge','negedge'])} {clock()}) begin {body()}end")
        elif c<.6:
            s=r.choice([("posedge","rst"),("negedge","rst_n"),("posedge","rst"),("negedge","rst_n"),("posedge",r.choice(wires)),("negedge",r.choice(names))])
            sig=s[1]; cond=(sig if V[sig]==1 else sig+"[0]"); cond=cond if s[0]=="posedge" else "!"+cond
            B.append(f" always @({r.choice(['posedge','negedge'])} {clock()} or {s[0]} {sig}) if ({cond}) begin {' '.join(f'{x} {op} {n(0,(1<<V[x])-1)};' for x in gr)} end else begin {body()}end")
        elif c<.7: B.append(f" always @(posedge {clock()} iff {bit(rd)}) begin {body()}end")
        elif c<.78: B.append(f" always @({r.choice(rd)}{' or '+r.choice(rd) if r.random()<.5 else ''}) begin {body()}end")
        elif c<.86: # latch, no self dependency
            sv=rd; rd=[x for x in base]; op="="; B.append(f" always_latch if ({r.choice(['clk','~clk',bit(base)])}) begin {' '.join(f'{x} = {ex(base)};' for x in gr)} end"); rd=sv
        elif c<.93: B.append(f" always @(posedge clk) begin {body()}end\n always @(posedge {r.choice(clocks)}) begin {' '.join(f'if ({bit(rd)}) {x} {op} {ex(rd)};' for x in gr)} end")
        else: 
            x=gr[0]; B.append(f" assert property (@(posedge {r.choice(clocks)}) {r.choice(['disable iff (rst) ',''])}{bit(rd)} |-> {bit(rd)}) {x} <= {ex(rd,1)}; else {x} <= {ex(rd,1)};")
            for y in gr[1:]: B.append(f" always @(posedge clk) {y} <= {r.choice([f'$past({ref(r.choice(rd))})',f'$rose({r.choice(rd)})',f'$stable({r.choice(rd)})'])};")
    if r.random()<.4:
        x=r.choice(names); y=r.choice(names); B.append(f" initial begin {x} = {n(0,15)}; {f'{y} = {x} + 1;' if r.random()<.5 else ''} end")
    r.shuffle(B)
    outs=names+wires
    ports=[f"input {c}" for c in clocks]+[f"input {'['+str(w-1)+':0] ' if w>1 else ''}{x}" for x,w in ins]+[f"output [{V[x]-1}:0] o_{x}" for x in outs]
    return f"module {top}({', '.join(ports)});\n"+"\n".join(D+B)+"\n"+"\n".join(f" assign o_{x} = {x};" for x in outs)+"\nendmodule\n",{"clk":(2,0),**({"ck2":r.choice([(2,0),(6,1),(4,0),(6,2)])} if two else {})}
