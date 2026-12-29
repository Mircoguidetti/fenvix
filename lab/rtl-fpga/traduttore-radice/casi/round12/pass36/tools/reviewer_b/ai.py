"""units of an AI chip, made at random and joined. ai.py FIRST LAST: writes and judges"""
import random,sys,os
def make(name,r):
    pre=[];body=[];sigs=[("a",16,0),("b",16,1),("c",32,0),("e",4,0),("v",1,0)];outs=[];k=[0]
    def nm(): k[0]+=1; return f"x{k[0]}"
    def S(w,sg=None):
        """expression of w bits"""
        n,wn,s=r.choice(sigs)
        if wn==w: return n
        if wn>w: return r.choice([f"{n}[{r.randrange(wn-w+1)}+:{w}]",f"{n}[{wn-1}-:{w}]",f"{w}'({n} >> e)"])
        return r.choice([f"{w}'({n})",f"{w}'($signed({n}))",f"{w}'({{{(w+wn-1)//wn}{{{n}}}}})"])
    rst=r.choice(["s","a","n"]); 
    def ff(body_,rs=""):
        if rst=="s": return f"always_ff @(posedge clk) if (rst) begin {rs} end else begin {body_} end\n"
        if rst=="a": return f"always_ff @(posedge clk or posedge rst) if (rst) begin {rs} end else begin {body_} end\n"
        return f"always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin {rs} end else begin {body_} end\n"
    def out(n,w,s=0): sigs.append((n,w,s)); outs.append((n,w))
    def mac():
        n=nm();N=r.choice([2,3,4]);W=r.choice([4,8]);A=2*W+r.randrange(0,5); sa,sb=r.choice([("signed","signed"),("","signed"),("","")])
        body.append(f"logic {sa} [{W-1}:0] {n}a [{N}]; logic {sb} [{W-1}:0] {n}w [{N}]; logic signed [{A-1}:0] {n}p [1:{N}]; logic signed [{A-1}:0] {n}0; assign {n}0 = {S(A)};\n"
          f"for (genvar i=0;i<{N};i++) begin : g{n} assign {n}a[i] = {S(W)} + {W}'(i); assign {n}w[i] = {S(W)} ^ {W}'(i*3); logic signed [{A-1}:0] h; if (i == 0) assign h = {n}0; else assign h = {n}p[i];\n"
          + ff(f"if ({S(1)}) {n}p[i+1] <= h + {'$signed({1\'b0,'+n+'a[i]})' if sa=='' and r.random()<.5 else n+'a[i]'} * {n}w[i];",f"{n}p[i+1] <= '0;")+"end\n")
        body.append(f"logic signed [{A-1}:0] {n}; assign {n} = {n}p[{N}];\n"); out(n,A,1)
    def sat():
        n=nm();I=r.choice([12,16,24,33]);O=r.choice([4,8,9]);sh=r.randrange(1,I-O)
        body.append(f"logic signed [{I-1}:0] {n}i; logic signed [{I}:0] {n}r; logic signed [{O-1}:0] {n}; assign {n}i = {S(I)};\n"
         f"localparam logic signed [{I}:0] {n}H = (1 <<< {O-1}) - 1, {n}L = -(1 <<< {O-1});\n"
         f"always_comb begin {n}r = ({n}i + $signed({I+1}'(1) << ({sh}-1))) >>> {sh}; "+r.choice([f"if ({n}i[{sh-1}:0] == {sh}'(1 << {sh-1})) {n}r[0] = 1'b0;",""])+
         f" if ({n}r > {n}H) {n} = {n}H[{O-1}:0]; else if ({n}r < {n}L) {n} = {n}L[{O-1}:0]; else {n} = {n}r[{O-1}:0]; end\n"); out(n,O,1)
    def lzc():
        n=nm();W=r.choice([7,8,11,16,24]);C=W.bit_length()
        f=r.choice([f"{n}c = {W}; for (int i=0;i<{W};i++) if ({n}m[i]) {n}c = {C}'({W-1}-i);", f"{n}c = 0; for (int i={W-1};i>=0;i--) begin if ({n}m[i]) break; {n}c++; end"])
        body.append(f"logic [{W-1}:0] {n}m, {n}; logic [{C-1}:0] {n}c; assign {n}m = {S(W)}; always_comb begin {f} end assign {n} = {n}m << {n}c;\n"); out(n,W); out(n+"c",C)
    def mem():
        n=nm();B=r.choice([1,2,4]);D=r.choice([4,6,8,16]);A=max(1,(D-1).bit_length()); W=8*B
        body.append(f"logic [{B-1}:0][7:0] {n}m [{D}]; logic [{W-1}:0] {n}; logic [{A-1}:0] {n}wa, {n}ra; assign {n}wa = {S(A)}; assign {n}ra = {S(A)}; logic [{B-1}:0] {n}be; assign {n}be = {S(B)};\n"
          f"always_ff @(posedge clk) begin if ({S(1)}) for (int i=0;i<{B};i++) if ({n}be[i]) {n}m[{n}wa][i] <= {S(8)}; {r.choice(['if (v) ',''])}{n} <= {n}m[{n}ra]; end\n"); out(n,W)
    def fifo():
        n=nm();D=r.choice([2,4,8]);A=(D-1).bit_length();W=r.choice([5,8,20])
        pre.append(f"module {name}_{n} #(parameter type T = logic [{W-1}:0], parameter int D = {D}, localparam int A = $clog2(D)) (input logic clk, rst, push, pop, input T d, output T q, output logic full, empty, output logic [A:0] cnt);\n"
          f"T m [D]; logic [A:0] w, r; assign cnt = w - r; assign full = cnt == D; assign empty = w == r; assign q = m[r[A-1:0]];\n"
          f"always_ff @(posedge clk) if (rst) begin w <= '0; r <= '0; end else begin if (push && !full) begin m[w[A-1:0]] <= d; w <= w + 1'b1; end if (pop && !empty) r <= r + 1'b1; end\nendmodule\n")
        body.append(f"logic [{W-1}:0] {n}; logic {n}f, {n}e; logic [{A}:0] {n}n; {name}_{n} u{n} (.clk, .rst, .push({S(1)}), .pop({S(1)}), .d({S(W)}), .q({n}), .full({n}f), .empty({n}e), .cnt({n}n));\n"); out(n,W); out(n+"n",A+1); sigs.append((n+"f",1,0)); sigs.append((n+"e",1,0))
    def arb():
        n=nm();N=r.choice([3,4,5,8]);P=(N-1).bit_length()
        body.append(f"logic [{N-1}:0] {n}r, {n}, {n}k, {n}h; assign {n}r = {S(N)}; assign {n}k = {n}r & ~{n}h; assign {n} = |{n}k ? {n}k & -{n}k : {n}r & (~{n}r + 1'b1);\n"+ff(f"if (|{n} && v) {n}h <= {n} | ({n} - 1'b1);",f"{n}h <= '0;")+
          f"logic [{P-1}:0] {n}i; always_comb begin {n}i = '0; unique case (1'b1) "+" ".join(f"{n}[{i}]: {n}i = {i};" for i in range(N))+f" default: ; endcase end\n"); out(n,N); out(n+"i",P)
    def xbar():
        n=nm();N=r.choice([2,3,4]);W=r.choice([4,8]);P=max(1,(N-1).bit_length())
        body.append(f"logic [{N-1}:0][{W-1}:0] {n}i, {n}q; logic [{N*W-1}:0] {n}; assign {n} = {n}q; logic [{N-1}:0][{P-1}:0] {n}s; assign {n}i = {S(N*W)}; assign {n}s = {S(N*P)};\nalways_comb for (int o=0;o<{N};o++) begin {n}q[o] = '0; for (int i=0;i<{N};i++) if ({n}s[o] == i) {n}q[o] |= {n}i[i]; end\n"); out(n,N*W)
    def pipe():
        n=nm();W=r.choice([3,8,13]);L=r.choice([2,3]);
        body.append(f"typedef struct packed {{ logic v; logic signed [{W-1}:0] d; logic [2:0] t; }} {n}_t; {n}_t {n}q [{L}]; logic {n}y; assign {n}y = {S(1)};\n"+ff(f"for (int i=0;i<{L};i++) if ({n}y || !{n}q[i].v) {n}q[i] <= i == 0 ? {n}_t'{{v: {S(1)}, d: {S(W)}, t: {S(3)}}} : {n}q[i-1];",f"for (int i=0;i<{L};i++) {n}q[i] <= '{{v: 1'b0, default: '0}};")+
          f"logic [{W+3}:0] {n}; assign {n} = {n}q[{L-1}];\n"); out(n,W+4)
    def gate():
        n=nm(); body.append(f"logic {n}l, {n}g; always_latch if (!clk) {n}l = {S(1)} | {S(1)}; assign {n}g = clk & {n}l; logic [7:0] {n}; always_ff @(posedge {n}g) {n} <= {n} + {S(8)};\n"); out(n,8)
    def crc():
        n=nm();W=r.choice([8,16]);P=r.randrange(1<<W)|1;D=r.choice([4,8])
        body.append(f"function automatic logic [{W-1}:0] {n}f(logic [{W-1}:0] s, logic [{D-1}:0] d); foreach (d[i]) s = {{s[{W-2}:0], 1'b0}} ^ ({{{W}{{s[{W-1}] ^ d[i]}}}} & {W}'d{P}); return s; endfunction\nlogic [{W-1}:0] {n}; "+ff(f"if (v) {n} <= {n}f({n}, {S(D)});",f"{n} <= '1;")); out(n,W)
    def fadd():
        n=nm();M=r.choice([4,7,10]);E=r.choice([4,5]); w=1+E+M
        body.append(f"""logic [{w-1}:0] {n}a, {n}b, {n}, {n}h, {n}o; assign {n}a = {S(w)}; assign {n}b = {S(w)};
logic [{E-1}:0] {n}d; logic [{M+3}:0] {n}mh, {n}ml; logic [{M+4}:0] {n}s; logic [{E}:0] {n}x; logic [4:0] {n}z;
always_comb begin if ({n}a[{w-2}:0] >= {n}b[{w-2}:0]) begin {n}h = {n}a; {n}o = {n}b; end else begin {n}h = {n}b; {n}o = {n}a; end
 {n}d = {n}h[{w-2}:{M}] - {n}o[{w-2}:{M}]; {n}mh = {{|{n}h[{w-2}:{M}], {n}h[{M-1}:0], 3'b0}}; {n}ml = {{|{n}o[{w-2}:{M}], {n}o[{M-1}:0], 3'b0}}; {n}ml = ({n}ml >> {n}d) | {M+4}'(|({n}ml & ~({{{M+4}{{1'b1}}}} << {n}d)));
 {n}s = {n}h[{w-1}] ^ {n}o[{w-1}] ? {n}mh - {n}ml : {n}mh + {n}ml; {n}z = 0; for (int i=0;i<={M+4};i++) if ({n}s[i]) {n}z = 5'({M+4}-i);
 {n}x = {n}h[{w-2}:{M}] + 1'b1 - {n}z; {n}s <<= {n}z; {n} = {n}s == 0 ? '0 : {{{n}h[{w-1}], {n}x[{E-1}:0], {n}s[{M+3}:4]}} + {w}'({n}s[3] & (|{n}s[2:0] | {n}s[4])); end
"""); out(n,w)
    def bank():
        n=nm();D=r.choice([4,8]);W=r.choice([8,12]);A=(D-1).bit_length()
        body.append(f"logic [{W-1}:0] {n}m [2][{D}]; logic {n}k; logic [{A-1}:0] {n}p; logic [{W-1}:0] {n};\n"+ff(f"if (v) begin {n}p <= {n}p + 1'b1; if (&{n}p) {n}k <= ~{n}k; end",f"{n}p <= '0; {n}k <= 1'b0;")+f"always_ff @(posedge clk) begin if (v) {n}m[{n}k][{n}p] <= {S(W)}; {n} <= {n}m[!{n}k][{S(A)}]; end\n"); out(n,W)
    def tree():
        n=nm();N=r.choice([4,8]);W=r.choice([3,4,8]);O=W+3
        body.append(f"logic signed [{O-1}:0] {n}t [1:{2*N-1}]; logic signed [{W-1}:0] {n}l [{N}]; for (genvar i=0;i<{N};i++) begin assign {n}l[i] = {S(W)} - {W}'(i); assign {n}t[{N}+i] = {n}l[i]; end for (genvar i=1;i<{N};i++) assign {n}t[i] = {n}t[2*i] {r.choice('+-')} {n}t[2*i+1]; logic signed [{O-1}:0] {n}; assign {n} = {n}t[1];\n"); out(n,O,1)
    def relu():
        n=nm();W=r.choice([8,16]);body.append(f"logic signed [{W-1}:0] {n}i; logic [{W-1}:0] {n}; assign {n}i = {S(W)}; always_comb casez ({{e, {n}i[{W-1}]}}) 5'b1???1: {n} = {n}i >>> 3; 5'b????1: {n} = '0; 5'b01??0: {n} = {n}i > {W//2*4} ? {W//2*4} : {n}i; default: {n} = {n}i; endcase\n"); out(n,W)
    def iface():
        n=nm();W=r.choice([8,17]);N=r.choice([2,3]);
        pre.append(f"interface {name}_{n}i #(parameter W={W}) (input logic clk); logic v, r; logic [W-1:0] d; modport m (output v, d, input r); modport s (input v, d, output r); function automatic logic fire(); return v & r; endfunction endinterface\n"
          f"module {name}_{n}s #(parameter K=1) (input logic clk, rst, {name}_{n}i.s i, {name}_{n}i.m o); logic f; logic [{W-1}:0] q; assign i.r = !f || o.r; assign o.v = f; assign o.d = q + K; always_ff @(posedge clk) if (rst) f <= 0; else if (i.r) begin f <= i.v; q <= i.d; end endmodule\n")
        body.append(f"{name}_{n}i #({W}) {n}c [{N+1}] (clk); assign {n}c[0].v = {S(1)}; assign {n}c[0].d = {S(W)}; assign {n}c[{N}].r = {S(1)}; for (genvar i=0;i<{N};i++) {name}_{n}s #(i+1) s(.clk, .rst, .i({n}c[i]), .o({n}c[i+1])); logic [{W-1}:0] {n}; assign {n} = {n}c[{N}].d; logic {n}v; assign {n}v = {n}c[{N}].v;\n"); out(n,W); out(n+"v",1)
    def wide():
        n=nm();W=r.choice([96,130,256]);body.append(f"logic [{W-1}:0] {n}w; logic [15:0] {n}; "+ff(f"if (v) {n}w <= {{{n}w[{W-17}:0], {S(16)}}} ; else if ({S(1)}) {n}w[{S(3)}*16+:16] <= {S(16)}; else {n}w <= {n}w {r.choice(['+','-','^'])} {W}'({S(16)});",f"{n}w <= '0;")+f"assign {n} = {n}w[{S(4)}*{W//32}+:16] ^ {n}w[{W-1}-:16];\n"); out(n,16)
    units=[mac,mac,sat,lzc,mem,fifo,arb,xbar,pipe,gate,crc,fadd,bank,tree,relu,iface,wide]
    for u in r.sample(units,r.choice([3,4,5])): u()
    ps=", ".join(f"output logic [{w-1}:0] o{n}" for n,w in outs)
    return "".join(pre)+f"module {name}(input logic clk, rst, v, input logic [15:0] a, input logic signed [15:0] b, input logic [31:0] c, input logic [3:0] e, {ps});\nlogic rst_n; assign rst_n = ~rst;\n"+"".join(body)+"".join(f"assign o{n} = {n};\n" for n,_ in outs)+"endmodule\n"
if __name__=="__main__":
    sys.path.insert(0,os.environ["FR"]); sys.path.insert(0,"/tmp/rev_g36_b/tools"); sys.setrecursionlimit(20000)
    import run
    from concurrent.futures import ThreadPoolExecutor
    J=int(sys.argv[3]) if len(sys.argv)>3 else 1; import collections; c=collections.Counter()
    def job(s):
        f=f"/tmp/rev_g36_b/g/ai{s}.sv"; open(f,"w").write(make(f"ai{s}",random.Random(s))); return run.one(f)
    with ThreadPoolExecutor(J) as p:
        for f,(o,t,s) in p.map(job,range(int(sys.argv[1]),int(sys.argv[2]))):
            c[o]+=1; 
            if o!="same" or "NOTE" in t or "NOT " in t or s>40: print(os.path.basename(f),"|",o,"|",t[:450],"|",round(s,1),flush=True)
            else: os.remove(f)
    print("COUNT",dict(c))
