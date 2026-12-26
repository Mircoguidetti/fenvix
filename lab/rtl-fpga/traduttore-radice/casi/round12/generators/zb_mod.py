"""modules like the real ones: registers with a reset, state machines, FIFOs, gated clocks, a level of hierarchy"""
import re
import random
class G:
    def __init__(s,seed):
        s.r=random.Random(seed); s.n=0
    def nm(s,p): s.n+=1; return f"{p}{s.n}"
    def ch(s,*a): return s.r.choice(a)
    # signals: (name,width,signed)
    def leaf(s,w):
        r=s.r; c=[x for x in s.sig if x[1]>=1]
        if r.random()<.12 or not c: return s.const(w)
        n,ww,sg=r.choice(c)
        k=r.random()
        if k<.35 and ww>1:
            m=min(w,ww); 
            if r.random()<.5 or ww&(ww-1) or m>=ww:
                hi=r.randrange(m-1,ww); return f"{n}[{hi}:{hi-m+1}]" if m>1 else f"{n}[{hi}]"
            # variable select with an index that stays inside
            m=r.choice([x for x in (1,2,4,8) if x<=max(1,min(m,ww//2))]); b=(ww//m).bit_length()-1
            i=s.idx(b); return f"{n}[{i}*{m}+:{m}]" if m>1 else f"{n}[{i}]"
        return n
    def const(s,w):
        w=min(w,40) or 1; v=s.r.choice([0,1,(1<<w)-1,1<<(w-1),s.r.getrandbits(w),s.r.getrandbits(w)]); return s.ch(f"{w}'h{v:x}",f"{w}'d{v}",f"{w}'h{v:x}") if s.r.random()<.93 else s.ch("'0","'1")
    def idx(s,b):
        """an index of b bits (as expression whose width is exactly b)"""
        c=[x for x in s.sig if x[1]>=b]
        if not c or b==0: return "0"
        n,w,sg=s.r.choice(c); lo=s.r.randrange(0,w-b+1); return f"{n}[{lo+b-1}:{lo}]" if w>1 and b>1 else f"{n}[{lo}]" if w>1 else n
    def cond(s,d=2):
        r=s.r; k=r.random()
        if d<=0 or k<.2: x=r.choice(s.sig); return x[0] if x[1]==1 else s.ch(f"|{x[0]}",f"&{x[0]}",f"^{x[0]}",f"{x[0]}[{r.randrange(x[1])}]",f"!{x[0]}")
        if k<.5: 
            w=s.ch(2,3,4,8,12); return f"({s.ex(w,d-1)} {s.ch('==','!=','<','>','<=','>=')} {s.ex(w,d-1)})"
        if k<.6: x=r.choice(s.sig); return f"({x[0]} inside {{{s.const(x[1])},[{(1<<min(x[1],8))//4}:{(1<<min(x[1],8))//2}]}})"
        if k<.68: return f"($signed({s.leaf(6)}) {s.ch('<','>=')} $signed({s.leaf(6)}))"
        if k<.74: return f"($countones({s.leaf(8)}) {s.ch('>','==')} {r.randrange(1,5)})"
        if k<.78: return f"{s.ch('$onehot','$onehot0')}({s.leaf(5)})"
        return s.ch(f"({s.cond(d-1)} && {s.cond(d-1)})",f"({s.cond(d-1)} || {s.cond(d-1)})",f"!({s.cond(d-1)})")
    def ex(s,w,d=3):
        r=s.r; k=r.random()
        if d<=0 or k<.18: return s.leaf(w)
        a=lambda: s.ex(w,d-1)
        if k<.34: return f"({a()} {s.ch('+','-','+','-','*') if w<=40 else s.ch('+','-')} {a()})"
        if k<.50: return f"({a()} {s.ch('&','|','^','^','~^')} {a()})"
        if k<.60: return f"({s.cond(d-1)} ? {a()} : {a()})"
        if k<.68: return f"({a()} {s.ch('<<','>>')} {s.idx(s.ch(1,2,3))})"
        if k<.72: return f"$unsigned($signed({s.leaf(w)}) >>> {s.idx(s.ch(1,2,3))})"
        if k<.80 and w>2: x=r.randrange(1,w); return f"{{{s.ex(x,d-1) if 0 else s.fit(x,d-1)},{s.fit(w-x,d-1)}}}"
        if k<.84: return f"(~{a()})"
        if k<.87: return f"{{{min(w,9)}{{{s.cond(1)}}}}}"
        if k<.91 and s.fn: f,ws,rw=r.choice(s.fn); return f"{f}({', '.join(s.ex(x,d-2) for x in ws)})"
        if k<.94: return f"({s.leaf(w)} {s.ch('/','%')} ({s.leaf(4)} | 4'd1))" if w<=32 else a()
        if k<.96: return f"{w}'({s.ex(w,d-1)})"
        if k<.98 and w%4==0: return f"{{<<{s.ch(1,4)}{{{w}'({s.leaf(w)})}}}}" if 0 else a()
        return f"$signed({s.leaf(w)})"
    def fit(s,w,d): return f"{w}'({s.ex(w,d)})"
    def funcs(s):
        out=[]; s.fn=[]
        for _ in range(s.r.randrange(0,3)):
            f=s.nm("fn"); ws=[s.ch(4,8,16,5) for _ in range(s.r.randrange(1,4))]; rw=s.ch(4,8,16); old=s.sig; s.sig=[(f"a{i}",w,0) for i,w in enumerate(ws)]
            auto=s.ch("automatic ","automatic ",""); k=s.r.random()
            if k<.4: b=f"logic [{rw-1}:0] v; v={s.ex(rw)}; for(int i=0;i<{s.r.randrange(2,rw+1)};i++) if({s.cond(1)}) v={{v[{rw-2}:0],v[{rw-1}]^a0[{s.idxl(ws[0],'i')}]}}; else v=v^{s.ex(rw,1)}; return v;"
            elif k<.7: b=f"{f}={s.ex(rw)}; case(a0[1:0]) 2'd0: {f}={s.ex(rw)}; 2'd1: begin {f}[{rw//2}:0]={s.ex(rw//2+1,1)}; end default: if({s.cond(1)}) return {s.ex(rw,2)}; endcase"
            else: b=f"if({s.cond()}) return {s.ex(rw,2)}; else if({s.cond()}) return {s.ex(rw,2)}; return {s.ex(rw,2)};"
            out.append(f"function {auto}logic [{rw-1}:0] {f}({', '.join(f'input logic [{w-1}:0] a{i}' for i,w in enumerate(ws))}); {b} endfunction"); s.sig=old; s.fn.append((f,ws,rw))
        return out
    def idxl(s,w,i): return f"{i}%{w}"
    def lhs(s,t,op):
        """an assignment to part of the target t=(name,width)"""
        n,w=t; r=s.r; k=r.random()
        if k<.55 or w<4: return f"{n}{op}{s.ex(w)};"
        if k<.75: hi=r.randrange(1,w); lo=r.randrange(0,hi+1); return f"{n}[{hi}:{lo}]{op}{s.ex(hi-lo+1,2)};"
        if w&(w-1)==0: m=s.ch(1,2,w//4 or 1); b=(w//m).bit_length()-1; return f"{n}[{s.idx(b)}*{m}+:{m}]{op}{s.ex(m,2)};" if m>1 else f"{n}[{s.idx(b)}]{op}{s.cond(1)};"
        return f"{n}[{r.randrange(w)}]{op}{s.cond(1)};"
    def st(s,ts,op,d):
        r=s.r; k=r.random(); t=r.choice(ts)
        if d<=0 or k<.3: return s.lhs(t,op)
        S=lambda: s.st(ts,op,d-1)
        if k<.5: return f"if({s.cond()}) begin {S()} {S()} end else {S()}"
        if k<.6: return f"if({s.cond()}) {S()}"
        if k<.75:
            b=s.ch(2,3); items=" ".join(f"{b}'d{i}: begin {S()} end" for i in r.sample(range(1<<b),r.randrange(2,1<<b))); return f"{s.ch('','','unique0 ')}case({s.idx(b)}) {items} default: {S()} endcase"
        if k<.82: b=4; items=" ".join(f"4'b{''.join(s.ch('0','1','?') for _ in range(4))}: {S()}" for _ in range(3)); return f"casez({s.idx(4)}) {items} default:; endcase"
        if k<.92:
            i=s.nm("i"); N=r.randrange(2,6); n,w=t; body=f"if({s.cond(1)}) " if r.random()<.5 else ""; x=r.choice(s.sig)
            return f"for(int {i}=0;{i}<{min(N,w)};{i}++) {body}{n}[{i}]{op}{x[0]}[{i}%{x[1]}]^{s.cond(1)};" if x[1]>1 else S()
        return f"begin {S()} {S()} end"
def module(seed):
    g=G(seed); r=g.r; g.fn=[]
    ins=[(g.nm("a"),r.choice([1,1,2,4,8,8,16,32,5,12]+([70,100] if r.random()<.3 else [])),0) for _ in range(r.randrange(3,7))]; ins.append(("s0",4,0)); ins.append(("b8",8,0))
    clk2=r.random()<.35; g.sig=list(ins); body=[]; outs=[]
    body+=g.funcs(); clks=["clk"]+(["ck2"] if clk2 else []); regs=[]; decl=[]
    # clocks made inside
    kinds=[]
    if r.random()<.35:
        kinds.append("icg"); en=r.choice(ins); body.append(f"logic lt; always_latch if(!clk) lt=|{en[0]}; wire gck=clk&lt;" if r.random()<.6 else f"reg lt; always @(clk or {en[0]}) if(~clk) lt <= ^{en[0]}; wire gck; and(gck,clk,lt);"); clks.append("gck")
    if r.random()<.3: body.append("logic [2:0] dv; always_ff @(posedge clk or negedge rst_n) if(!rst_n) dv<=0; else dv<=dv+1; wire dck=dv[1];"); clks.append("dck"); regs.append(("dv",3,0))
    npr=r.randrange(2,6); plan=[]
    for _ in range(npr):
        k=r.random(); ts=[(g.nm("r"),r.choice([1,4,8,8,16,16,32,7,13]+([65,96,128] if r.random()<.25 else []))) for _ in range(r.randrange(1,4))]; plan.append((k,ts))
    allregs=[(n,w,0) for k,ts in plan if k<.62 for n,w in ts]; g.sig=ins+regs+allregs
    for n,w,_ in allregs: decl.append(f"logic {'signed ' if r.random()<.1 else ''}[{w-1}:0] {n};")
    # comb first (they may read regs and earlier comb)
    comb=[p for p in plan if p[0]>=.62]; seqs=[p for p in plan if p[0]<.62]
    for k,ts in comb:
        for n,w in ts: decl.append(f"logic [{w-1}:0] {n};")
        style=r.random()
        if style<.4 : 
            for n,w in ts: body.append(f"assign {n}={g.ex(w,4)};"); g.sig.append((n,w,0))
        else:
            hd=g.ch("always_comb","always @*","always @(*)"); init=" ".join(f"{n}={g.ex(w,1)};" for n,w in ts); b=" ".join(g.st(ts,"=",3) for _ in range(r.randrange(1,4))); body.append(f"{hd} begin {init} {b} end")
            for n,w in ts: g.sig.append((n,w,0))
    # a memory
    if r.random()<.6:
        W=g.ch(4,8,16,32); A=g.ch(1,2,3,4); m=g.nm("m"); decl.append(f"logic [{W-1}:0] {m} [0:{(1<<A)-1}];"); ck=r.choice(clks); q=g.nm("q"); decl.append(f"wire [{W-1}:0] {q};"); k=r.random()
        if k<.5: body.append(f"always @(posedge {ck}) if({g.cond(1)}) {m}[{g.idx(A)}]<={g.ex(W,2)};")
        elif k<.75: body.append(f"always_ff @(posedge {ck}) begin if({g.cond(1)}) {m}[{g.idx(A)}][{W//2-1}:0]<={g.ex(W//2,2)}; if({g.cond(1)}) {m}[{g.idx(A)}]<={g.ex(W,2)}; end")
        else: body.append(f"always_ff @(posedge {ck} or negedge rst_n) if(!rst_n) for(int i=0;i<{1<<A};i++) {m}[i]<={g.const(W)}; else begin {m}[0]<={g.ex(W,2)}; for(int i=1;i<{1<<A};i++) if({g.cond(1)}) {m}[i]<={m}[i-1]; end")
        body.append(f"assign {q}={m}[{g.idx(A)}]{g.ch('','^'+g.leaf(W))};"); g.sig.append((q,W,0))
    for k,ts in seqs:
        ck=r.choice(clks); e=g.ch("posedge","posedge","posedge","negedge") if ck!="gck" else "posedge"; b=" ".join(g.st(ts,"<=",3) for _ in range(r.randrange(1,3))); pre=""
        if r.random()<.3:  # local temporaries
            v=g.nm("v"); w=g.ch(8,16,9); old=list(g.sig); a=g.ex(w); g.sig.append((v,w,0)); pre=f"automatic logic [{w-1}:0] {v}={a}; "; b2=g.st([(v,w)],"=",2); b=f"{b2} "+" ".join(g.st(ts,"<=",2) for _ in range(2)); g.sig=old; b="begin "+pre+b+" end"
        elif r.random()<.12: # blocking style on its own registers
            b="begin "+b.replace("<=","<=")+" end"
        else: b="begin "+b+" end"
        z=r.random(); rs=" ".join(f"{n}<={g.const(w)};" for n,w in ts)
        if z<.45: body.append(f"always_ff @({e} {ck} or negedge rst_n) if(!rst_n) begin {rs} end else {b}")
        elif z<.6: body.append(f"always @({e} {ck}) if(!rst_n) begin {rs} end else {b}")
        elif z<.7: body.append(f"always_ff @({e} {ck} iff {g.cond(1)}) {b}")
        else: body.append(f"always @({e} {ck}) {b}")
    if r.random()<.4: # structure
        S=g.nm("s"); body.insert(0,f"typedef enum logic [1:0] {{A{S},B{S},C{S}}} E{S}; typedef struct packed {{logic v; logic [2:0] t; logic [3:0][7:0] d; E{S} e;}} T{S}; T{S} {S},{S}n; T{S} {S}q[4];")
        old=list(g.sig); g.sig=[x for x in g.sig]
        body.append(f"always_comb begin {S}n={S}; if({g.cond()}) {S}n.d[{g.idx(2)}]={g.ex(8,2)}; {S}n.v=!{S}.v; case({S}.e) A{S}: {S}n.e=B{S}; B{S}: if({g.cond(1)}) {S}n.e=C{S}; else {S}n.t={g.ex(3,2)}; default: {S}n='{{v:{g.cond(1)},t:{g.fit(3,1)},d:{g.fit(32,2)},e:A{S}}}; endcase end")
        body.append(f"always_ff @(posedge {r.choice(clks)} or negedge rst_n) if(!rst_n) {S}<='0; else {S}<={S}n; always_ff @(posedge {r.choice(clks)}) begin {S}q[{g.idx(2)}]<={S}; if({g.cond(1)}) {S}q[{g.idx(2)}].d[{g.idx(2)}]<={g.ex(8,2)}; end")
        decl.append(f"wire [37:0] {S}o;"); body.append(f"assign {S}o={S}q[{g.idx(2)}]^{S}n;"); outs.append((f"{S}o",38))
    sigs=[x for x in g.sig if x not in ins]; r.shuffle(sigs); outs+=[(n,w) for n,w,_ in sigs[:r.randrange(3,8)]]
    port=[f"input {c}" for c in ["clk"]+(["ck2"] if clk2 else [])]+["input rst_n"]+[f"input [{w-1}:0] {n}" for n,w,_ in ins]+[f"output [{w-1}:0] o{i}" for i,(n,w) in enumerate(outs)]
    # one level of hierarchy sometimes: two copies with other parameters
    txt=f"module c({', '.join(port)});\n"+"\n".join(decl+body)+"\n"+"\n".join(f"assign o{i}={n};" for i,(n,w) in enumerate(outs))+"\nendmodule\n"
    if r.random()<.3 and outs:
        con=lambda k: ", ".join([".clk",".rst_n"]+([".ck2"] if clk2 else [])+[(f".{n}({n})" if r.random()<.6 else f".{n}(p{k-1}_0[{0}])" if k and w==1 else f".{n}({n}^{w}'({k}))") for n,w,_ in ins]+[f".o{i}(p{k}_{i})" for i in range(len(outs))])
        txt+=f"module t({', '.join([p for p in port])});\n"+"\n".join(f"wire [{w-1}:0] p{k}_{i};" for k in range(2) for i,(n,w) in enumerate(outs))+f"\nc u0({con(0)}); c u1({con(1)});\n"+"\n".join(f"assign o{i}=p0_{i}^{{p1_{i}}};" for i in range(len(outs)))+"\nendmodule\n"
    else: txt=txt.replace("module c(","module t(")
    return txt,("clk=2,ck2="+r.choice(["2","4@1","6@1","4","10@3"]) if clk2 else "clk=2")


def make(name, r): text = module(r.getrandbits(40))[0]; return re.sub(r"\bmodule ([tc])\(", lambda m: f"module {name}{'_c' * (m[1] == 'c')}(", re.sub(r"\bc (u\d)\(", rf"{name}_c \1(", text))
