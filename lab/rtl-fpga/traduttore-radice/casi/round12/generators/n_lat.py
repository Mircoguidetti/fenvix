def gen(name,r):
    W=r.choice([1,2,4]); n=r.choice([1,2,2,3]); L=[]
    en=lambda k:f"e{k}"
    body=[];wires=[]
    exprs=["a","b","a^b","d"]
    decl=f"logic [{W-1}:0] "+",".join(f"l{k}" for k in range(n))+"; wire "+",".join(f"e{k}" for k in range(n))+";"
    # bundle vectors
    nb=r.choice([1,2,3]); bw=n*(W+1)
    parts=[f"l{k}" for k in range(n)]+[f"e{k}" for k in range(n)]
    order=parts[:]; 
    B=[]
    for j in range(nb):
        o=parts[:]; r.shuffle(o)
        if r.random()<.3: o=o[:-1]
        w=sum(W if x[0]=="l" else 1 for x in o); pos={}; at=w
        for x in o:
            q=W if x[0]=="l" else 1; at-=q; pos[x]=(at,q)
        B.append((o,w,pos)); 
    copies=[]
    for j,(o,w,pos) in enumerate(B):
        m=r.choice(["assign","comb","part","sub"])
        if m=="assign": body.append(f"wire [{w-1}:0] s{j} = {{{','.join(o)}}};")
        elif m=="comb": body.append(f"logic [{w-1}:0] s{j}; always_comb s{j} = {{{','.join(o)}}};")
        elif m=="part": body.append(f"wire [{w-1}:0] s{j}; "+" ".join(f"assign s{j}[{pos[x][0]} +: {pos[x][1]}] = {x};" for x in o))
        else: body.append(f"wire [{w-1}:0] s{j}; pass #({w}) p{j}({{{','.join(o)}}}, s{j});")
    def rd(k,cur):
        """a read of l_k or e_k possibly through a bundle"""
        x=r.choice(["l","e"])+str(k); j=r.randrange(nb)
        if x in B[j][2] and r.random()<.7:
            p,q=B[j][2][x]; return f"s{j}[{p} +: {q}]"
        return x
    def data(k):
        base=r.choice([f"d[{W-1}:0]",f"q[{W-1}:0]",f"a ^ d[{W-1}:0]"])
        o=[i for i in range(n) if i<k]
        if o and r.random()<.7: base=f"({base} {r.choice(['^','&','|'])} {rd(r.choice(o),k)})"
        elif r.random()<.25: base=f"({base} ^ {{{W}{{e{k}}}}})" if r.random()<.5 else f"({base} ^ s{0}[{B[0][2].get(f'e{k}',(0,1))[0]}])"
        return base
    def enable(k):
        c=r.choice(["!clk","clk","a","!clk & a","clk & g","g","!clk | g","q[0] & a", "clk & q[0]"])
        o=[i for i in range(n) if i<k]
        if o and r.random()<.4: c=f"({c}) & ({rd(r.choice(o),k)} != 0)"
        return c
    for k in range(n):
        body.append(f"assign e{k} = {enable(k)};")
        gate=f"e{k}"
        j=r.randrange(nb)
        if f"e{k}" in B[j][2] and r.random()<.35: gate=f"s{j}[{B[j][2][f'e{k}'][0]}]"
        body.append(r.choice([f"always_latch if ({gate}) l{k} = {data(k)};",f"always @* if ({gate}) l{k} = {data(k)};",f"always_latch if ({gate}) l{k} <= {data(k)};"]))
    j=r.randrange(nb); use=r.choice([f"s{j}","{"+",".join(parts)+"}",f"s{j} ^ s{0}"])
    body.append(f"always_ff @({r.choice(['posedge','posedge','negedge'])} clk) q <= q ^ {use};")
    if r.random()<.3 : body.append("always_ff @(posedge e0) z <= z + 1;")
    else: body.append("assign z = 0;")
    r.shuffle(body)
    return (f"module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule\nmodule {name}(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);\n "
        +decl+"\n "+"\n ".join(body)+f"\n assign y = {{{','.join(f's{j}' for j in range(nb))}}};\nendmodule\n")
def make(name,r): return "//C " + "clk=2" + "\n" + gen(name,r)
