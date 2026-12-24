# random designs around lanes of arrays, latches, half written variables
import random,sys,os
def gen(name,s):
    r=random.Random(s); W=r.choice([4,8,12]); N=r.choice([2,3,4]); L=W//2
    ck=lambda: r.choice(["posedge clk"]*4+["negedge clk","posedge clk or negedge rst_n","posedge clk or posedge rst"])
    out=[f"module {name}(input clk, input rst, input rst_n, input [{W-1}:0] a,b, input [1:0] c,d, input e,f, output [{W-1}:0] y0,y1,y2,y3, output reg [{W-1}:0] z);"]
    kinds=[]
    def rv(w):
        k=r.randrange(8)
        x=r.choice(['a','b','{a^b}','(a+b)','(a-b)','m0[c]','m1[d]','m0[0]','m1[1]','v0'])
        return f"{x}"
    for i in range(2):
        out.append(f" reg [{W-1}:0] m{i} [0:{N-1}];")
    out.append(f" reg [{W-1}:0] v0; integer i;")
    for i in range(2):
        kind=r.choice(["ff","ff","comb","latch","block"])
        parts=r.choice([[(0,W)],[(0,L),(L,W-L)],[(0,1),(1,W-1)],[(0,L),(L,W-L)]])
        own=r.random()<.5
        clk0=ck()
        for lo,w in parts:
            rng=f"[{lo+w-1}:{lo}]"
            src=lambda: r.choice(['a','b','a^b','a+b','a-b',f'm{1-i}[c]',f'm{1-i}[1]',f'm{i}[d]' if kind in('ff',) else 'b'])
            idx=lambda: r.choice(['c','d','0','1','c^d'])
            if kind in("ff","block"):
                op="<=" if kind=="ff" else "="
                c=clk0 if r.random()<.8 else ck()
                body=f"{'if (%s) '%r.choice(['e','f','e&f','c[0]']) if r.random()<.7 else ''}m{i}[{idx()}]{rng if r.random()<.95 else ''} {op} {src()};"
                if "rst_n" in c: body=f"if (!rst_n) for (i=0;i<{N};i=i+1) m{i}[i]{rng} {op} {r.choice([0,1])}; else begin {body} end"
                elif "rst" in c: body=f"if (rst) for (i=0;i<{N};i=i+1) m{i}[i]{rng} {op} {r.choice([0,1])}; else begin {body} end"
                out.append(f" always @({c}) begin {body} end")
            else:
                o=[]
                for k in range(N):
                    st=f"m{i}[{k}]{rng} = {r.choice(['a','b','a^b','a+b','v0'])};"
                    if kind=="latch" and r.random()<.8: st=f"if ({r.choice(['e','f','clk','e&clk'])}) "+st
                    if r.random()<.5 : out.append(f" always @* {st}")
                    else: o.append(st)
                if o: out.append(" always @* begin "+" ".join(o)+" end")
    vk=r.randrange(4)
    if vk==0: out.append(" always @(posedge clk) v0 <= a;")
    elif vk==1: out.append(" always @* v0 = a & {b};")
    elif vk==2: out.append(f" always @* if (e) v0[{L-1}:0] = a; always @* if (f) v0[{W-1}:{L}] = b;")
    else: out.append(" always @(posedge clk) if (e) v0 = b;")
    st=[]
    for _ in range(r.randrange(1,5)):
        s1=r.choice([f"z = {r.choice(['m0[c]','m1[d]','v0','a','z+1','z^b'])};",f"z[{r.randrange(W)}] = a[0];",f"z[{W-1}:{L}] = m1[c];"])
        if r.random()<.5: s1=f"if ({r.choice('ef')}) "+s1
        st.append(s1)
    out.append((" always @* begin z = b; " if r.random()<.5 else " always @(posedge clk) begin ")+" ".join(st)+" end")
    out.append(" assign y0=m0[c]; assign y1=m1[c]; assign y2=m0[0]^m1[N1]; assign y3=v0;".replace("N1",str(N-1)))
    out.append("endmodule")
    return "\n".join(out)+"\n"
