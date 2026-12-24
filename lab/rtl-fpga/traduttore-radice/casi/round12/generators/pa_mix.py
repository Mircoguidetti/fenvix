"""tables shared by processes that write at positions that change (lanes by row, by column, by sum), = or <=, two edges or a ripple clock, async reset, loops of every form, readers through wires, recursive functions"""
import random
def make(n, r):
    R=r.choice([2,4]); C=r.choice([2,4,4,8]); W=r.choice([1,2,4,8]); kind=r.choice(["pack","pack","pack","unp","unpw"])
    lr,lc=R.bit_length()-1,C.bit_length()-1
    decl={"pack":f"logic [{R-1}:0][{C-1}:0][{W-1}:0] m;","unp":f"logic [{C-1}:0][{W-1}:0] m [{R}];","unpw":f"logic [{W-1}:0] m [{R}][{C}];"}[kind]
    idx=["c","d","q[3:0]","w[3:0]"]
    ir=lambda: f"{r.choice(['c','d'])}[{lr-1}:0]"
    ic=lambda: r.choice([f"{x}[{lc-1}:0]" for x in ("c","d","q","w")]+[f"{lc}'(c+d)"])
    D=lambda: f"{W}'({r.choice(['a','b','a+b','q','w','~a','{8{e}}','a^q','b&{8{c[0]}}'])})"
    op=r.choice(["<=","<=","="]); body=[]; outs=[]
    def clk(): return r.choice(["posedge clk"]*5+["negedge clk"]*(r.random()<.4)+["posedge dv"]*(r.random()<.4))
    same=clk(); one=r.random()<.7
    way=r.choice(["row","row","col","split","all"])
    ev=lambda: same if one else clk()
    rst=r.random()<.3; ctl=lambda: (lambda e: f"@({e} or negedge rn)" if rst else f"@({e})")(ev())
    def stm(pr,pc):
        k=r.random(); t=f"m[{pr}][{pc}]"
        if k<.55: return f"{t} {op} {D()};"
        if k<.7 and W>1: return f"{t}[{r.randrange(W)}] {op} {r.choice(['e','a[0]','^b'])};"
        if k<.8: return f"{t} {op} {t} {r.choice('^+&|')} {D()};"
        return f"if ({r.choice(['e','a[1]','b[0]','q[0]'])}) {t} {op} {D()}; else {t} {op} {D()};"
    def proc(rowf,colf,rs):
        s=" ".join(stm(rowf(),colf()) for _ in range(r.randint(1,2))); g=r.choice(["e","1","a[g%8]","b[2]"])
        s=f"if ({g}) begin {s} end"
        return f"always {ctl()} "+(f"if (!rn) {rs} else {s}" if rst else s)
    if way=="row":
        zero=f"m[g] {op} '0;" if kind!="unpw" else f"for (int k=0;k<{C};k++) m[g][k] {op} '0;"
        body.append(f"for (genvar g=0; g<{R}; g++) begin : l\n    {proc(lambda:'g',ic,'begin '+zero+' end')}\n  end")
    elif way=="col":
        body.append(f"for (genvar g=0; g<{C}; g++) begin : l\n    {proc(ir,lambda:'g',f'begin for (int k=0;k<{R};k++) m[k][g] {op} 0; end')}\n  end")
    elif way=="split":
        for g in range(2):
            lo=f"m[{g}*{R//2}+c[0]%{max(R//2,1)}]" ; body.append(proc(lambda g=g: f"{g}*{R//2}+c%{R//2}",ic,f"begin for (int k=0;k<{R//2};k++) for (int j=0;j<{C};j++) m[{g}*{R//2}+k][j] {op} 0; end").replace("a[g%8]","a[3]"))
    else: body.append(proc(ir,ic,f"begin for (int k=0;k<{R};k++) for (int j=0;j<{C};j++) m[k][j] {op} 0; end").replace("a[g%8]","a[3]"))
    fn=r.random()<.35; fdecl=""
    if fn:
        src=r.choice(["m[k[%d:0]][0]"%(lr-1),"w^8'(k)","q+8'(k)"]); fdecl=f"function automatic logic [7:0] f(input int k); if (k==0) f = 8'({src}); else f = f(k-1) {r.choice('^+')} 8'({src}); endfunction\n"
    rd=lambda: r.choice([f"m[{ir()}][{ic()}]",f"m[{r.randrange(R)}][{r.randrange(C)}]","w","a"]+(["f(3)"]*3 if fn else []))
    body.append(f"always @({clk() if r.random()<.4 else same}) begin q <= {r.choice(['q ^ ','q + ',''])}8'({rd()}) + a; {r.choice(['','if (e) p <= p + 8*1 + q;',f'for (int i=0;i<{r.choice([3,8,8])};i++) p[i%8] <= p[(i+1)%8] ^ a[i%8];',f'p <= 8 * 1 ^ 8{chr(39)}({rd()});'])} end")
    body.append(r.choice([f"assign w = 8'(m[{r.randrange(R)}][{ic().replace('w[','a[')}]) ^ b;",f"always_comb begin w = b; for (int i=0;i<{C};i++) if (a[i]) w = w + 8'(m[{ir()}][i]); end",f"always_comb begin w = '0; for (int i=0;i<{R*C};i++) begin if (i == 8'(b)) break; w = w ^ 8'(m[i/{C}][i%{C}]); end end"]))
    o=" , ".join(f"m[{i}][{j}]" for i in range(R) for j in range(C)); r.shuffle(body)
    return f"//C clk=2{' rn' if rst else ''}\nmodule {n}(input clk, rn, e, input [7:0] a, b, input [3:0] c, d, output [{R*C*W-1}:0] o, output logic [7:0] q, p, w);\n  {decl} logic dv; always @(posedge clk) dv <= ~dv;\n  {fdecl}  "+"\n  ".join(body)+f"\n  assign o = {{{o}}};\nendmodule\n"
if __name__=="__main__":
    import sys; print(make("t",random.Random(int(sys.argv[1]))))
