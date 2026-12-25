"""mygen.py COUNT SEED : random circuits of my own, judged one after the other (FRONT_PLAIN from outside)"""
import time
import sys,os,random,tempfile,collections
sys.path.insert(0,os.environ["F"]); sys.setrecursionlimit(20000); import check
def make(name,r):
    W=lambda: r.choice((1,2,3,5,8,8,16,17,31,32,33,40,63,64,65,70,96,100,128,129))
    regs={}; decl=[]; body=[]; ins={"a":8,"b":r.choice((16,33,70)),"c":3}
    sg={}
    def lit(w): return f"{w}'{'s' if r.random()<.2 else ''}h{r.getrandbits(w):x}"
    pool=dict(ins)
    def rd(depth=0):
        v=r.choice([*pool]); w=pool[v]
        k=r.random()
        if k<.45 or w<3: return v
        if k<.6: return f"{v}[c]" if w>=8 else f"{v}[{r.randrange(w)}]"
        if k<.8: h=r.randrange(1,w); l=r.randrange(0,h); return f"{v}[{h}:{l}]"
        n=r.randrange(1,min(w,9)); return f"{v}[c*{r.randrange(1,3)} +: {n}]" if w>=22+0 else f"{v}[{r.randrange(0,w-n+1)} +: {n}]"
    def e(d):
        if d<=0: return rd() if r.random()<.8 else lit(W())
        k=r.randrange(16)
        x=lambda: e(d-1)
        if k<4: return f"({x()} {r.choice('+-*&|^')} {x()})"
        if k==4: return f"({x()} {r.choice(('<','<=','>','==','!=','&&','||'))} {x()})"
        if k==5: return f"($signed({x()}) {r.choice(('<','>=','>>>','*','+'))} $signed({rd()}))"
        if k==6: return f"({x()} {r.choice(('>>','<<','>>>'))} {r.choice(('c','a','3','a[3:0]'))})"
        if k==7: return f"({rd()} ? {x()} : {x()})"
        if k==8: return f"{{{x()}, {x()}}}"
        if k==9: return f"{{{r.randrange(1,4)}{{{rd()}}}}}"
        if k==10: return f"{r.choice(('~','-','!','^','&','|','~^'))}({x()})"
        if k==11: return f"({x()} {r.choice('/%')} {r.choice((lit(4)+' ', '(a|1)', '(b[7:0]|8\'d1)'))})"
        if k==12: return f"$signed({x()})"
        if k==13: return f"{r.choice((3,9,32,40,64,77))}'({x()})"
        if k==14: return f"{r.choice(('$countones','$onehot','$onehot0','$clog2','fn'))}({x()})"
        return f"{{<<{r.choice((1,2,4,8))}{{{rd()}}}}}" if False else x()
    nreg=r.randrange(2,6); 
    for i in range(nreg): regs[f"r{i}"]=W()
    s=lambda w: r.choice(("","signed ")) 
    for v,w in regs.items(): decl.append(f" logic {s(w)}[{w-1}:0] {v}{r.choice(('',' = 1',' = '+chr(39)+'1'))};")
    pool.update(regs)
    ms=r.choice((3,4,5,8)); mw=r.choice((8,32,72)); decl.append(f" logic [{mw-1}:0] m [0:{ms-1}]; integer i; logic [{mw-1}:0] mo; assign mo = m[c];"); pool["mo"]=mw
    order=[]
    for i in range(r.randrange(1,5)):
        w=W(); decl.append(f" {r.choice(('wire','wire signed'))} [{w-1}:0] w{i} = {e(2)};"); pool[f"w{i}"]=w
    decl.insert(0,f" function automatic {r.choice(('','signed '))}[8:0] fn(input signed [{W()-1}:0] x); fn = {r.choice(('x + 1','-x','x >>> 2','x[0] ? 3 : x'))}; endfunction")
    if r.random()<.5:
        w=W(); pool0=dict(pool); decl.append(f" logic [{w-1}:0] cb; always_comb begin cb = {e(1)}; "+r.choice((f"for (int j=0;j<{min(w,8)};j++) if (a[j]) cb[j] = !cb[j];", f"case (c) 0,1: cb = {e(1)}; 3: cb = cb + 1; default: ; endcase", f"casez (a) 8'b1???_???1: cb = {e(1)}; 8'b01??????: cb = ~cb; default: cb = {e(1)}; endcase"))+" end"); pool["cb"]=w
    rs=[*regs]; r.shuffle(rs)
    def asg(v,d=0):
        w=regs[v]; k=r.random()
        if k<.5: return f"{v} <= {e(2)};"
        if k<.65 and w>=8: return f"{v}[c] <= {e(1)};"
        if k<.8 and w>4: h=r.randrange(2,w); l=r.randrange(0,h); return f"{v}[{h}:{l}] <= {e(1)};"
        if k<.9: return f"if ({rd()}) {v} <= {e(2)}; else {v} <= {e(1)};"
        return f"case (c) 0: {v} <= {e(1)}; 1,2: {v} <= {v} + 1; default: if ({rd()}) {v} <= {e(1)}; endcase"
    rst=r.choice(("","","rst","arst","both"))
    n=0
    while rs:
        k=[rs.pop() for _ in range(min(len(rs),r.randrange(1,3)))]; edge=r.choice(("posedge clk","posedge clk","posedge clk","negedge clk","posedge ck2"))
        b=" ".join(asg(v) for v in k)
        q=r.random()
        if q<.3: b=f"if (rst) begin {' '.join(f'{v} <= {r.choice((0,1,5))};' for v in k)} end else begin {b} end"; edge+=" or posedge rst" if r.random()<.5 else ""
        body.append(f" always_ff @({edge}) begin {b} end")
    body.append(r.choice((f" always @(posedge clk) begin if (a[0]) m[c] <= {e(1)}; if (rst) for (i=0;i<{ms};i=i+1) m[i] <= 0; end",f" always @(posedge clk) if (a[1]) m[c][{r.randrange(0,mw-7)} +: 8] <= {e(1)};",f" always_ff @(posedge clk) m[c] <= {e(1)};")))
    outs=[*regs,"mo"]+[v for v in pool if v[0] in "w"]+(["cb"] if "cb" in pool else [])
    return f"module {name}(input clk, ck2, rst, input [7:0] a, input [{ins['b']-1}:0] b, input [2:0] c, "+", ".join(f"output [{pool[v]-1}:0] o_{v}" for v in outs)+");\n"+"\n".join(decl+body)+"\n"+"".join(f" assign o_{v} = {v};" for v in outs)+"\nendmodule\n"
if __name__=="__main__":
    n,s=int(sys.argv[1]),int(sys.argv[2]); c=collections.Counter(); d="/tmp/rev_g13_a/findings/my"; os.makedirs(d,exist_ok=True)
    for k in range(s,s+n):
        t=make(f"m{k}",random.Random(k)); f=f"{d}/m{k}.sv"; open(f,"w").write(t); o,x,sec=check.apart(120,[f],f"m{k}",None,None); c[o]+=1
        if o in ("same",) : os.remove(f)
        if o not in ("same","two answers"): print(k,o,sec,x[:300],flush=True)
    print(c,flush=True)
