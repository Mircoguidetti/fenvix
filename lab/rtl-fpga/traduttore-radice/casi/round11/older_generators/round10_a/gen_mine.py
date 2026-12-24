"""Generatore del revisore: procedure con = e <= mescolati, funzioni e task con effetti, array non impaccati, strutture, vettori a due dimensioni, indici fuori misura, cicli con break/continue/return, latch, memorie, reset asincroni, aritmetica con segno e larghezze da 1 a 130."""
import random
class G:
    def __init__(s,r,two=False):
        s.r=r; s.n=0; s.dec=[]; s.body=[]; s.v={}; s.arr={}; s.fn=[]; s.outs=[]; s.clk=['clk']*3+(['clk2'] if two else []); s.pre=[]; s.funcs=[]
        for n,w,sg in(('a',8,0),('b',16,1),('c',33,0),('d',4,1),('e',1,0),('f',70,0),('g',3,0)): s.v[n]=(w,sg)
    def name(s,k): s.n+=1; return f'{k}{s.n}'
    def W(s): return s.r.choice([1,1,2,3,4,5,7,8,8,12,16,16,17,31,32,32,33,40,63,64,65,70,100])
    def pick(s,avoid=()):
        k=[x for x in s.v if x not in avoid]; return s.r.choice(k)
    def lit(s,w=None):
        r=s.r; w=w or r.choice([1,3,8,16,32,40]); x=r.choice([0,1,(1<<w)-1,1<<w-1,r.getrandbits(w),r.randrange(0,8)])&(1<<w)-1
        return f"{w}'{r.choice(['','s'])}h{x:x}" if r.random()<.8 else str(r.choice([0,1,2,3,5,7,-1,-3,31,32]))
    def leaf(s,av):
        r=s.r; k=r.random()
        if k<.12: return s.lit()
        if k<.2 and s.arr:
            n=r.choice([x for x in s.arr if x not in av] or [None])
            if n: w,sz,lo=s.arr[n]; return f'{n}[{s.idx(av)}]'
        n=s.pick(av); w,_=s.v[n]; k=r.random()
        if k<.6 or w<2: return n
        if k<.72: return f'{n}[{r.randrange(w)}]'
        if k<.8: lo=r.randrange(w); hi=r.randrange(lo,w); return f'{n}[{hi}:{lo}]'
        if k<.9: return f'{n}[{s.idx(av)}]'
        return f"{n}[{s.idx(av)} {r.choice(['+:','-:'])} {r.randrange(1,min(w,20)+1)}]"
    def idx(s,av):
        r=s.r; k=r.random(); small=[x for x in s.v if s.v[x][0]<=8 and x not in av]
        if k<.7 and small: return r.choice(small)
        if k<.85 and small: return f'({r.choice(small)} {r.choice("+-^")} {r.randrange(4)})'
        return str(r.randrange(8))
    def ex(s,d,av=()):
        r=s.r
        if d<=0 or r.random()<.15: return s.leaf(av)
        k=r.random(); e=lambda:s.ex(d-1,av)
        if k<.35: return f"({e()} {r.choice(['+','-','&','|','^','~^','*'])} {e()})"
        if k<.42: return f"({e()} {r.choice(['/','%'])} {e()})"
        if k<.55: return f"({e()} {r.choice(['<<','>>','>>>','<<<'])} {r.choice([s.idx(av),s.lit(3),s.leaf(av)])})"
        if k<.68: return f"({e()} {r.choice(['<','>','<=','>=','==','!=','===','&&','||'])} {e()})"
        if k<.78: return f"({e()} ? {e()} : {e()})"
        if k<.85: return f"({r.choice(['~','-','!','&','|','^','~&','~|','+'])}{e()})"
        if k<.89: return f"{{{s.leafv(av)}, {s.leafv(av)}}}"
        if k<.91: return f"{{{r.randrange(1,4)}{{{s.leafv(av)}}}}}"
        if k<.95: return f"{r.choice(['$signed','$unsigned'])}({e()})"
        if k<.97: return f"$countones({s.leafv(av)})"
        if s.funcs: f,n=r.choice(s.funcs); return f"{f}({', '.join(e() for _ in range(n))})"
        return e()
    def leafv(s,av):
        for _ in range(20):
            x=s.leaf(av)
            if "'" in x or x[0] not in '-0123456789': return x
        return 'a'
    # istruzioni: vars = {nome:(w)} scrivibili, op = '=' o '<='
    def target(s,n,av):
        r=s.r; w=s.v[n][0]; k=r.random()
        if k<.55 or w<2: return n
        if k<.65: return f'{n}[{r.randrange(w)}]'
        if k<.75: lo=r.randrange(w); hi=r.randrange(lo,w); return f'{n}[{hi}:{lo}]'
        if k<.88: return f'{n}[{s.idx(av)}]'
        return f"{n}[{s.idx(av)} +: {r.randrange(1,min(w,12)+1)}]"
    def stm(s,wr,d,av,ind,loop=None):
        """wr: [(nome, op)]"""
        r=s.r; k=r.random(); p='  '*ind
        if d<=0 or k<.45:
            n,op=r.choice(wr)
            if n in s.arr:
                w,sz,lo=s.arr[n]; t=f'{n}[{s.idx(av)}]'
                if r.random()<.25 and w>1: t+=f'[{s.idx(av)}]' if r.random()<.5 else f'[{r.randrange(w)}]'
                return [f'{p}{t} {op} {s.ex(2,av)};']
            if op=='=' and r.random()<.08: return [f"{p}{n} {r.choice(['+=','-=','^=','|=','&='])} {s.ex(1,av)};"]
            m=[x for x,o in wr if x not in s.arr and o==op and x!=n]
            if m and r.random()<.08: return [f'{p}{{{s.target(n,av)}, {s.target(r.choice(m),av)}}} {op} {s.ex(2,av)};']
            return [f'{p}{s.target(n,av)} {op} {s.ex(2,av)};']
        if k<.7:
            o=[f'{p}if ({s.ex(1,av)}) begin']+s.blk(wr,d-1,av,ind+1,loop)+[f'{p}end']
            if r.random()<.6: o+=[f'{p}else begin']+s.blk(wr,d-1,av,ind+1,loop)+[f'{p}end']
            return o
        if k<.85:
            sel=s.leafv(av); kind=r.choice(['case','case','casez','case inside']); ins=' inside' if 'inside' in kind else ''; o=[f"{p}{r.choice(['','','unique ','priority ']) if 0 else ''}{kind.split()[0]} ({sel}){ins}"]
            for _ in range(r.randrange(1,5)):
                it=', '.join((s.lit() if kind!='casez' or r.random()<.4 else "4'b"+''.join(r.choice('01?') for _ in range(4))) if not ins or r.random()<.6 else f'[{r.randrange(8)}:{r.randrange(8,30)}]' for _ in range(r.randrange(1,3)))
                o+=[f'{p}  {it}: begin']+s.blk(wr,d-1,av,ind+2,loop)+[f'{p}  end']
            if r.random()<.6: o+=[f'{p}  default: begin']+s.blk(wr,d-1,av,ind+2,loop)+[f'{p}  end']
            return o+[f'{p}endcase']
        if k<.95:
            i=s.name('i'); s.v[i]=(32,1); n=r.randrange(1,6); o=[f'{p}for (int {i} = 0; {i} < {n}; {i}++) begin']+s.blk(wr,d-1,av,ind+1,True)+[f'{p}end']; del s.v[i]; return o
        if loop and k<.98: return [f"{p}if ({s.ex(1,av)}) {r.choice(['break','continue'])};"]
        return s.stm(wr,0,av,ind)
    def blk(s,wr,d,av,ind,loop=None): return sum((s.stm(wr,d,av,ind,loop) for _ in range(s.r.randrange(1,4))),[])
    def decl(s,n,w,sg,init=''): s.dec.append(f"  logic {'signed ' if sg else ''}[{w-1}:0] {n}{init};")
    def newvar(s,k): n=s.name(k); w=s.W(); sg=int(s.r.random()<.3); return n,w,sg
    def func(s):
        r=s.r; f=s.name('fn'); n=r.randrange(1,4); old=dict(s.v),dict(s.arr),s.funcs; s.v={}; s.arr={}; s.funcs=[]; ar=[]
        for k in range(n): x=f'x{k}'; w=s.W(); sg=int(r.random()<.3); s.v[x]=(w,sg); ar.append(f"input logic {'signed ' if sg else ''}[{w-1}:0] {x}")
        w=s.W(); s.v['t']=(s.W(),0); tw=s.v['t'][0]; s.v[f]=(w,0)
        b=[f'    t = {s.ex(1,(f,"t"))}; {f} = {s.ex(1,(f,))};']+s.blk([(f,'='),('t','=')],2,(f,),2)
        if r.random()<.4: b.append(f'    if ({s.ex(1,(f,))}) return {s.ex(1,(f,))};'); b+=s.stm([(f,'=')],1,(f,),2)
        s.fn+=[f"  function automatic logic [{w-1}:0] {f}({', '.join(ar)});",f'    logic [{tw-1}:0] t;']+b+['  endfunction']
        s.v,s.arr,s.funcs=old; s.funcs=s.funcs+[(f,n)]
    def comb(s):
        r=s.r; vs=[s.newvar('w') for _ in range(r.randrange(1,4))]
        for n,w,sg in vs: s.decl(n,w,sg)
        av=[n for n,_,_ in vs]; o=['  always_comb begin']
        for n,w,sg in vs: s.v[n]=(w,sg)
        for i,(n,w,sg) in enumerate(vs): o.append(f'    {n} = {s.ex(2,av[i:])};')
        if r.random()<.7: o+=s.blk([(n,'=') for n in av],2,() if r.random()<.6 else av,2)
        s.body+=o+['  end']
    def assign(s): n,w,sg=s.newvar('u'); s.decl(n,w,sg); s.body.append(f'  assign {n} = {s.ex(3)};'); s.v[n]=(w,sg)
    def ff(s):
        r=s.r; vs=[s.newvar('q') for _ in range(r.randrange(1,4))]; tmp=[]
        for n,w,sg in vs: s.decl(n,w,sg,f" = {s.lit(w if w<60 else 8)}" if r.random()<.3 else '')
        loc=''
        for n,w,sg in vs: s.v[n]=(w,sg)
        wr=[(n,'<=') for n,_,_ in vs]
        if r.random()<.5:
            n,w,sg=s.newvar('t'); s.decl(n,w,sg); s.v[n]=(w,sg); tmp=[n]; wr.append((n,'=')); 
        ed=r.choice(['posedge','posedge','posedge','negedge']); ck=r.choice(s.clk); rs=r.random()<.4; sens=f'{ed} {ck}'+(' or negedge rst_n' if rs else '')
        o=[f'  always @({sens})'+(' if (!rst_n) begin '+' '.join(f'{n} <= {s.lit(w if w<60 else 8) if r.random()<.85 else s.ex(1,tmp)};' for n,w,_ in vs)+(f' {tmp[0]} = 0;' if tmp else '')+' end else begin' if rs else ' begin')]
        if tmp and r.random()<.7: o.append(f'    {tmp[0]} = {s.ex(2)};')
        o+=s.blk(wr,3,(),2); s.body+=o+['  end']
        if tmp: del s.v[tmp[0]] 
    def array(s):
        r=s.r; n=s.name('m'); w=s.W(); sz=r.choice([2,3,4,5,8,8,16,20]); s.dec.append(f"  logic [{w-1}:0] {n} [{f'0:{sz-1}' if r.random()<.7 else f'{sz-1}:0'}];"); s.arr[n]=(w,sz,0)
        op=r.choice(['<=','<=','<=','=']); ck=r.choice(s.clk); rs=r.random()<.3; q,qw,sg=s.newvar('r'); s.decl(q,qw,sg); s.v[q]=(qw,sg)
        o=[f"  always @(posedge {ck}{' or negedge rst_n' if rs else ''})"+(f" if (!rst_n) begin for (int i = 0; i < {sz}; i++) {n}[i] {op} {s.lit(min(w,32))}; end else begin" if rs else ' begin')]
        s.body+=o+s.blk([(n,op),(q,'<=')],2,(),2)+['  end']
        if op=='=' : del s.arr[n]
    def combarr(s):
        r=s.r; n=s.name('k'); w=s.W(); sz=r.choice([2,3,4,5,8]); s.dec.append(f'  logic [{w-1}:0] {n} [0:{sz-1}];'); o=['  always_comb begin',f'    for (int i = 0; i < {sz}; i++) {n}[i] = {s.ex(1)};']; s.arr[n]=(w,sz,0)
        s.body+=o+s.blk([(n,'=')],2,(),2)+['  end']
    def latch(s):
        r=s.r; n,w,sg=s.newvar('l'); s.decl(n,w,sg); c=r.choice(['clk','!clk','e','clk && e','a[0]',s.leafv(())]); s.body.append(f"  always_latch if ({c}) {n} = {s.ex(2)};" if r.random()<.6 else f"  always_latch begin if ({c}) {n} = {s.ex(1)}; else if ({s.ex(1)}) {n} = {s.ex(1)}; end"); s.v[n]=(w,sg)
    def bits(s):
        r=s.r; n,w,sg=s.newvar('p'); w=max(w,4); s.decl(n,w,sg); c=r.randrange(1,w); s.v[n]=(w,sg); ck=r.choice(s.clk)
        s.body+=[f'  always @(posedge {ck}) begin {n}[{c-1}:0] <= {s.ex(2)}; if ({s.ex(1)}) {n}[0] <= {s.ex(1)}; end',f"  always @(posedge {r.choice(s.clk)}{' or negedge rst_n) if (!rst_n) '+n+f'[{w-1}:{c}] <= 0; else' if r.random()<.5 else ')'} if ({s.ex(1)}) {n}[{w-1}:{c}] <= {s.ex(2)};"]
    def struct(s):
        r=s.r; t=s.name('st'); fs=[(f'm{k}',r.choice([1,3,4,8,9,16])) for k in range(r.randrange(2,5))]; w=sum(x for _,x in fs); n=s.name('s')
        s.dec.insert(0,f"  typedef struct packed {{ {' '.join(f'logic [{x-1}:0] {f};' for f,x in fs)} }} {t};"); cnt=r.randrange(1,4); s.dec.append(f'  {t}{f" [{cnt-1}:0]" if cnt>1 else ""} {n};')
        ix=lambda:f'[{s.idx(())}]' if cnt>1 else ''; rs=r.random()<.4
        o=[f"  always_ff @(posedge {r.choice(s.clk)}{' or negedge rst_n' if rs else ''}) "+(f"if (!rst_n) {n} <= '0; else " if rs else '')+'begin']
        for f,x in fs:
            if r.random()<.8: o.append(f"    {f'if ({s.ex(1)}) ' if r.random()<.5 else ''}{n}{ix()}.{f} <= {s.ex(2)};")
        s.body+=o+['  end']
        for f,x in fs: s.v[f'{n}{f"[{r.randrange(cnt)}]" if cnt>1 else ""}.{f}']=(x,0)
    def sub(s):
        r=s.r; m=s.name('Sub'); w=s.W(); q=r.randrange(1,5); k=r.randrange(1,4); u,uw,_=s.newvar('y')
        s.pre.append(f"module {m} #(parameter W = 4, parameter N = 2) (input c, input r, input [W-1:0] x, output logic [W-1:0] y);\n  {r.choice(['','/* verilator no_inline_module */'])}\n  logic [W-1:0] sh [N];\n  always_ff @(posedge c or negedge r) if (!r) begin for (int i = 0; i < N; i++) sh[i] <= W'(i{r.choice('+*^')}3); end else begin sh[0] <= x {r.choice('+^-')} {r.choice(['y','1'])}; for (int i = 1; i < N; i++) sh[i] <= sh[i-1]; end\n  assign y = sh[N-1]{r.choice(['',' ^ x',' + sh[0]'])};\nendmodule")
        s.decl(u,w,0); s.body.append(f'  {m} #(.W({w}), .N({k})) {s.name("i_")} (.c({r.choice(s.clk)}), .r(rst_n), .x({s.ex(1)}), .y({u}));'); s.v[u]=(w,0)
    def gen(s):
        r=s.r; n,w,sg=s.newvar('v'); w=max(3,min(w,24)); s.decl(n,w,0); av=(n,); gv=s.name('gi'); s.dec.append(f'  genvar {gv};')
        s.body.append(f"  generate for ({gv} = 0; {gv} < {w}; {gv} = {gv} + 1) begin : {s.name('gb')} if ({gv} % 2 == 0) assign {n}[{gv}] = ^({s.ex(1)}) ^ a[{gv} % 8]; else always @(posedge {r.choice(s.clk)}) {n}[{gv}] <= {n}[{gv} - 1] {r.choice('&|^')} ({s.ex(1)} != 0); end endgenerate"); s.v[n]=(w,0)
    def task(s):
        r=s.r; q,w,sg=s.newvar('q'); p,w2,sg2=s.newvar('q'); s.decl(q,w,sg); s.decl(p,w2,sg2); s.v[q]=(w,sg); s.v[p]=(w2,sg2); t=s.name('tk')
        old=dict(s.v),dict(s.arr),s.funcs; s.v={'x':(16,0),'z':(w,0),q:(w,sg)}; s.arr={}; b=s.blk([('z','=')],2,(),3); s.v,s.arr,s.funcs=old
        s.fn+=[f'  task automatic {t}(input logic [15:0] x, output logic [{w-1}:0] z);',f'    z = x ^ {q};']+b+[f'    {p} <= z + 1;','  endtask']
        s.v['t_loc']=(w,0); s.body+=[f'  always @(posedge {r.choice(s.clk)}) begin : {s.name("bl")}',f'    logic [{w-1}:0] t_loc; {t}({s.ex(2,("t_loc",))}, t_loc);',f'    if ({s.ex(1)}) {q} <= t_loc;','  end']; del s.v['t_loc']
KINDS=['comb']*4+['assign']*3+['ff']*6+['array']*3+['combarr','latch','bits','bits','struct','struct','sub','sub','task','task']
def module(name,r,n=5):
    s=G(r,r.random()<.25)
    for _ in range(r.randrange(0,3)): s.func()
    for k in r.choices(KINDS,k=n+r.randrange(n)): getattr(s,k)()
    base={'a','b','c','d','e','f','g'}; outs=[]; asg=[]
    for n,(w,_) in s.v.items():
        if n not in base: o=f'o{len(outs)}'; outs.append(f'output [{w-1}:0] {o}'); asg.append(f'  assign {o} = {n};')
    for n,(w,sz,_) in s.arr.items():
        o=f'o{len(outs)}'; outs.append(f'output [{w-1}:0] {o}'); asg.append(f'  assign {o} = {n}[g];')
    p='input clk, input clk2, input rst_n, input [7:0] a, input signed [15:0] b, input [32:0] c, input signed [3:0] d, input e, input [69:0] f, input [2:0] g'
    return '\n'.join([*s.pre,f"module {name}({', '.join([p,*outs])});",*s.dec,*s.fn,*s.body,*asg,'endmodule',''])
