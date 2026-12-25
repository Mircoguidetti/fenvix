"""my generator 5: clocked processes that use = and <= together, with wires made of what they write, through instances, functions that read module variables, arrays, structs, loops; only one process writes each variable, and no other clocked process reads what is written with ="""
import random
def make(name, r):
    P=r.choice; W=P((1,3,4,8,16,33,65)); b=[]; sub=[]; o=[]
    for k in range(P((1,1,2))):
        x,y,z,q,w,u=(f"{c}{k}" for c in "xyzqwu"); kind=P(("vec","vec","arr","str","two"))
        X={"vec":[x],"arr":[f"{x}[0]",f"{x}[1]",f"{x}[a[0]]"],"str":[f"{x}.h",f"{x}.l",f"{x}.h"],"two":[f"{x}[0]",f"{x}[1]",f"{x}[e]"]}[kind]
        b.append({"vec":f"logic [{W-1}:0] {x};","arr":f"logic [{W-1}:0] {x} [0:1];","str":f"struct packed {{logic [{W-1}:0] h, l;}} {x};","two":f"logic [1:0][{W-1}:0] {x};"}[kind]+f" logic [{W-1}:0] {y}, {z}, {q}; wire [{W-1}:0] {w}, {u};")
        e=lambda: P(("a","b",*X,y,f"({P(X)} {P('+-^&|')} {P(('a','b',y))})",f"~{P(X)}"))
        n=r.randrange(5)
        if n==0: b.append(f"assign {w} = {e()};")
        elif n==1: sub.append(f"module {name}_s{k}(input [{W-1}:0] i, j, output [{W-1}:0] o); assign o = i {P('+-^')} (j {P('+^|')} {W}'d1); endmodule"); b.append(f"{name}_s{k} s{k}(.i({P(X)}), .j({P(('a',y))}), .o({w}));")
        elif n==2: b.append(f"function [{W-1}:0] g{k}(input [{W-1}:0] t); g{k} = t ^ {P(X)}; endfunction assign {w} = g{k}(a);")
        elif n==3: b.append(f"logic [{W-1}:0] c{k}; always_comb begin c{k} = {e()}; if (e) c{k} = c{k} + {P(X)}; end assign {w} = c{k};")
        else: b.append(f"assign {w}[0] = {P(X)}[{W-1}]; "+(f"assign {w}[{W-1}:1] = {P(X)}[{W-1}:1] ^ a[{W-1}:1];" if W>1 else ""))
        b.append(f"assign {u} = {P((w,f'{w} + 1',f'{w} ^ {y}'))};")
        rd=lambda: P((w,u,w,u,e(),f"({w} {P('+^&')} {e()})",f"({u} - {w})"))
        st=[]
        for _ in range(r.randrange(2,7)):
            c=r.randrange(10); L=P(X)
            if c<3: t=f"{L} = {rd()};"
            elif c==3: t=f"{y} = {rd()};"
            elif c<6: t=f"{q} {'<='} {rd()};"
            elif c==6: t=f"{z} <= {rd()};"
            elif c==7: t=f"for (int i=0;i<{P((2,3,W))};i++) begin {L} = {L} + {rd()}; {q}[i%{W}] <= {w}[0]; end"
            elif c==8: t=f"{L} = g{k}({rd()});" if n==2 else f"{L} = {L} >> 1;"
            else: t=f"case (a[0]) 0: {L} = {rd()}; default: {y} = {rd()}; endcase"
            if r.random()<.3: t=f"if ({P(('e','a[0]',f'{w}[0]',f'{u} == b'))}) begin {t} end"+(f" else {q} <= {rd()};" if r.random()<.4 else "")
            st.append(t)
        b.append(f"{P(('always_ff','always','always'))} @(posedge clk) begin {' '.join(st)} end"); o+=[z,q,w,u,y]
    return "\n".join(sub+[f"module {name}(input clk, e, input [{W-1}:0] a, b, "+", ".join(f"output [{W-1}:0] o{q}" for q in o)+");\n "+"\n ".join(b+[f"assign o{q} = {q};" for q in o])+"\nendmodule\n"])
