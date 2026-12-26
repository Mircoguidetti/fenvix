"""blocks put together at random: typed declarations, several clocks, async resets, latches, structs, functions, tasks, generate, memories, interfaces"""
OPS=["+","-","*","&","|","^","~^"]; CMP=["==","!=","<","<=",">",">=","===","!=="]
class G:
    def __init__(s,r,no=None):
        s.no=no if no is not None else {f for f in ('inside','cast','count','brk','caseins','st') if r.random()<.6}; s.r=r; s.sig=[]; s.fn=[]; s.dep=0
    def ch(s,*a): return s.r.choice(a)
    def lit(s,w): 
        w=max(1,min(w,40)); v=s.r.choice([0,1,(1<<w)-1,1<<(w-1),s.r.getrandbits(w)]); return s.r.choice([f"{w}'h{v:x}",f"{w}'sh{v:x}",f"{w}'d{v}"])
    def leaf(s):
        if not s.sig or s.r.random()<.12: return s.lit(s.r.randint(1,20))
        n,w,sg,kind=s.r.choice(s.sig)
        if kind=="mem": 
            d=w[1]; return f"{n}[{s.idx(d)}]"
        if kind=="pk": 
            return s.ch(n,f"{n}[{s.idx(w[1])}]",f"{n}[{s.idx(w[1])}][{s.idx(w[0])}]")
        if kind=="st": return n+s.ch("",".a",".b",".c",".a[2:1]",".u.h",".u.n[1]")
        k=s.r.random()
        if w>2 and k<.25: a=s.r.randrange(w); b=s.r.randrange(a+1); return f"{n}[{a}:{b}]"
        if w>1 and k<.35: return f"{n}[{s.idx(w)}]"
        if w>4 and k<.45: c=s.r.randint(1,w//2); return f"{n}[{s.idx(w-c+1)} +: {c}]"
        if k<.55: return f"$signed({n})"
        if k<.6: return f"$unsigned({n})"
        return n
    def small(s,d):
        """an expression that is always less than d"""
        b=[x for x in s.sig if x[3]=="v" and x[1]>=2]
        if not b or s.r.random()<.2: return str(s.r.randrange(d))
        n,w,_,_=s.r.choice(b)
        import math
        k=int(math.log2(d)) if d>1 else 0
        if k==0: return "0"
        k=min(k,w); lo=s.r.randrange(w-k+1); t=f"{n}[{lo+k-1}:{lo}]" if k<w or 1 else n
        if 1<<k==d or s.r.random()<.5: return t
        return f"({t} % {d})" if s.r.random()<.5 else f"({t} < {d} ? {t} : {d-1})"
    def idx(s,d): return s.small(d)
    def e(s,d=3):
        r=s.r
        if d<=0 or r.random()<.12: return s.leaf()
        k=r.random(); a=lambda:s.e(d-1)
        if k<.3: return f"({a()} {r.choice(OPS)} {a()})"
        if k<.42: return f"({a()} {r.choice(CMP)} {a()})"
        if k<.5: return f"({a()} {s.ch('<<','>>','>>>','<<<')} {s.small(9)})"
        if k<.6: return f"({s.c(d-1)} ? {a()} : {a()})"
        if 'cast' in s.no and (.6<=k<.71 or .76<=k<.8): return "{"+a()+"}" if 0 else s.leaf() if k<.65 else f"({a()} ^ {a()})"
        if k<.67: return "{"+",".join(f"{r.randint(1,12)}'({a()})" for _ in range(r.randint(1,3)))+"}"
        if k<.71: return "{"+str(r.randint(1,4))+"{"+f"{r.randint(1,5)}'({a()})"+"}}"
        if k<.76: return s.ch("~","-","!","&","|","^","~&","~|","~^")+f"({a()})"
        if k<.8: return f"{r.randint(1,40)}'({a()})"
        if k<.84: return s.ch("signed'","$signed","$unsigned","unsigned'")+f"({a()})"
        if 'count' in s.no and .84<=k<.88: return a()
        if k<.88: return s.ch("$countones","$onehot","$onehot0","$clog2")+f"({r.randint(2,20)}'({a()}))"
        if 'inside' in s.no and k<.92: return a()
        if k<.92: return f"({a()} inside {{{r.randint(0,3)}, [{r.randint(4,9)}:{r.randint(10,60)}], {s.lit(6)}}})"
        if s.fn and k<.99: n,c=r.choice(s.fn); return f"{n}("+",".join(a() for _ in range(c))+")"
        return a()
    def c(s,d=2):
        k=s.r.random()
        if k<.45: return f"({s.e(d-1)} {s.r.choice(CMP)} {s.e(d-1)})"
        if k<.6: return f"({s.c(d-1)} {s.ch('&&','||')} {s.c(d-1)})" if d>0 else s.leaf()
        if k<.7: return f"!({s.e(d-1)})"
        return s.e(d-1)
    def lv(s,t):
        n,w,sg,kind=t; r=s.r
        if kind=="mem": return f"{n}[{s.idx(w[1])}]"+(f"[{s.idx(w[0])}]" if r.random()<.2 else "")
        if kind=="pk": return s.ch(n,f"{n}[{s.idx(w[1])}]",f"{n}[{s.idx(w[1])}][{s.idx(w[0])}]")
        if kind=="st": return n+s.ch("",".a",".b",".c",".a[1:0]",".u.h",".u.n[0]")
        k=r.random()
        if w>2 and k<.15: a=r.randrange(w); b=r.randrange(a+1); return f"{n}[{a}:{b}]"
        if w>1 and k<.25: return f"{n}[{s.idx(w)}]"
        if w>4 and k<.32: c=r.randint(1,w//2); return f"{n}[{s.idx(w-c+1)} +: {c}]"
        return n
    def st(s,ts,op,d=2,ind="   "):
        r=s.r; k=r.random(); sub=lambda:s.block(ts,op,d-1,ind+" ")
        if d<=0 or k<.45:
            t=r.choice(ts); o=op
            if op=="=" and r.random()<.2: o=s.ch("+=","-=","^=","|=","&=")
            return f"{ind}{s.lv(t)} {o} {s.e(2)};\n"
        if k<.7: return f"{ind}if ({s.c()}) begin\n{sub()}{ind}end\n"+(f"{ind}else begin\n{sub()}{ind}end\n" if r.random()<.6 else "")
        if k<.85:
            w=r.randint(2,4); kind=s.ch("case","case","casez",*(() if 'caseins' in s.no else ("unique case","priority case","case inside"))); its=""; seen=set()
            for _ in range(r.randint(2,4)):
                if kind=="casez": m="".join(r.choice("01?") for _ in range(w)); l=f"{w}'b{m}"
                elif kind=="case inside": x=r.randrange(1<<w); l=f"[{w}'d{r.randrange(x+1)}:{w}'d{x}]"
                else:
                    x=r.randrange(1<<w)
                    if x in seen: continue
                    seen.add(x); l=f"{w}'d{x}"
                its+=f"{ind} {l}: begin\n{sub()}{ind} end\n"
            head=kind.replace(" inside",""); return f"{ind}{head} ({w}'({s.e(2)})){' inside' if 'inside' in kind else ''}\n{its}{ind} default: begin\n{sub()}{ind} end\n{ind}endcase\n"
        if k<.95:
            v=f"i{s.dep}"; s.dep+=1; n=r.randint(2,4); s.sig.append((v,3,True,"i")); 
            save=[x for x in s.sig]; s.sig.append((v,3,True,"i")); b=s.block(ts,op,d-1,ind+" ")
            s.sig=[x for x in s.sig if x[0]!=v]
            j=f"{ind} if ({s.c()}) {s.ch('break','continue')};\n" if r.random()<.35 and 'brk' not in s.no else ""
            return f"{ind}for (int {v}=0;{v}<{n};{v}++) begin\n{j}{b}{ind}end\n"
        return s.block(ts,op,d-1,ind)
    def block(s,ts,op,d,ind): return "".join(s.st(ts,op,d,ind) for _ in range(s.r.choice((1,1,2,3))))
def make(name,r):
    s=G(r); clk=["clk"]+(["ck2"] if r.random()<.45 else []); rst=["rst_n"] if r.random()<.6 else []
    P=[f"input {c}" for c in clk+rst]; body=[]; post=[]
    pk=f"package pk_{name}; typedef union packed {{ logic [5:0] h; logic [1:0][2:0] n; }} u_t; typedef struct packed {{ logic signed [4:0] a; logic [2:0] b; logic c; u_t u; }} s_t; typedef enum logic [1:0] {{A,B,C,D}} e_t; endpackage\n"
    inputs=[]
    for i in range(r.randint(3,5)):
        k=r.random(); n=f"x{i}"
        if k<.15 and 'st' not in s.no: P.append(f"input s_t {n}"); inputs.append((n,15,False,"st"))
        elif k<.3: a,b=r.randint(1,9),r.randint(2,5); P.append(f"input logic {s.ch('','signed ')}[{b-1}:0][{a-1}:0] {n}"); inputs.append((n,(a,b),False,"pk"))
        else: w=r.choice([1,2,3,5,8,8,13,16,31,32,33,40,64,70]); sg=r.random()<.35; P.append(f"input {'signed ' if sg else ''}[{w-1}:0] {n}"); inputs.append((n,w,sg,"v"))
    s.sig=list(inputs)
    fns=""
    for i in range(r.randint(0,2)):
        w=r.randint(2,34); g=G(r,s.no); g.sig=[("a",r.choice([4,9,17,33]),False,"v"),("b",7,True,"v")]; aw=g.sig[0][1]; g.sig+=[("t",w,False,"v")]
        ret=f"  if ({g.c()}) return {g.e(2)};\n" if r.random()<.4 else ""
        fns+=f" function automatic {s.ch('','signed ')}[{w-1}:0] f{i}(input [{aw-1}:0] a, input signed [6:0] b); logic [{w-1}:0] t; t = {w}'({g.sig[0][0]});\n{ret}{g.block([('t',w,False,'v')],'=',2,'  ')}  return t;\n endfunction\n"; s.fn.append((f"f{i}",2))
    regs=[]
    decl=""
    def new(n,mem=True):
        k=r.random(); 
        if k<.12 and 'st' not in s.no: t=(n,15,False,"st"); d=f"s_t {n}"
        elif k<.25: a,b=r.randint(1,9),r.randint(2,5); t=(n,(a,b),False,"pk"); d=f"logic {s.ch('','signed ')}[{b-1}:0][{a-1}:0] {n}"
        elif k<.36 and mem: a,b=r.choice([4,8,9,17,33]),r.choice([2,3,4,8]); t=(n,(a,b),False,"mem"); d=f"logic [{a-1}:0] {n}[{b}]"
        else: w=r.choice([1,2,4,7,8,16,24,32,33,48,65]); sg=r.random()<.3; t=(n,w,sg,"v"); d=f"logic {'signed ' if sg else ''}[{w-1}:0] {n}"
        return t,d
    for i in range(r.randint(2,5)): t,d=new(f"q{i}"); regs.append(t); decl+=f" {d};\n"
    s.sig+=regs
    # wires in order: every one reads what is before
    for i in range(r.randint(1,4)):
        t,d=new(f"w{i}",r.random()<.5); decl+=f" {d};\n"; k=r.random()
        z=(lambda t: f"{t[0]} = '{{default:'0}};" if t[3]=="mem" else f"{t[0]} = '0;")(t)
        if k<.3 and t[3]!="mem": body.append(f" assign {t[0]} = {s.e(4)};\n")
        elif k<.42 and t[3]=="v": body.append(f" always_latch if ({s.ch(clk[0],'!'+clk[0],s.c(1))}) {t[0]} = {s.e(3)};\n")
        elif k<.55 and t[3]=="pk":
            a,b=t[1]; body.append(f" genvar g{i}; generate for (g{i}=0;g{i}<{b};g{i}++) begin : gb{i} if (g{i}%2==0) assign {t[0]}[g{i}] = {s.e(2)}; else always_comb {t[0]}[g{i}] = {a}'(g{i}) ^ {a}'({s.e(2)}); end endgenerate\n")
        else:
            sv=s.sig; s.sig=s.sig+[t]; body.append(f" always_comb begin\n   {z}\n{s.block([t],'=',2,'   ')} end\n"); s.sig=sv
        s.sig.append(t)
    left=list(regs)
    while left:
        k=r.randint(1,min(2,len(left))); mine=[left.pop() for _ in range(k)]; c=r.choice(clk); e=s.ch("posedge","posedge","posedge","negedge")
        z=" ".join(f"{t[0]} <= "+("'{default:'0};" if t[3]=="mem" else s.ch("'0;","'1;",f"{s.lit(8)};" if t[3]=="v" else "'0;")) for t in mine)
        en=f"if ({s.c()}) " if r.random()<.3 else ""
        if rst and r.random()<.6: body.append(f" always_ff @({e} {c} or negedge rst_n)\n  if (!rst_n) begin {z} end\n  else {en}begin\n{s.block(mine,'<=',2,'   ')}  end\n")
        elif rst and r.random()<.4: body.append(f" always_ff @({e} {c})\n  if (!rst_n) begin {z} end\n  else {en}begin\n{s.block(mine,'<=',2,'   ')}  end\n")
        else: body.append(f" always_ff @({e} {c}) {en}begin\n{s.block(mine,'<=',2,'   ')}  end\n")
    r.shuffle(body)
    for i,t in enumerate([x for x in s.sig if x[0][0] in "qw"]):
        if t[3]=="mem": a,b=t[1]; P.append(f"output [{a-1}:0] o{i}"); body.append(f" assign o{i} = {t[0]}[{s.small(b)}];\n")
        else: w={"st":15,"pk":t[1][0]*t[1][1] if t[3]=="pk" else 0,"v":t[1]}[t[3]]; P.append(f"output [{w-1}:0] o{i}"); body.append(f" assign o{i} = {t[0]};\n")
    P.append("output [15:0] oe"); body.append(f" assign oe = {s.e(4)};\n")
    c="//C clk=2"+(r.choice([",ck2=6@1",",ck2=4",",ck2=2",",ck2=10@3"]) if len(clk)>1 else "")+(" rst_n" if rst else "")+"\n"
    return f"{c}{pk}module {name} import pk_{name}::*; ("+", ".join(P)+");\n"+decl+fns+"".join(body)+"endmodule\n"
