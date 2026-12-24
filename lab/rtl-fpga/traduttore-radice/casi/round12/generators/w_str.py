"""two or three processes that write parts of the same vector or table at positions with a steady part: {i,c}, i*K+c, {c,i,c}, sums that wrap; = or <=; same or other clocks; readers"""
def make(name, r):
    W=r.choice([16,32,32,40,64,72]); arr=r.random()<.25; two=r.random()<.3
    t=f"//C clk=2{',ck2='+r.choice(['2','4','6@1']) if two else ''}\nmodule {name}(input clk{', input ck2' if two else ''}, input [2:0] i, j, input [7:0] a, b, input we, output logic [{W-1}:0] y, output logic [7:0] z, z2);\n logic [{W-1}:0] g{' [2]' if arr else ''};\n"
    def pos():
        k=r.randrange(9); i=r.choice("ij"); s=r.choice([1,2,3])
        c=r.randrange(1<<s)
        if k==0: return f"{{{i}, {s}'d{c}}}"
        if k==1: return f"{i}*{r.choice([2,3,4,6,8])} + {r.randrange(8)}"
        if k==2: return f"{{{r.randrange(2)}'b1, {i}[1:0], {s}'d{c}}}" if r.random()<0 else f"{{1'd{r.randrange(2)}, {i}[1:0], {s}'d{c}}}"
        if k==3: return f"{{{i}, {s}'d{c}}} + {r.randrange(12)}"
        if k==4: return f"6'({{{i}, {s}'d{c}}} + {r.choice([4,60,62,8,12])})"
        if k==5: return f"({i} << {s}) | {c}"
        if k==6: return str(r.randrange(W-4))
        if k==7: return f"{{{i}, j[0], {s}'d{c}}}"
        return f"5'd{r.randrange(32)} - {{1'b0, {i}}}"
    op=r.choice(["=","<=","<="]); n=r.randint(2,3)
    for p in range(n):
        ck=r.choice(["clk","ck2"]) if two else "clk"; ss=[]
        for _ in range(r.randint(1,2)):
            w=r.choice([1,1,2,3,4]); el=f"[{r.choice(['i[0]','j[1]','0'])}]" if arr else ""
            x=f"g{el}[{pos()} +: {w}] {op} {r.choice(['a','b'])}[{r.randrange(4)}+:{w}];"
            if r.random()<.3: x=f"if ({r.choice(['we','a[0]','j[2]'])}) "+x
            if r.random()<.12: x=f"for (int k=0;k<2;k++) g{el}[{r.choice(['i','j'])}*4+k*{r.choice([1,2])}] {op} a[k];"
            ss.append(x)
        if r.random()<.2: ss.append(f"z2 <= g{'[0]' if arr else ''}[{pos()} +: 3];") if not any('z2' in l for l in t.split(chr(10))[2:]) else None
        t+=f" always @(posedge {ck}) begin {' '.join(ss)} end\n"
    t+=f" always @(posedge clk) z {'<='} g{'[1]' if arr else ''}[{r.randrange(4)}+:8];\n assign y = {'g[0] ^ g[1]' if arr else 'g'};\nendmodule\n"
    return t
