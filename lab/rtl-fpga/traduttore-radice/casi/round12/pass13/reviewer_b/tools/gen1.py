"""my generator 1: idiomatic RTL, no races wanted. Types: vectors, signed, packed 2D, struct, unpacked arrays; module integer, shared functions/tasks, initial = and <=, constants drivers, submodules, unconnected, gated clocks, async resets, enable"""
import random
def make(name, r):
    subs=[]; body=[]; outs=[]
    W=r.choice((1,2,4,5,7,8,9,16,17,31,32,33,40,63,64,65,70,96,130))
    regs=[]; wires=[]   # (name,width,signed)
    ins=[("a",W,r.random()<.3),("b",W,r.random()<.3),("s",3,False),("e",1,False),("rst",1,False)]
    arrs=[]; K=[0]
    def new(p): K[0]+=1; return f"{p}{K[0]}"
    def fit(x,w):
        return x
    def atom(avail):
        n,w,s=r.choice(avail); c=r.random()
        if w>3 and c<.25:
            hi=r.randrange(w); lo=r.randrange(hi+1); return f"{n}[{hi}:{lo}]"
        if w>8 and c<.35: k=r.randrange(1,5); return f"{n}[s +: {k}]"
        if w==8 and c<.4: return f"{n}[s]"
        if c<.45: return r.choice((f"{r.randrange(1,40)}'d{r.randrange(9)}","'0","1'b1",f"{r.randrange(4,34)}'sh{r.randrange(15):x}","32'hffffffff",str(r.randrange(9)),"-1"))
        return n
    def ex(av,d=2):
        if d==0 or r.random()<.15: return atom(av)
        x,y=ex(av,d-1),ex(av,d-1); c=r.randrange(17)
        x=x.replace("'0","1'b0") if x=="'0" else x; y="1'b1" if y=="'0" else y
        if c<5: return f"({x} {r.choice(['+','-','*','&','|','^'])} {y})"
        if c==5: return f"({x} {r.choice(['<','<=','==','!=','>','>='])} {y})"
        if c==6: return f"({ex(av,0) if 0 else x} ? {y} : {ex(av,d-1)})"
        if c==7: return f"({x} {r.choice(['<<','>>','>>>','<<<'])} {r.choice(['s','a[0]','e',str(r.randrange(W+3))])})"
        if c==8: return f"(~{x})" 
        if c==9: return f"({r.choice('&|^')}{atom2(av)})"
        if c==10: return "{"+f"{atom2(av)}, {atom2(av)}"+"}"
        if c==11: return f"$signed({atom2(av)})"
        if c==12: return f"$unsigned({x})"
        if c==13: return f"{r.randrange(1,70)}'({x})"
        if c==14: return f"({x} {r.choice(['&&','||'])} {y})"
        if c==15: return "{"+f"{r.randrange(1,4)}"+"{"+atom2(av)+"}}"
        return f"(-{x})"
    def atom2(av): 
        n,w,s=r.choice(av); 
        if w>2 and r.random()<.4: hi=r.randrange(w); lo=r.randrange(hi+1); return f"{n}[{hi}:{lo}]"
        return n
    def decl(n,w,s,kind="logic"): return f"{kind} {'signed ' if s else ''}[{w-1}:0] {n}"
    av=list(ins)
    fns=[]
    def cond(av): return r.choice(("e","!e","s[0]","s==2",f"({ex(av,1)}) > ({ex(av,1)})",f"|({ex(av,1)})","a[0]"))
    if r.random()<.7:
        f=new("f"); w=r.choice((W,8,W+3)); st=r.choice(("","automatic "))
        k=r.randrange(4); g=[("x",W,False),("y",w,False)]
        if k==0: b=f"reg [{w-1}:0] t; begin t = x; if (y[0]) t = {ex([('t',w,False),('x',W,False)],1)}; {f} = t; end"
        elif k==1: b=f"integer i; reg [{w-1}:0] t; begin t = 0; for (i=0;i<{min(w,W)};i=i+1) t[i] = x[{min(w,W)-1}-i]; {f} = t ^ y; end"
        elif k==2: b=f"reg [{w-1}:0] t; begin case (x{'[0]' if W<2 else '[1:0]'}) 0: begin t = y; {f} = t; end 1: {f} = x; default: begin t = {ex(g,2)}; {f} = t + 1; end endcase end"
        else: b=f"begin if (x > y) return y; {f} = {ex(g,2)}; end"
        body.append(f"function {st}[{w-1}:0] {f}(input [{W-1}:0] x, input [{w-1}:0] y); {b} endfunction"); fns.append(f)
    def val(av,d=2):
        if fns and r.random()<.15: return f"{fns[0]}({ex(av,1)}, {ex(av,1)})"
        return ex(av,d)
    if r.random()<.5: body.append("integer i;"); loop="i"
    else: loop=None
    def stmts(n,w,op,av,d=2):
        out=[]
        for _ in range(r.choice((1,1,2,3))):
            c=r.randrange(9)
            if c<3: t=f"{n} {op} {val(av)};"
            elif c==3 and w>2: hi=r.randrange(w); lo=r.randrange(hi+1); t=f"{n}[{hi}:{lo}] {op} {val(av)};"
            elif c==4 and w>8: t=f"{n}[s +: {r.randrange(1,min(w-7,5)+1)}] {op} {val(av)};"
            elif c==5 and w>1:
                hi=w; t=(f"for (i=0;i<{hi};i=i+1)" if loop else f"for (int i=0;i<{hi};i++)")+f" {n}[i] {op} {r.choice(('a','b'))}[i%{W}] {r.choice('&|^')} {r.choice(('e','s[i%3]',f'{n}[{hi-1}-i]'))};"
            elif c==6: t=f"case ({r.choice(('s','s[1:0]','e'))}) 0: {n} {op} {val(av)}; 1: {n} {op} {val(av)}; {r.choice(('default: '+n+' '+op+' '+val(av)+';',''))} endcase"
            else: t=f"{n} {op} {val(av)};"
            if d and r.random()<.35: t=f"if ({cond(av)}) begin {t} end"+(f" else begin {' '.join(stmts(n,w,op,av,0))} end" if r.random()<.5 else "")
            out.append(t)
        return out
    gc=None
    if r.random()<.3: body.append("logic lg; always_latch if (!clk) lg = e; wire gclk = clk & lg;"); gc="gclk"
    for _ in range(r.randrange(2,6)):
        w=r.choice((W,W,W,1,3,8,W+1,32,64)); s=r.random()<.3; c=r.randrange(10)
        if c<3:   # register
            n=new("q"); ck=r.choice(("posedge clk","posedge clk","negedge clk")+((f"posedge {gc}",) if gc else ())); av.append((n,w,s))
            ini=r.choice(("",f" = {r.randrange(4)}","")); body.append(decl(n,w,s)+ini+";")
            if not ini and r.random()<.4: body.append(f"initial {n} {r.choice(('=','=','=','=','=','=','<='))} {r.randrange(1<<min(w,4))};")
            k=r.randrange(4); st=" ".join(stmts(n,w,"<=",av))
            if k==0: body.append(f"always_ff @({ck} or posedge rst) if (rst) {n} <= {r.randrange(1<<min(w,4))}; else begin {st} end")
            elif k==1: body.append(f"always @({ck}) if (rst) {n} <= 0; else begin {st} end")
            else: body.append(f"always @({ck}) begin {st} end")
        elif c<6:
            n=new("w"); body.append(decl(n,w,s)+";"); av2=[x for x in av]; 
            body.append(f"{r.choice(('always_comb','always @*'))} begin {n} = {val(av2)}; {' '.join(stmts(n,w,'=',av2+[(n,w,s)]))} end"); av.append((n,w,s))
        elif c==6: n=new("w"); body.append(f"wire {'signed ' if s else ''}[{w-1}:0] {n} = {val(av)};"); av.append((n,w,s))
        elif c==7:
            n=new("m"); D=r.choice((2,3,4,8,16)); L=max(1,(D-1).bit_length()); o=new("o"); idx=lambda: r.choice((f"s[{min(L,3)-1}:0]","s",f"{L}'(a)",f"{L}'(b)" ))
            body.append(f"logic [{w-1}:0] {n} [0:{D-1}]; logic [{w-1}:0] {o}; always @(posedge clk) begin if ({cond(av)}) {n}[{idx()}] <= {val(av)}; {o} <= {n}[{idx()}]; end"); av.append((o,w,False))
        elif c==8:
            m=f"{name}_{new('u')}"; o=new("o"); P=r.randrange(1,9)
            subs.append(f"module {m} #(parameter P = 3, parameter W = 4)(input clk, input [W-1:0] d, input en, output logic [W-1:0] q, output [W+1:0] z); logic [W-1:0] h; always_ff @(posedge clk) begin if (en) h <= d + P; q <= h ^ {r.choice(('d','q','{W{en}}'))}; end assign z = {ex([('q',max(w,1),False),('d',w,False),('h',w,False)],2)}; endmodule")
            x=new("z"); body.append(f"wire [{w-1}:0] {o}; wire [{w+1}:0] {x}; {m} #(.P({P}), .W({w})) i{o}(.clk({r.choice(('clk',gc or 'clk'))}), .d({val(av)}), .en({cond(av)}), .q({o}), .z({x}));"); av+= [(o,w,False),(x,w+2,False)]
        else:
            n=new("p"); w=max(w,2); m=r.randrange(1,w); body.append(f"wire [{w-1}:0] {n}; assign {n}[{m-1}:0] = {r.choice(('0',chr(39)+'1',val(av)))}; assign {n}[{w-1}:{m}] = {val(av)};"); av.append((n,w,False))
    ports=[]
    for n,w,s in av[5:]: ports.append(f"output [{w-1}:0] o_{n}"); body.append(f"assign o_{n} = {n};")
    head="input clk, "+", ".join("input "+("signed " if s else "")+f"[{w-1}:0] {n}" if w>1 or n in "ab" else f"input {n}" for n,w,s in ins)
    return "\n".join(subs+[f"module {name}({head}{''.join(', '+p for p in ports)});"]+[" "+x for x in body]+["endmodule"])+"\n"
