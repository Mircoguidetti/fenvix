"""latches and their enables as variables of their own, then put together in vectors and structs; the logic behind the latches reads the enable directly, through copies, through the vector, or through another vector with the same bits"""
def make(name,r):
    P=lambda *x:r.choice(x); two=r.random()<.5; ck=["clk","ck"][:1+two]; L=[]; nl=P(1,1,2,3); B=["en","f","a[0]","a[3]","b[1]","r0[1]","r1[2]","r2"]; ne=P(1,2,3)
    L.append("logic [3:0] r0, r1; logic r2;")
    src=lambda d=0: P(*B) if r.random()<.5 or d>1 else P(f"({src(d+1)} {P('&','|','^')} {src(d+1)})",f"!{src(d+1)}",P(*ck))
    es=[f"e{k}" for k in range(ne)]
    for e in es: L.append(f"wire {e} = {src()};")
    copies=list(es)
    for k in range(P(0,1,2)): x=P(*copies); L.append(f"wire c{k} = {P(x,x,'!'+x,f'{x} & {src()}')};"); copies.append(f"c{k}")
    wl=P(1,1,2,4); lats=[f"l{k}" for k in range(nl)]
    # vectors
    vecs=[]; bits=[*lats,*copies,"a[0]","en"]
    for k in range(P(1,2,2)):
        parts=[P(*lats),P(*copies)]+[P(*bits) for _ in range(P(0,1,2))]; r.shuffle(parts); W=sum(wl if x in lats else 1 for x in parts); form=P("concat","concat","bits","struct")
        if form=="concat": L.append(f"wire [{W-1}:0] v{k} = {{{', '.join(parts)}}};")
        elif form=="struct": L.append("struct packed {"+" ".join(f"logic {f'[{wl-1}:0]' if x in lats and wl>1 else ''} f{q};" for q,x in enumerate(parts))+f"}} v{k}; "+" ".join(f"assign v{k}.f{q} = {x};" for q,x in enumerate(parts)))
        else:
            L.append(f"wire [{W-1}:0] v{k};"); at=W
            for x in parts: n=wl if x in lats else 1; at-=n; L.append(f"assign v{k}[{at+n-1}:{at}] = {x};")
        vecs.append((f"v{k}",W,parts))
    back=r.random()<.5
    def closer(q):
        z=r.random()
        if z<.5 or not back: e=P(*copies)
        else:
            v,W,parts=P(*vecs); at=W; c=[]
            for x in parts:
                n=wl if x in lats else 1; at-=n
                if x not in lats: c.append(f"{v}[{at}]")
            e=P(*c)
        return P(e,e,f"({e} & {src()})",f"!{e}",f"({e} | {P(*ck)})")
    def data(q):
        z=r.random(); 
        if back and z<.35: v,W,parts=P(*vecs); return f"{wl}'({v} >> {r.randrange(W)})"
        if q and z<.6: return f"({lats[q-1]} ^ {wl}'({src()}))"
        return P(f"{wl}'(a)",f"{wl}'(b)",f"{wl}'(r0)",f"{wl}'({src()})",f"{wl}'({P(*copies)})")
    for q,l in enumerate(lats): g=closer(q); d=data(q); L.append(f"logic [{wl-1}:0] {l};" if wl>1 else f"logic {l};"); L.append(P(f"always_latch if ({g}) {l} = {d};",f"always @* if ({g}) {l} = {d};",f"always_latch if ({g}) {{{l}}} = {d};",f"always_latch begin if ({P('en','f')}) if ({g}) {l} = {d}; end"))
    decl=[x for x in L if x.startswith("logic")]; L=decl+[x for x in L if not x.startswith("logic")]
    rd=lambda: P(P(*vecs)[0],P(*vecs)[0],P(*lats),"a",f"({P(*vecs)[0]} >> 1)")
    c=lambda: P("posedge ","posedge ","negedge ")+P(*ck)
    L.append(f"always_ff @({c()}) r0 <= 4'({rd()});"); L.append(f"always_ff @({c()}) if ({src()}) r1 <= 4'({rd()}) + r1;"); L.append(f"always_ff @({c()}) r2 <= ^{P(*vecs)[0]};")
    x=P(*vecs); L.append(f"logic [3:0] r3; always_ff @(posedge {P(x[0]+'[0]',P(*copies))}) r3 <= {P('b','r0','r3 + 4\'d1')}; assign z = r3;" if r.random()<.25 else f"assign z = 4'({rd()});")
    L.append(f"assign y = 8'({vecs[0][0]}) ^ {{8'({vecs[-1][0]}) << 3}}; assign x = {{r2, r1, r0}};")
    per=f"clk=2,ck={P('4@1','6@1','4@0','2@0','10@3')}" if two else "clk=2"
    return f"//C {per}\nmodule {name}(input clk, {'input ck, ' if two else ''}input en, f, input [3:0] a, b, output [7:0] y, output [8:0] x, output [3:0] z);\n"+"\n".join(L)+"\nendmodule\n"
