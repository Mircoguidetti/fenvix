"""random circuits with very small variables: several processes (clocked, on a clock or a reset made inside, combinational with or without a value on every path, latches), arrays of 2 or 3 elements of 2 or 3 bits, nested named blocks with disable, loops with break and continue, = and <= in one process, tasks that write module variables"""
def make(r,name):
    V=[]; decl=[]; body=[]; two=r.random()<.35
    nv=r.choice((3,4,5))
    owner={}
    for v in range(nv):
        k=r.choice(("arr","arr","vec","vec","bit")); n=r.choice((2,2,3)) if k=="arr" else 0; w=r.choice((2,3)) if k!="bit" else 1
        V.append((f"v{v}",k,n,w)); decl.append(f"  logic [{w-1}:0] v{v}{f' [0:{n-1}]' if n else ''};")
    np=r.choice((2,3,3)); ow=[[] for _ in range(np)]
    for q,v in enumerate(V): ow[q%np if q<np else r.randrange(np)].append(v)
    share=set()
    for v in V:
        if r.random()<.6:
            for p in r.sample(range(np),2):
                if v not in ow[p]: ow[p].append(v)
            share.add(v[0])
    seen=[]
    for p in range(np):
        mine=ow[p]; how=r.choice(("ff","ff","ff","ff","ffr","ffg")); seq=how.startswith("ff"); kinds={v[0]:("<=" if v[0] in share or r.random()<.7 else "=") if seq else "=" for v in mine}
        readable=(V if seq else seen+mine)
        lp=[]; bl=[]; c=[0]
        def ix(n):
            x=r.random()
            if lp and x<.35: q=r.choice(lp); return r.choice((q,q,f"({q}+1)%{n}"))
            if x<.65: return str(r.randrange(n))
            return r.choice(("s[0]","s[1]","i","a[0]") if n==3 else ("s[0]","s[1]","a[0]","s[2]"))
        def pl(v,part=.25):
            t=v[0]+(f"[{ix(v[2])}]" if v[2] else "")
            if v[3]>1 and r.random()<part: t+=r.choice((f"[{r.randrange(v[3])}]","[1:0]" if v[3]==3 else "[0]"))
            return t
        def ex(d=0):
            x=r.random()
            if x<.3 or d>2: return r.choice(("a","b","s","i","1","2'd2","3'd5","a[1:0]"))
            if x<.7 and readable: return pl(r.choice(readable))
            if x<.9: return f"({ex(d+1)}{r.choice('+-^&|')}{ex(d+1)})"
            return f"({cd()} ? {ex(d+1)} : {ex(d+1)})"
        def cd(): return r.choice(("s[0]","s[1]","s[2]","!s[0]","a[0]","b[1]","a==b","i==1",f"{ex(2)}!=0",f"{ex(2)}<{ex(2)}"))
        def asg():
            v=r.choice(mine); return f"{pl(v)} {kinds[v[0]]} {ex()};"
        def st(d):
            x=r.random()
            if x<.4 or d>3: return asg()
            if x<.6: return f"if ({cd()}) begin {ss(d+1)} end"+(f" else begin {ss(d+1)} end" if r.random()<.5 else "")
            if x<.66: return f"case (s[1:0]) 0: begin {ss(d+1)} end 1,2: begin {ss(d+1)} end {'default: begin '+ss(d+1)+' end' if r.random()<.6 else ''} endcase"
            if x<.76 and len(lp)<2:
                q=f"q{p}{c[0]}"; c[0]+=1; lp.append(q); t=ss(d+1); lp.pop(); return f"for (int {q}=0; {q}<{r.choice((2,2,3))}; {q}++) begin {t} end"
            if x<.85 and len(bl)<2:
                q=f"b{p}{c[0]}"; c[0]+=1; bl.append(q); t=ss(d+1); bl.pop(); return f"begin : {q} {t} end"
            j=(["break;","continue;"] if lp else [])+[f"disable {q};" for q in bl]
            if not j: return asg()
            return f"if ({cd()}) begin {asg() if r.random()<.5 else ''} {r.choice(j)} end"
        def ss(d): return " ".join(st(d) for _ in range(r.choice((1,2,2,3)) if d else r.choice((2,3,4))))
        t=ss(0)
        if not seq and (how=="comb" or r.random()<.4): t=" ".join((f"{v[0]} = {r.choice(('0','a','1'))};" if not v[2] else r.choice((f"{v[0]} = '{{default: {r.choice(('0','a'))}}};"," ".join(f"{v[0]}[{q}] = {r.choice(('b','0'))};" for q in range(v[2]))))) for v in mine)+" "+t
        ck="clk" if not two or p%2==0 else "ck2"
        if how=="ffi": body.append(f"  always @(posedge {ck} iff {cd()}) begin {t} end")
        elif how in("ff","ffr"):
            z=" ".join((f"{v[0]} {kinds[v[0]]} {r.choice(('0','1'))};" if not v[2] else f"for (int z=0; z<{v[2]}; z++) {v[0]}[z] {kinds[v[0]]} 0;") for v in mine)
            body.append(f"  always @({r.choice(('posedge','posedge','negedge'))} {ck}{' or posedge rst' if how=='ffr' else ''}) begin {'if (rst) begin '+z+' end else begin' if how=='ffr' else ''} {t} {'end' if how=='ffr' else ''} end")
        elif how=="ffg": decl.append(f"  logic en{p}; always_latch if (!{ck}) en{p} = {cd().replace(V[0][0],V[0][0])}; wire g{p} = {ck} & en{p};"); body.append(f"  always @(posedge g{p}) begin {t} end")
        elif how=="latch": body.append(f"  always_latch begin {t} end")
        else: body.append(f"  always @* begin {t} end")
        seen=seen+mine
    if r.random()<.5: body=body[::-1]
    po=[]; 
    for v in V:
        for q in range(v[2] or 1): po.append(f"output [{v[3]-1}:0] o{v[0]}_{q}"); decl.append(f"  assign o{v[0]}_{q} = {v[0]}{f'[{q}]' if v[2] else ''};")
    return f"module {name}(input clk, {'ck2, ' if two else ''}rst, input [2:0] a, b, s, input [1:0] i, {', '.join(po)});\n"+"\n".join(decl+body)+"\nendmodule\n",("clk=2" if not two else r.choice(("clk=4,ck2=6@1","clk=2,ck2=4","clk=6,ck2=10@3")))+" rst"
