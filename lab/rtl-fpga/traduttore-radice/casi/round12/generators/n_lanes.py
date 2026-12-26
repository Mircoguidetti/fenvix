def gen(name,r):
    N=r.choice([16,16,32,24]); cuts=sorted(r.sample(range(1,N),r.choice([1,2]))); regs=list(zip([0]+cuts,cuts+[N])); arr=r.random()<.35; W=r.choice([1,1,2,4]) if not arr else 8
    t="module "+name+"(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);\n"
    t+= f" logic [7:0] v [{N}];\n" if arr else f" logic [{N-1}:0][{W-1}:0] v;\n" if W>1 else f" logic [{N-1}:0] v;\n"
    def idx(lo,hi):
        """(expression, guard) within lo..hi-1"""
        k=r.randrange(1,9); x=r.choice(["i","a","s","ad[9:2]","a[7:0]","{c,n}","{n,c,n}","{n,n}","i + 1","a - "+str(k),"i + n","{2'b0,i}","{i,c}","i ^ 3","s + n","5'(a)","ad >> 2","{i[4],i}","{s[7],s}","i - n", "$unsigned(s)","c ? i : n","i & 5'h1e","i * 2"])
        if "s" in x and "$" not in x and "{" not in x and "[" not in x: y=r.choice([f"{x} >= {lo} && {x} < {hi}",f"{x} inside {{[{lo}:{hi-1}]}}",f"!({x} < {lo} || {x} >= {hi})"])
        else: y=r.choice([f"{x} >= {lo} && {x} < {hi}",f"{x} inside {{[{lo}:{hi-1}]}}",f"!({x} < {lo} || {x} >= {hi})",f"({x}) - {lo} < {hi-lo} && ({x}) >= {lo}",f"{x} > {lo-1} && {hi-1} >= {x}" if lo else f"{x} <= {hi-1}",f"({x} == {lo} || {x} == {hi-1})", f"(c ? {x} == {lo} : {x} == {hi-1})", f"(c || n[0]) && ({x} >= {lo} && {x} < {hi})"])
        return x,y
    sel=lambda e: f"v[{e}]"
    kind=r.choice(["ff","ff","comb","ffb","latch"])
    for lo,hi in regs:
        body=[]
        if kind in("comb",): body.append(f"for (int k = {lo}; k < {hi}; k++) v[k] = {'d + k' if arr else 'd[k%8]' if W==1 else 'd[3:0] >> (k%3)'};")
        for _ in range(r.choice([1,1,2,3])):
            x,g=idx(lo,hi); op="=" if kind in("comb","latch","ffb") else "<="
            val=r.choice(["d","~d","q","d ^ a[7:0]"]); 
            if kind=="latch": g=f"!clk && ({g})"; val=r.choice(["d","~d"])
            body.append(r.choice([f"if ({g}) v[{x}] {op} {val};",f"if (!({g})) ; else v[{x}] {op} {val};",f"if (a[{r.randrange(16)}]) begin if ({g}) v[{x}] {op} {val}; end"]))
        if r.random()<.2 and kind in("ff",): body.insert(0,f"for (int k = {lo}; k < {hi}; k++) if (rst) v[k] <= {r.randrange(4)};")
        r.shuffle(body) if kind!="comb" else None
        head={"ff":"always @(posedge clk)","ffb":"always @(posedge clk)","comb":"always_comb","latch":"always_latch"}[kind]
        t+=f" {head} begin {' '.join(body)} end\n"
    t+=f" always_comb begin y = 0; for (int k = 0; k < {N}; k++) y = {{y[28:0], y[31:29]}} ^ 32'(v[k]); end\n always @({'negedge' if kind in('ffb',) else 'posedge'} clk) q <= v[a % {N}];\nendmodule\n"
    return t
def make(name,r): return "//C " + "clk=2" + "\n" + gen(name,r)
