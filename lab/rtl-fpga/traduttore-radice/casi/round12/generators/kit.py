"""kit for the generators of reader B (28): signals with width and sign, typed random expressions, a circuit made of blocks"""
class K:
    def __init__(s, name, r):
        s.r, s.name, s.n = r, name, 0
        s.pre, s.body, s.S, s.B = [], [], [("a",16,False),("b",8,True),("c",4,False)], ["en","f"]
        two = r.random() < .5
        s.cks = ["clk","ck"] if two else ["clk"]; s.ins=[*s.cks]
        s.per = {"clk": r.choice(["2@0","2@0","4@0"]), "ck": r.choice(["2@0","6@1","6@2","4@1","10@3"])}
        s.outs = []; s.rst = r.choice(["posedge rst","posedge rst",None])
    def p(s,*x): return s.r.choice(x)
    def id(s,k="x"): s.n+=1; return f"{k}{s.n}"
    def ck(s): return s.r.choice(s.cks)
    def edge(s,c=None): c=c or s.ck(); return f"{s.p('posedge','posedge','posedge','negedge')} {c}"
    def bit(s,d=0):
        r=s.r; k=r.random()
        if k<.4 or d>2: return s.p(*s.B)
        if k<.6: n,w,_=s.p(*s.S); return f"{n}[{r.randrange(w)}]" if w>1 else n
        if k<.75: return f"({s.E(s.p(4,8),d+1)} {s.p('<','>=','==','!=','>','<=')} {s.E(s.p(4,8),d+1)})"
        if k<.85: return f"({s.p('&','|','^','~^','~|')}{s.p(*s.S)[0]})"
        return f"({s.bit(d+1)} {s.p('&&','||','^','&')} {s.p('','!')}{s.bit(d+1)})"
    def E(s,w,d=0):
        r=s.r; k=r.random(); n,wn,sg=s.p(*s.S)
        if d>2 or k<.25: return n if r.random()<.8 else s.lit(w)
        if k<.45: return f"({s.E(w,d+1)} {s.p('+','-','^','&','|','*')} {s.E(w,d+1)})"
        if k<.53: return f"({s.bit(d+1)} ? {s.E(w,d+1)} : {s.E(w,d+1)})"
        if k<.60: lo=r.randrange(wn); return f"{n}[{r.randrange(lo,wn)}:{lo}]" if wn>1 else n
        if k<.67: return f"$signed({s.E(w,d+1)})"
        if k<.72: return f"$unsigned({s.E(w,d+1)})"
        if k<.79: return f"({s.E(w,d+1)} {s.p('<<','>>','>>>')} {s.p(1,2,3,'c','c[1:0]')})"
        if k<.85: return f"{{{w}'({s.E(w,d+1)}), {s.bit(d+1)}}}"
        if k<.90: return f"{s.p('-','~')}({s.E(w,d+1)})" if r.random()<.6 else f"({s.E(w,d+1)} {s.p('/','%')} {s.p(3,5,'4','8\'sd7')})"
        return f"{s.p(w,w+3,max(1,w-2))}'({n})"
    def lit(s,w):
        r=s.r; b=min(w,30); return s.p(f"{b}'d{r.randrange(1<<b)}",f"{b}'sd{r.randrange(1<<max(b-1,1)) if b>1 else 0}",str(r.randrange(1<<min(b,16))),f"-{r.randrange(1,20)}","'1","'0") if w>1 else s.p("1'b0","1'b1")
    def V(s,w): return f"{w}'({s.E(w)})" if s.r.random()<.4 else s.E(w)
    def add(s,n,w,sg=False,out=True):
        s.S.append((n,w,sg)); 
        if out: s.outs.append((n,w))
    def text(s,blocks,lo=2,hi=4):
        if s.r.random()<.3:
            import kb
            kb.gen(s)
        for _ in range(s.r.randint(lo,hi)): s.p(*blocks)(s)
        outs=s.outs[-14:]
        L=["//C "+",".join(f"{c}={s.per[c]}" for c in s.ins)+" rst", *s.pre, f"module {s.name}(input {', '.join(s.ins)}, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, "+", ".join(f"output [{w-1}:0] o_{n}" for n,w in outs)+");"]
        return "\n".join([*L,*s.body,*(f"assign o_{n} = {n};" for n,w in outs),"endmodule",""])

import re
def tame(t):
    """the same circuit written so that Icarus 12 can read it"""
    t=re.sub(r"begin automatic int t = 0; automatic (logic \[[^;]*?\]) z = (\w+);", r"begin \1 z; int t; t = 0; z = \2;", t)
    t=re.sub(r"\bautomatic ((?:logic|int|bit|byte|signed|unsigned| |\[[^\]]*\])+?) (\w+) = ([^;]*);", lambda m: f"{m[1]} {m[2]}; {m[2]} = {m[3]};", t)
    t=re.sub(r"(#\([^;]*?), localparam int", r"\1, parameter int", t)
    t=re.sub(r"always_comb (\w+x\[g\+1\] =)", r"assign \1", t)
    t=t.replace("foreach (dl[j])","for (int j = 0; j < L; j++)").replace("foreach (dr[j])","for (int j = 0; j < R; j++)")
    t=re.sub(r"\b(unique0|unique|priority) (?=case|if)","",t)
    t=re.sub(r"\bautomatic (logic|int|bit)\b", r"\1", t.replace("function automatic","function AUTO").replace("task automatic","task AUTO")).replace(" AUTO"," automatic") if 0 else re.sub(r"begin automatic ", "begin ", t)
    t=re.sub(r"localparam (logic signed \[\d+:0\]) (\w+C) \[(\d+)\] = '\{([^}]*)\};", lambda m: f"{m[1]} {m[2]} [{m[3]}]; initial begin "+" ".join(f"{m[2]}[{k}] = {x};" for k,x in enumerate(m[4].split(", ")))+" end", t)
    t=re.sub(r"(\d+)'\(x\.i\.imm\)", r"$signed(x.w[31:20])", t)
    t=t.replace("x.r.f7","x.w[31:25]").replace("x.r.rd","x.w[11:7]").replace("x.r.opc[6:5]","x.w[6:5]").replace("x.b[0][1:0]","x.w[1:0]")
    return t
