"""g_odd: one module, variables with odd ranges (negative, turned around, several dimensions, structs), written by processes with loops, breaks, dynamic parts, compound assignments, tasks with ref-like outputs, inside, streams"""
import random
def text(seed):
    r=random.Random(seed); D=[]; B=[]; V=[]  # V: (name, dims list[(l,r)], unpacked?, kind)
    n=[0]
    def new(p): n[0]+=1; return f"{p}{n[0]}"
    def rng():
        w=r.choice([1,2,3,4,5,8,9,16,33,70]) if r.random()<.8 else r.randrange(1,20); lo=r.choice([0,0,0,0,1,-2,-3,5]); return (lo+w-1,lo) if r.random()<.65 else (lo,lo+w-1)
    def small(): w=r.choice([2,2,3,4]); lo=r.choice([0,0,0,1,-1]); return (lo+w-1,lo) if r.random()<.6 else (lo,lo+w-1)
    size=lambda d:abs(d[0]-d[1])+1
    def var(p,arr=None):
        k=r.random(); x=new(p); pk=[rng()] if k<.6 else [small(),small()] if k<.85 else [small(),small(),small()]; up=[small()] if (arr if arr is not None else r.random()<.25) else []
        D.append(f" logic {'signed ' if r.random()<.3 else ''}{''.join('[%d:%d]'%d for d in pk)} {x}{''.join(' [%d:%d]'%d for d in up)};"); v=(x,up,pk); return v
    def width(ds):
        w=1
        for d in ds: w*=size(d)
        return w
    def ix(d,ctx,write=False):
        lo,hi=min(d),max(d)
        if ctx and r.random()<.5:
            i,a,b=r.choice(ctx); 
            if b-a<=hi-lo: return f"{i}{'%+d'%(lo-a) if lo!=a else ''}"
        if r.random()<.45: return str(r.randint(lo,hi))
        s=hi-lo+1; e=r.choice(["a[2:0]","b[3:0]","c","a[5:4]"]); return f"({lo} + int'({e}) % {s})" if r.random()<.7 or write else f"({lo} + int'({e} & {(1<<(s.bit_length()-1))-1}))"
    def ref(v,ctx,write=False):
        """(text, width)"""
        x,up,pk=v; t=x+"".join(f"[{ix(d,ctx,write)}]" for d in up); left=[*pk]
        while left:
            k=r.random()
            if k<.35: break
            d=left[0]; s=size(d)
            if len(left)>1 or k<.55: t+=f"[{ix(d,ctx,write)}]"; left=left[1:]; continue
            if s<2: break
            w=r.randint(1,min(s,12)); lo=r.randint(min(d),max(d)-w+1)
            if k<.78: t+=f"[{lo+w-1}:{lo}]" if d[0]>d[1] else f"[{lo}:{lo+w-1}]"; return t,w
            free=s-w+1; base=f"({min(d)} + int'({r.choice(['a[3:0]','b','c'])}) % {free})"
            t+=f"[{base} +: {w}]" if r.random()<.5 else f"[{base} + {w-1} -: {w}]"; return t,w
        return t,width(left) if left else 1
    pool=[("a",[],[(15,0)]),("b",[],[(7,0)]),("c",[],[(1,0)])]
    def E(ctx,w,d=0,own=()):
        k=r.random(); P=[*pool,*own]
        if d>2 or k<.38:
            if r.random()<.18: return r.choice([f"{r.choice([4,8,9,w])}'h{r.getrandbits(4):x}","'0","'1",str(r.randrange(20)),"-1",f"{w}'sd1"]) if d else f"{w}'d{r.getrandbits(3)%(1<<w)}"
            if ctx and r.random()<.15: return r.choice(ctx)[0]
            return ref(r.choice(P),ctx)[0]
        a=lambda:E(ctx,w,d+1,own).replace("'0","1'b0").replace("'1","1'b1") if 0 else E(ctx,w,d+1,own)
        if k<.6: return f"({a()} {r.choice(['+','-','^','&','|','*','+','^'])} {a()})"
        if k<.68: return f"({C(ctx,d+1,own)} ? {a()} : {a()})"
        if k<.74: return f"({a()} {r.choice(['<<','>>','>>>','<<<'])} {r.choice(['b[2:0]','c','1','3'])})"
        if k<.79: x=ref(r.choice(P),ctx); y=ref(r.choice(P),ctx); return f"{{{x[0]}, {y[0]}}}"
        if k<.83: return f"{{{r.randint(1,4)}{{{ref(r.choice(P),ctx)[0]}}}}}"
        if k<.88: return f"$signed({ref(r.choice(P),ctx)[0]})"
        if k<.92: return f"{r.choice([3,8,17,40])}'({a()})"
        if k<.95: return f"{r.choice(['~','-'])}({a()})"
        return f"$countones({ref(r.choice(P),ctx)[0]})"
    def C(ctx,d=0,own=()):
        k=r.random(); x=ref(r.choice([*pool,*own]),ctx)[0]
        if k<.3: return f"({x} {r.choice(['<','>=','==','!='])} {E(ctx,8,d+2,own)})"
        if k<.5: return f"({r.choice('&|^')}{x})"
        if k<.65: return f"({x} inside {{{r.randrange(4)}, [{r.randrange(5)}:{r.randrange(5,30)}]}})"
        if k<.8 and d<3: return f"({C(ctx,d+1,own)} {r.choice(['&&','||'])} {C(ctx,d+1,own)})"
        return f"{r.choice(['a','b'])}[{r.randrange(8)}]"
    def stmts(own,op,ctx,d,loop,name):
        out=[]
        for _ in range(r.randint(1,3 if d else 4)):
            k=r.random(); t,w=ref(r.choice(own),ctx,True); o=op if op!="mix" else "="
            if k<.42 or d>2: out.append(f"{t} {o} {E(ctx,w,0,RD(own,op))};")
            elif k<.50 and o=="=": out.append(f"{t} {r.choice(['+=','^=','-=','|=','<<='])} {E(ctx,w,1,RD(own,op))};" if r.random()<.7 else f"{t}{r.choice(['++','--'])};")
            elif k<.56 and len(own)>1: u,w2=ref(r.choice([z for z in own if z[0]!=t.split('[')[0]]),ctx,True); out.append(f"{{{t}, {u}}} {o} {E(ctx,w+w2,0,RD(own,op))};")
            elif k<.70: out.append(f"if ({C(ctx,0,RD(own,op))}) begin {stmts(own,op,ctx,d+1,loop,name)} end"+(f" else begin {stmts(own,op,ctx,d+1,loop,name)} end" if r.random()<.5 else ""))
            elif k<.80: x=r.choice(["c","b[1:0]","a[9:8]"]); q=r.choice(["case","casez","case"]); out.append(f"{q} ({x}) 0: begin {stmts(own,op,ctx,d+1,loop,name)} end {'2' if q=='case' else chr(50)+chr(39)+'b1?'}: begin {stmts(own,op,ctx,d+1,loop,name)} end {'default: begin '+stmts(own,op,ctx,d+1,loop,name)+' end' if r.random()<.6 else ''} endcase")
            elif k<.94:
                i=new("i"); a=r.choice([0,0,1,-1]); b=a+r.choice([1,2,3]); out.append(f"for (int {i} = {a}; {i} <= {b}; {i}++) begin {stmts(own,op,[*ctx,(i,a,b)],d+1,True,name)} end" if r.random()<.6 else f"for (int {i} = {b}; {i} >= {a}; {i}--) begin {stmts(own,op,[*ctx,(i,a,b)],d+1,True,name)} end")
            elif loop: out.append(f"if ({C(ctx,1,RD(own,op))}) {r.choice(['break','continue'])};")
        return " ".join(out) or ";"
    def RD(own,op): return own
    for _ in range(r.randint(2,5)):
        k=r.random(); own=[var("v") for _ in range(r.randint(1,3))]
        zero=lambda o:" ".join(f"{x} {o} {chr(39)+'{default:'+chr(39)+'0}' if up else chr(39)+'0'};" for x,up,_ in own)
        if k<.45: B.append(f" always_comb begin {zero('=')} {stmts(own,'=',[],0,False,'')} end")
        elif k<.75: B.append(f" always_ff @(posedge clk) {'if (rst) begin '+zero('<=')+' end else ' if r.random()<.6 else ''}begin {stmts(own,'<=',[],0,False,'')} end")
        else:
            t=[var("t") for _ in range(r.randint(1,2))]; z=" ".join(f"{x} = {chr(39)+'{default:'+chr(39)+'0}' if up else chr(39)+'0'};" for x,up,_ in t) if r.random()<.7 else ""
            B.append(f" always @(posedge clk) begin {z} {stmts(t,'=',[],0,False,'')} "+" ".join(f"{x} <= {E([],width(pk),0,t)};" for x,up,pk in own if not up)+" end"); own=[v for v in own if not v[1]]
        pool+=own
    outs=[(x,up,pk) for x,up,pk in pool[3:]]; P=[]; A=[]
    for x,up,pk in outs:
        w=width(pk); 
        if up: P.append(f"output [{w*size(up[0])-1}:0] o_{x}"); A.append(f" assign o_{x} = {{{', '.join(f'{x}[{i}]' for i in range(min(up[0]),max(up[0])+1))}}};")
        else: P.append(f"output [{w-1}:0] o_{x}"); A.append(f" assign o_{x} = {x};")
    return f"module t(input clk, input rst, input [15:0] a, input [7:0] b, input [1:0] c{''.join(', '+p for p in P)});\n"+"\n".join(D+B+A)+"\nendmodule\n"
