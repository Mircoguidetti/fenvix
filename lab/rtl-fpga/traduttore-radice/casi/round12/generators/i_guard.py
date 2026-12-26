def module(name, r):
    s=r.random()<.35; W=r.choice([3,4,4,5,8,16]); T="signed " if s else ""
    N=r.choice([4,6,8,10,12,16,24]); 
    L=["module %s(input clk, input en, input %s[%d:0] i, input %s[%d:0] j, input [15:0] d, input [4:0] a, output logic [%d:0] v, output logic [15:0] q, output logic [%d:0] w);"%(name,T,W-1,T,W-1,2*N-1,N-1)]
    def num(): return r.choice([0,1,2,3,N//2,N-1,N,N+1,N-2,2*N-1])
    def lit(x): return r.choice([str(x), str(x), "%d'd%d"%(max(W,x.bit_length()+1),x)])
    def cmp(x):
        k=lit(num()); return r.choice([f"{x} < {k}",f"{x} < {k}",f"{x} <= {k}",f"{x} >= {k}",f"{x} > {k}",f"{x} == {k}",f"{k} > {x}",f"{x} != {k}",f"!({x} > {k})",f"!({x} < {k})",f"{x} inside {{[{lit(num())}:{k}]}}" if 0 else f"{x} < {k}"])
    def cond():
        x=r.choice(["i","i","i","j"]); c=[cmp(x) for _ in range(r.choice([1,1,2,2,3]))]
        if r.random()<.4: c.append(r.choice(["en","!en","d[0]","i < j","i == j","i + j < %d"%N, "i[0]","i[1:0] != 2"]))
        r.shuffle(c); return r.choice([" && "," && "," && "," || "]).join(c)
    def idx(): return r.choice(["i","i","i","i","j",f"i + {r.choice([1,2,N//2])}",f"i - {r.choice([1,2])}","i + j","i * 2","i[%d:0]"%(r.choice([1,2])),"i >> 1",f"{N} - i",f"i ^ 1","i % 4","{1'b0, i}"])
    def wr(t):
        k=idx(); o=r.choice(["<=","<="])
        if t=="v":
            b=r.choice([0,0,N]); return r.choice([f"v[{b} + {k}] {o} d[{r.randrange(8)}];",f"v[{k}] {o} d[3];",f"v[{b} + {k} +: 2] {o} d[5:4];",f"v[{k} -: 2] {o} d[5:4];"])
        if t=="w": return r.choice([f"w[{k}] {o} d[1];",f"w[{k}] {o} ~w[{k}];",f"w[{k} +: 3] {o} d[2:0];"])
        if t=="m": return r.choice([f"m[{k}] {o} d;",f"m[{k}][7:0] {o} d[7:0];",f"m[{k}][{r.choice(['j','d[3:0]','i'])}] {o} d[0];",f"m[{k}] {o} m[{k}] + 1;"])
        return r.choice([f"p[{r.randrange(2)}][{k}] {o} d[7:0];",f"p[en][{k}] {o} d[7:0];",f"p[{k}][{r.randrange(4)}] {o} d[7:0];"])
    L.append(f"logic [15:0] m [{N}]; logic [3:0][7:0] p [2];")
    def st(t):
        return r.choice([f"if ({cond()}) {wr(t)}",f"if ({cond()}) {wr(t)} else {wr(t)}",f"if ({cond()}) begin if ({cond()}) {wr(t)} else {wr(t)} end",f"if ({cmp('i')}) ; else {wr(t)}",
          f"case (i) {num()%(1<<W)}, {(num()+1)%(1<<W)}: {wr(t)} default: if ({cond()}) {wr(t)} endcase",f"begin logic {T}[{W-1}:0] k; k = i; if (k < {lit(num())}) k = k + {r.choice([1,2])}; if ({cmp('k')}) {r.choice([f'w[k] <= d[0];' if t=='w' else f'v[k] <= d[0];' if t=='v' else 'm[k] <= d;' if t=='m' else 'p[0][k] <= d[7:0];'])} end"])
    for t in r.sample(["v","w","m","p"],2):
        n=r.choice([1,1,2])
        for _ in range(n): L.append(f"always_ff @(posedge clk) {st(t)}")
    L.append(f"assign q = (a < {N} ? m[a] : 0) ^ p[a[0]][a[2:1]];" ); L.append("endmodule")
    return "\n".join(L)+"\n"


make = module
