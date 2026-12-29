"""gen_ai.py FIRST LAST : random pieces of AI chips (pipelines of mixed widths and signs, struct, banks of memory with byte enables, arbiters, latches, gated clock, two clocks), judged by check.apart; prints what is not `same`"""
import sys, os, random, re
FR='/tmp/rev_g36_a/repo/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0, FR)
import check
from concurrent.futures import ThreadPoolExecutor
def make(seed):
    r=random.Random(seed); two=r.random()<.2; N=r.choice([2,3,4]); W=r.choice([4,5,7,8,9,12]); top=f'ai{seed}'
    ck=lambda: r.choice(['clk','clk','ck2']) if two else 'clk'
    decl=[]; body=[]; sig=[]   # (name,width,signed)
    def new(w=None,s=None,kind='logic'):
        w=w or r.choice([1,3,W,W,2*W,W+1,16,20]); s=r.random()<.5 if s is None else s; n=f's{len(sig)}'; decl.append(f"{kind} {'signed ' if s else ''}[{w-1}:0] {n};"); sig.append((n,w,s)); return n,w,s
    inp=[('a',N*W,False),('b',N*W,True),('c',W,True),('i',3,False),('j',5,False),('v',1,False),('w',1,False)]
    def leaf():
        n,w,s=r.choice(inp*1+sig*2 if sig else inp); k=r.random()
        if k<.55 or w<4: return n
        if k<.7: lo=r.randrange(w-2); hi=r.randrange(lo,w); return f"{n}[{hi}:{lo}]"
        if k<.8 and n in('a','b'): return f"{n}[(i%{N})*{W} +: {W}]"
        if k<.9: return f"$signed({n})"
        return f"$unsigned({n})"
    def ex(d=0):
        k=r.random()
        if d>3 or k<.22: return leaf()
        if k<.3: return f"{r.choice([4,8,16,32])}'{r.choice(['s',''])}d{r.randrange(8)}"
        if k<.62: return f"({ex(d+1)} {r.choice(['+','-','*','&','|','^','+','-','*'])} {ex(d+1)})"
        if k<.7: return f"({ex(d+1)} {r.choice(['>>>','>>','<<','<<<'])} {r.choice(['i','j','2',str(W)])})"
        if k<.8: return f"({ex(d+1)} {r.choice(['<','>','<=','>=','==','!='])} {ex(d+1)} ? {ex(d+1)} : {ex(d+1)})"
        if k<.85: return f"{{{leaf()}, {leaf()}}}"
        if k<.9: return f"{r.choice(['~','-','|','^','&','!'])}({ex(d+1)})"
        if k<.95: return f"{r.choice([W,2*W,W+3])}'({ex(d+1)})"
        return f"{{{r.choice([2,3])}{{{leaf()}}}}}"
    for _ in range(r.randrange(4,9)):
        k=r.random()
        if k<.3: e=ex(); n,w,s=new(); body.append(f"assign {n} = {e};")
        elif k<.6:
            e,f,c=ex(),ex(),ex(); n,w,s=new(); rs=r.random(); kc=ck()
            if rs<.35: body.append(f"always_ff @(posedge {kc} or negedge rst_n) if (!rst_n) {n} <= '0; else if ({c}) {n} <= {e}; else {n} <= {r.choice([f, n+' + 1', f'{n} - ({f})'])};")
            elif rs<.6: body.append(f"always_ff @(posedge {kc}) begin {n} <= {e}; if ({c}) {n} <= {f}; end")
            elif rs<.8 and w>7: lo=r.randrange(w//2); body.append(f"always_ff @(posedge {kc}) begin {n} <= {e}; if ({c}) {n}[{lo} +: {w//2}] <= {f}; {n}[{r.randrange(w)}] <= {c}; end")
            else: body.append(f"always_ff @({r.choice(['posedge','negedge'])} {kc}) case (i[1:0]) 0: {n} <= {e}; 1: {n} <= {f}; {r.choice(['default: '+n+' <= '+c+';',''])} endcase")
        elif k<.7:   # accumulate in a loop
            n,w,s=new(max(W*2,16),True); a_,b_=r.choice([('a','b'),('b','b'),('a','a')]); body.append(f"always_comb begin {n} = {leaf() if False else 0}; for (int k=0;k<{N};k++) begin if ({'v' if r.random()<.5 else '1'}) {n} {r.choice(['+=','-=','^='])} $signed({a_}[k*{W} +: {W}]) * {r.choice(['$signed','$unsigned',''])}({b_}[k*{W} +: {W}]){r.choice(['',' >>> i',' + k'])}; end end")
        elif k<.85:   # memory
            q=len(sig); B=r.choice([1,2,4]); mw=8*B; D=r.choice([4,8,6,16]); m=f"m{q}"; n,w,s=new(mw,False); decl.append(f"logic [{mw-1}:0] {m} [{D}];"); aw=(D-1).bit_length(); ad=r.choice([f"{aw}'(j)",f"a[{aw-1}:0]"]); rd=r.choice([f"{aw}'(i)",f"b[{aw-1}:0]"]); e=ex(); g=f"if (32'({ad}) < {D})" if D==6 else ''
            wr=f"for (int k=0;k<{B};k++) if (a[k%{N*W}]) {m}[{ad}][k*8 +: 8] <= 8'(({e}) >> (8*k));" if r.random()<.6 else f"{m}[{ad}] <= {e};"
            k1=ck(); body.append(f"always_ff @(posedge {k1}) if (w) {g} begin {wr} end"); body.append(f"always_ff @(posedge {k1}) if (v) {n} <= {m}[{rd}];" if r.random()<.7 else f"assign {n} = {m}[{rd}];")
        elif k<.93:   # gated clock
            e=ex(); x=len(sig); n,w,s=new(); decl.append(f"logic l{x}; wire g{x};"); kc=ck(); body.append(f"always_latch if (!{kc}) l{x} = {leaf()}; assign g{x} = {kc} & l{x}; always_ff @(posedge g{x}) {n} <= {e};".replace(f"= {n}",f"= v"))
        else:
            e=ex(); n,w,s=new(8,None); body.append(f"always_comb begin {n} = '0; for (int k=0;k<8;k++) if ({e} > k*3) begin {n} = 8'(k); {'break;' if r.random()<.3 else ''} end end")
    outs=''.join(f", output logic [{w-1}:0] o{k}" for k,(n,w,s) in enumerate(sig)); asg=' '.join(f"assign o{k} = {n};" for k,(n,w,s) in enumerate(sig))
    return top,f"module {top}(input logic clk{', ck2' if two else ''}, rst_n, input logic [{N*W-1}:0] a, input logic signed [{N*W-1}:0] b, input logic signed [{W-1}:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w{outs});\n "+'\n '.join(decl+body)+f"\n {asg}\nendmodule\n"
F='/tmp/rev_g36_a/findings/ai'; os.makedirs(F,exist_ok=True); tot={}
def go(s):
    t,x=make(s); f=f'{F}/{t}.sv'; open(f,'w').write(x); return (s,*check.apart(60,[f],t))
if __name__=='__main__':
    with ThreadPoolExecutor(int(os.environ.get('J','1'))) as p:
        for s,o,d,sec in p.map(go,range(int(sys.argv[1]),int(sys.argv[2]))):
            k=o+(' proved' if 'all the states' in d else ''); tot[k]=tot.get(k,0)+1
            if o not in ('same','two answers','no reference') or sec>60: print(s,o,sec,d[:400],flush=True)
    print(tot)
