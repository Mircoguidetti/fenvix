"""a signal that starts a process, made of 5-8 wires that all have a value at the beginning: some of them Verilator keeps as variables, some not"""
def make(name, r):
    n=r.randint(5,8); L=[f" logic [3:0] q = 4'h{r.choice([15,15,7,11,5,9]):x}; always_ff @(posedge clk) q <= a[3:0];"]; W=[]
    for i in range(n):
        b=lambda: r.choice([f"q[{r.randrange(4)}]"]*3+W+[f"~a[{r.randrange(8)}]",f"a[{r.randrange(8)}]"])
        L.append(f" wire w{i} = "+r.choice([f"q[{r.randrange(4)}]",f"{b()} {r.choice('&|^')} {b()}",f"^(q + a[3:0]) | ({b()} & {b()})",f"|(q & ~a[3:0]) ^ ({b()} & {b()})"])+";"); W.append(f"w{i}")
    g=" & ".join(r.choice(["","~"])+w for w in W); k=r.randrange(3)
    if k==1: g=" ^ ".join(W)
    if k==2: g=f"({' & '.join(r.choice(['','~'])+w for w in W[:n//2])}) | ({' & '.join(r.choice(['','~'])+w for w in W[n//2:])})"
    L.append(f" wire g = {g};"); L.append(r.choice([" always_ff @(negedge g) o <= o + 1;"," always_ff @(posedge g) o <= o + 1;"," always_ff @(posedge clk or negedge g) if (!g) o <= o + 3; else o <= o + a;"]))
    s=r.sample(W,r.randint(2,n)); L.append(" assign p = {"+", ".join(f"{x} ^ a[{r.randrange(8)}], {x} & {r.choice(s)}" for x in s)+"};")
    return ("module t(input clk, input [7:0] a, output logic [7:0] o, output [15:0] p);\n"+"\n".join(L)+"\nendmodule\n").replace("module t(", f"module {name}(")
