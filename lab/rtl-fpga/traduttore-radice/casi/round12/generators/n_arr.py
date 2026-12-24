"""arrays (1-2 unpacked dimensions; elements plain, packed 2-D or struct) written by several processes, by pieces, on several edges, by latches, by assigns to single bits; read by every means"""
import random
def make(r,top):
    ck={"clk":(2,0)}; two=r.random()<.3
    if two: ck["clk2"]=r.choice([(6,1),(4,0),(10,3),(2,0)])
    W=r.choice([4,6,8,8,12,16,36,72]); D=r.choice([2,3,4,5,6,8]); P=r.choice([1,2,W//2]) ; LN=W//P
    aw=max(1,(D-1).bit_length()); L=[]; outs=[]
    ins=f"input clk, {'input clk2, ' if two else ''}input rst_n, rst, input [3:0] we, input [{aw-1}:0] a, b, c, input [{W-1}:0] d, e, input [3:0] s"
    L.append(f"typedef struct packed {{ logic [{P-1}:0] hi; logic [{W-P-1}:0] lo; }} st;")
    pw=max(1,(LN-1).bit_length())
    def addr(): return r.choice(["a","b","c","a","a^b",str(r.randrange(D)),"s[%d:0]"%(aw-1) if aw<=4 else "a"])
    def en(): return r.choice(["we[0]","we[1]","we[2]","we[3]","we[0]&&!we[1]","s[0]","d[0]^s[1]","1"])
    def val(w,arr): 
        x=r.choice(["d","e","(d^e)","(d+e)",f"{{{W}{{s[1]}}}}","~d"]+arr); return x
    def clk(): return r.choice(["posedge clk"]*4+["negedge clk"]+(["posedge clk2"]*3 if two else []))
    na=r.choice([1,1,2])
    reads=[]
    for q in range(na):
        m=f"m{q}"; kind=r.choice(["plain","pack","struct","two"]); D2=2
        if kind=="plain": L.append(f"logic [{W-1}:0] {m} [0:{D-1}];")
        elif kind=="pack": L.append(f"logic [{LN-1}:0][{P-1}:0] {m} [{r.choice([f'0:{D-1}',f'{D-1}:0'])}];")
        elif kind=="struct": L.append(f"st {m} [{D}];")
        else: L.append(f"logic [{W-1}:0] {m} [0:{D-1}][0:1];")
        def el(x=None):
            x=x or addr(); return f"{m}[{x}]"+(f"[{r.choice(['s[2]','0','1','we[3]'])}]" if kind=="two" else "")
        def piece(k):
            "(lhs suffix, width) piece number k (disjoint pieces)"
            if kind=="struct": return [(".hi",P),(".lo",W-P)][k%2]
            if kind=="pack": return (f"[{k%LN}]",P)
            lo=(k%LN)*P; return r.choice([(f"[{lo+P-1}:{lo}]",P),(f"[{lo} +: {P}]",P)])
        mode=r.choice(["ffpieces","ffwhole","ffmix","latch","gen","bits","comb","perel","loop"]); lat=False
        arr=[f"{el()}" for _ in range(2)]
        rst=lambda body: r.choice([body,body,None])
        def ffproc(stm,reset=None):
            c=clk(); x=r.random()
            if reset and x<.35: L.append(f"always_ff @({c} or negedge rst_n) if (!rst_n) begin {reset} end else begin {stm} end")
            elif reset and x<.5: L.append(f"always_ff @({c}) if (rst) begin {reset} end else begin {stm} end")
            else: L.append(f"always @({c}) begin {stm} end")
        def rs(sfx=""): 
            z=f"{r.randrange(8)}"
            if kind=="two": return f"for (int i=0;i<{D};i++) for (int j=0;j<2;j++) {m}[i][j]{sfx} <= {z};"
            return f"for (int i=0;i<{D};i++) {m}[i]{sfx} <= {r.choice([z,'i'])};"
        if mode=="ffpieces" or mode=="gen":
            n=min(LN if kind!="struct" else 2,r.choice([2,3,4]))
            for k in range(n):
                sfx,w=piece(k); st=f"if ({en()}) {el()}{sfx} <= {val(w,arr)} >> {r.randrange(3)};"
                if r.random()<.3: st+=f" if ({en()}) {el()}{sfx} <= {val(w,arr)};"
                ffproc(st,rs(sfx) if r.random()<.5 else None)
        elif mode=="ffwhole":
            for k in range(r.choice([1,1,2])):
                st=f"if ({en()}) {el()} <= {val(W,arr)};"
                if r.random()<.5: sfx,w=piece(k); st+=f" if ({en()}) {el()}{sfx} <= {val(w,arr)};"
                ffproc(st,rs() if k==0 else None)
        elif mode=="ffmix":
            sfx,w=piece(0); st=f"for (int i=0;i<{D};i++) if (s[i%4] ^ we[1]) {m}[i]{'[0]' if kind=='two' else ''}{sfx} <= {val(w,arr)}; if ({en()}) {el()} <= {val(W,arr)};"
            ffproc(st,rs())
        elif mode=="latch":
            sty=r.randrange(3)
            if sty==0: L.append(f"always_latch if ({r.choice(['!clk','clk','we[0]','!clk && we[1]'])}) {el()} = d;")
            elif sty==1:
                L.append(f"logic [{D-1}:0] g{q}; always_latch if (!clk) for (int i=0;i<{D};i++) g{q}[i] = we[0] && a==i;")
                L.append(f"for (genvar i=0;i<{D};i++) begin : l{q} always_latch if (clk & g{q}[i]) {m}[i]{'[0]' if kind=='two' else ''} = d ^ i; "+(f"always_latch if (g{q}[i] & s[0]) {m}[i][1] = e;" if kind=='two' else "")+" end")
            else:
                for k in range(2): sfx,w=piece(k); L.append(f"always_latch if ({r.choice(['!clk','we[0]'])} && s[{k}]) {el()}{sfx} = {r.choice(['d','e'])};")
        elif mode=="bits":
            sub="[0]" if kind=="two" else ""
            if kind in("plain","two"): L.append(f"for (genvar i=0;i<{D};i++) for (genvar j=0;j<{W};j++) assign {m}[i]{sub}[j] = d[j] & e[(i+j)%{W}] ^ s[i%4];"+(f"for (genvar i=0;i<{D};i++) assign {m}[i][1] = {m}[i][0] + d;" if kind=="two" else ""))
            elif kind=="struct": L.append(f"for (genvar i=0;i<{D};i++) begin assign {m}[i].hi = d >> i; always_ff @(posedge clk) {m}[i].lo <= e + i; end")
            else: L.append(f"for (genvar i=0;i<{D};i++) for (genvar j=0;j<{LN};j++) if (j%2) always_ff @(posedge clk) {m}[i][j] <= d + j; else assign {m}[i][j] = e >> i;")
        elif mode=="comb":
            L.append(f"always_comb begin for (int i=0;i<{D};i++) {m}[i]{'[0]' if kind=='two' else ''} = d + i; "+(f"for (int i=0;i<{D};i++) {m}[i][1] = {m}[i][0] ^ e; " if kind=="two" else "")+f"{el('a')}{piece(r.randrange(4))[0]} = e; if (we[2]) {el('b')} = {el('c')} + 1; end")
        elif mode=="perel":
            for k in range(D):
                sub="[0]" if kind=="two" else ""
                L.append(r.choice([f"always_ff @({clk()}) if ({en()}) {m}[{k}]{sub} <= {val(W,[])};",f"assign {m}[{k}]{sub} = d + {k};",f"always_ff @({clk()} or negedge rst_n) if (!rst_n) {m}[{k}]{sub} <= {k}; else if (a=={k}) {m}[{k}]{sub} <= {val(W,[f'{m}[{k}]{sub}'])};",f"always_comb {m}[{k}]{sub} = {f'{m}[{k-1}]{sub} ^ e' if k else 'd'};",f"always_latch if ({r.choice(['clk','we[0]'])}) {m}[{k}]{sub} = d;"]))
                if kind=="two": L.append(f"assign {m}[{k}][1] = {m}[{k}][0] + 1;")
        else:
            sub="[0]" if kind=="two" else ""
            st=f"{m}[0]{sub} <= d; for (int i=1;i<{D};i++) begin if ({en()}) {m}[i]{sub} <= {m}[i-1]{sub}; if (a==i && s[0]) {m}[i]{sub}{piece(1)[0]} <= e; end"
            ffproc(st,rs())
        if r.random()<.25 and mode in("ffpieces","ffwhole","ffmix","loop"):
            L.append("initial "+(f"for (int i=0;i<{D};i++) for (int j=0;j<2;j++) {m}[i][j] = i*5+j;" if kind=="two" else f"for (int i=0;i<{D};i++) {m}[i] = i*5+1;"))
        for x in range(r.choice([1,2,2])):
            o=f"o{q}{x}"; outs.append(f"output logic [{W-1}:0] {o}"); y=el(); 
            L.append(r.choice([f"assign {o} = {y};",f"always_ff @(posedge clk) {o} <= {y};",f"always_comb begin {o} = 0; for (int i=0;i<{D};i++) {o} = {o} ^ {m}[i]{'[1]' if kind=='two' else ''}; end",f"always_comb begin {o} = '0; for (int i=0;i<{D};i++) if ({m}[i]{'[0]' if kind=='two' else ''}{piece(0)[0]} == s) begin {o} = i+1; break; end end",f"assign {o} = {y} + {el()};"]))
    return f"module {top}({ins}, {', '.join(outs)});\n  "+"\n  ".join(L)+"\nendmodule\n",ck
