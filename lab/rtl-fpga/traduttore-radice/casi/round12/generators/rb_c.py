"""reader B, sixth pass: many processes, each with a part of the same vector, array or table, at fixed places or at places that change inside of the part; some read the parts of the others"""
def make(name, r):
    two=r.random()<.25; D=[]; B=[]; vs=[]; out=[]; ins="input [15:0] d, input [7:0] a, input [2:0] i, j, input e, f"
    def rd(w,own=None,d=1):
        k=r.random()
        if d and k<.4: return f"({rd(w,own,d-1)} {r.choice('^+&|-')} {rd(w,own,d-1)})"
        if d and k<.5: return f"({rd(1,own,0)} ? {rd(w,own,0)} : {rd(w,own,0)})"
        if k<.62 or not vs: n,wn=r.choice([("d",16),("a",8)] if w<=8 else [("d",16)]); return f"{n}[{r.randrange(wn-w+1)}+:{w}]"
        v=r.choice(vs) if own is None or r.random()<READ else None
        if v is None: n,wn=r.choice([("d",16),("a",8)] if w<=8 else [("d",16)]); return f"{n}[{r.randrange(wn-w+1)}+:{w}]"
        n,K,wn=v
        if w>wn: return f"{w}'({n}{'[0]' if K else ''})"
        if K: ix=r.choice([str(r.randrange(K)),f"i[{(K-1).bit_length()-1}:0]"]); return f"{n}[{ix}][{r.randrange(wn-w+1)}+:{w}]"
        return f"{n}[{r.randrange(wn-w+1)}+:{w}]" if r.random()<.8 or w>1 else f"{n}[{r.choice(['i','j'])}]"
    READ=r.choice([0,0,.15,.4]); cond=lambda: r.choice(["e","f","e&f","i[0]","a[7]","d[3:0]!=0","j<3"])
    def edge():
        k=r.random(); e="posedge clk" if k<.8 else "negedge clk"
        return e+(" iff "+r.choice(["e","f"]) if r.random()<IFF else "")
    IFF=r.choice([0,0,0,.3]); AR=r.random()<.3
    nv=r.choice([1,1,2])
    for q in range(nv):
        v=f"v{q}"; op=r.choice(["=","=","=","<="]); K=r.choice([0,0,0,2,4]); w=r.choice([8,8,16,12]) if not K else 8; D.append(f"logic [{w-1}:0] {v}{f' [{K}]' if K else ''};"); vs.append((v,K,w))
        P=r.choice([2,3,4]) if not K else r.choice([2,4]); 
        if K and r.random()<.5: cuts=[(k,0,8) for k in range(K)]; r.shuffle(cuts)
        else: c=sorted({0,w,*(r.randrange(1,w) for _ in range(P-1))}); cuts=[(None,x,y-x) for x,y in zip(c,c[1:])]
        sameck=edge() if r.random()<.85 else None
        for k,lo,n in cuts:
            el=f"{v}[{k}]" if k is not None else f"{v}[{r.choice(['i','j','i+1'])}{'' if K==8 else ''}]" if K else v
            if K and k is None: el=f"{v}[{r.choice(['i','j'])}[{(K-1).bit_length()-1}:0]]"
            def one():
                z=r.random()
                if z<.5: return f"{el}[{lo}+:{n}] {op} {rd(n,v)};"
                if z<.75: m=r.randrange(n); u=r.randrange(1,n-m+1); return f"{el}[{lo+m}+:{u}] {op} {rd(u,v)};"
                b=1 if n<4 else 2; return (f"{el}[{lo}+{b}'({r.choice(['i','j','a[4:3]','i^j'])})] {op} {rd(1,v)};" if n>=2 else f"{el}[{lo}] {op} {rd(1,v)};")
            def st(d=2):
                z=r.random()
                if d==0 or z<.45: return one()
                if z<.7: return f"if ({cond()}) {st(d-1)}"+(f" else {st(d-1)}" if r.random()<.5 else "")
                if z<.8: return f"case (i[1:0]) 0: {st(d-1)} 1,2: {st(d-1)} default: ; endcase"
                if z<.9 and op=="=" and n>1: return f"begin {el}[{lo}+:{n}] = {rd(n,v)}; {el}[{lo}+:{n}] = {el}[{lo}+:{n}] {r.choice('+^-')} {rd(n,v)}; end"
                return f"begin {st(d-1)} {st(d-1)} end"
            sens=sameck or edge()
            if AR and " iff" not in sens and k is None and not K: B.append(f"always @({sens} or negedge rn) if (!rn) {el}[{lo}+:{n}] {op} {r.randrange(1<<n)}; else {st()}")
            else: B.append(f"always @({sens}) {'begin '+st()+' '+st()+' end' if r.random()<.3 else st()}")
        if r.random()<.5: D.append(f"wire [7:0] w{q} = {rd(8)};"); vs.append((f"w{q}",0,8)); out.append((f"w{q}",8))
        out+= [(f"{v}[{k}]",8) for k in range(K)] if K else [(v,w)]
    for q in range(r.choice([0,1,1,2])):
        D.append(f"logic [7:0] q{q};"); B.append(f"always @({edge()}) {'if ('+cond()+') ' if r.random()<.5 else ''}q{q} <= {rd(8)};"); out.append((f"q{q}",8))
    if r.random()<.3: r.shuffle(B)
    p=", ".join(f"output [{w-1}:0] o{k}" for k,(_,w) in enumerate(out))
    return f"//C clk=2@0 rn\nmodule {name}(input clk, rn, {ins}, {p});\n"+"\n".join(D+B)+"\n"+"\n".join(f"assign o{k} = {n};" for k,(n,_) in enumerate(out))+"\nendmodule\n"
