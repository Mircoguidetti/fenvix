"""more units of an AI chip: two clocks, register files, bypasses, age matrices, structs through ports, one-hot selections, streaming"""
import random,sys,os,collections
def make(name,r):
    pre=[];body=[];outs=[];k=[0]
    sigs=[("a",16),("b",16),("c",64),("e",4),("v",1),("w",1)]
    def nm(): k[0]+=1; return f"x{k[0]}"
    def S(w):
        n,wn=r.choice(sigs)
        if wn==w: return n
        if wn>w: return r.choice([f"{n}[{r.randrange(wn-w+1)}+:{w}]",f"{n}[{wn-1}-:{w}]"])
        return r.choice([f"{w}'({n})",f"{w}'({{{(w+wn-1)//wn}{{{n}}}}})",f"{{{w-wn}'(a), {n}}}"])
    two=r.random()<.45; CK=["clk"]+(["ck2"] if two else [])
    def ck(): return r.choice(CK)
    def rs(c): return r.choice([(f"posedge {c}","rst"),(f"posedge {c} or posedge rst","rst"),(f"posedge {c} or negedge rn","!rn"),(f"negedge {c}","rst")] if r.random()<.5 else [(f"posedge {c}","rst"),(f"posedge {c} or negedge rn","!rn")])
    def ff(b,z,c=None): x,q=rs(c or ck()); return f"always_ff @({x}) if ({q}) begin {z} end else begin {b} end\n"
    def out(n,w): sigs.append((n,w)); outs.append((n,w))
    def bypass():
        n=nm();W=r.choice([8,16,40]);D=r.choice([4,8,16]);A=(D-1).bit_length();c=ck()
        body.append(f"logic [{W-1}:0] {n}m [{D}], {n}d, {n}, {n}q; logic {n}h, {n}w; logic [{A-1}:0] {n}a, {n}r; assign {n}w = {S(1)}; assign {n}a = {S(A)}; assign {n}r = {S(A)};\n"
         f"always_ff @(posedge {c}) begin {n}h <= {n}w && {n}a == {n}r; {n}d <= {S(W)}; {n}q <= {n}m[{n}r]; if ({n}w) {n}m[{n}a] <= {S(W)}; end assign {n} = {n}h ? {n}d : {n}q;\n"); out(n,W)
    def rf():
        n=nm();W=r.choice([4,9,32]);D=r.choice([3,4,5]);A=(D-1).bit_length()
        body.append(f"logic [{D-1}:0][{W-1}:0] {n}r; logic [{W-1}:0] {n}, {n}b; "+ff(f"for (int i=0;i<{D};i++) if ({S(1)} && {S(A)} == i) {n}r[i] <= {S(W)};",f"{n}r <= {r.choice([chr(39)+'0',chr(39)+'1','{'+str(D)+'{'+str(W)+chr(39)+'d5}}'])};")+
          f"always_comb begin {n} = '0; for (int i=0;i<{D};i++) {n} |= {{{W}{{{S(A)} == i}}}} & {n}r[i]; end assign {n}b = {n}r[{r.randrange(D)}];\n"); out(n,W); out(n+"b",W)
    def lrf():
        n=nm();W=r.choice([4,8]);D=r.choice([2,4]);A=max(1,(D-1).bit_length())
        body.append(f"logic [{W-1}:0] {n}l [{D}]; logic [{D-1}:0] {n}e; logic [{W-1}:0] {n}d, {n}; always_ff @(posedge clk) {n}d <= {S(W)}; for (genvar i=0;i<{D};i++) begin always_latch if (!clk) {n}e[i] = {S(1)} && {S(A)} == i; always_latch if (clk & {n}e[i]) {n}l[i] = {n}d; end assign {n} = {n}l[{S(A)}];\n"); out(n,W)
    def age():
        n=nm();N=r.choice([3,4]);
        body.append(f"logic [{N-1}:0][{N-1}:0] {n}o; logic [{N-1}:0] {n}q, {n}; assign {n}q = {S(N)};\n"+ff(f"for (int i=0;i<{N};i++) for (int j=0;j<{N};j++) if (i!=j) begin if ({n}[i]) {n}o[i][j] <= 1'b0; else if ({n}[j]) {n}o[i][j] <= 1'b1; end",f"for (int i=0;i<{N};i++) for (int j=0;j<{N};j++) {n}o[i][j] <= i < j;")+
          f"always_comb for (int i=0;i<{N};i++) begin {n}[i] = {n}q[i]; for (int j=0;j<{N};j++) if (j!=i && {n}q[j] && !{n}o[i][j]) {n}[i] = 1'b0; end\n"); out(n,N)
    def credit():
        n=nm();W=r.choice([3,4]);M=r.randrange(2,1<<W)
        body.append(f"logic [{W-1}:0] {n}; logic {n}k; assign {n}k = {n} != 0; "+ff(f"case ({{{S(1)}, {n}k & {S(1)}}}) 2'b10: if ({n} < {M}) {n} <= {n} + 1'b1; 2'b01: {n} <= {n} - 1'b1; default: ; endcase",f"{n} <= {W}'d{M};")); out(n,W); sigs.append((n+"k",1))
    def structs():
        n=nm();W=r.choice([5,8]);N=r.choice([2,3])
        pre.append(f"package p{name}{n}; typedef struct packed {{ logic v; struct packed {{ logic [2:0] op; logic signed [{W-1}:0] x; }} [1:0] l; }} q_t; function automatic q_t nx(q_t i, logic [2:0] o); nx = i; for (int k=0;k<2;k++) unique case (i.l[k].op) inside [0:1]: nx.l[k].x = i.l[k].x + 1; 3'b01?: nx.l[k].x = -i.l[k].x; 4, 6: nx.l[k].x = i.l[k].x >>> 1; default: nx.l[k].op = o; endcase endfunction endpackage\n"
         f"module {name}_{n} import p{name}{n}::*; (input logic clk, rst, input q_t [{N-1}:0] i, output q_t [{N-1}:0] o, output logic [{W+1}:0] s); always_ff @(posedge clk) foreach (o[k]) if (rst) o[k] <= '{{default:'0}}; else if (i[k].v) o[k] <= nx(i[k], 3'(k)); always_comb begin s = '0; foreach (o[k]) s += o[k].l[1].x; end endmodule\n")
        T=1+2*(3+W); body.append(f"logic [{N*T-1}:0] {n}; logic [{W+1}:0] {n}s; {name}_{n} u{n} (.clk({ck()}), .rst, .i({S(N*T)}), .o({n}), .s({n}s));\n"); out(n,N*T); out(n+"s",W+2)
    def cdc():
        c,d=(CK*2)[:2]; n=nm(); body.append(f"logic {n}t, {n}a, {n}b, {n}c; logic [7:0] {n}d, {n}; always_ff @(posedge {c} or negedge rn) if (!rn) {n}t <= 0; else if ({S(1)}) begin {n}t <= ~{n}t; {n}d <= {S(8)}; end always_ff @(posedge {d} or negedge rn) if (!rn) {{{n}c,{n}b,{n}a}} <= '0; else begin {{{n}c,{n}b,{n}a}} <= {{{n}b,{n}a,{n}t}}; if ({n}c ^ {n}b) {n} <= {n}d; end\n"); out(n,8)
    def rnd():
        n=nm();I=r.choice([16,24]);O=r.choice([8,10]);
        body.append(f"logic signed [{I-1}:0] {n}i; logic [2:0] {n}s; logic signed [{I}:0] {n}t; logic signed [{O-1}:0] {n}; assign {n}i = {S(I)}; assign {n}s = {S(3)};\n"
          f"always_comb begin {n}t = {n}i; if ({n}s != 0) begin {n}t = {n}t + ({I+1}'sd1 <<< ({n}s - 1)); {n}t = {n}t >>> {n}s; if (!{n}t[0] || |({n}i & (({I}'d1 << ({n}s-1)) - 1))) ; else if ({n}i[{n}s - 1]) {n}t[0] = 1'b0; end\n"
          f" {n} = {n}t[{I}:{O-1}] == '0 || &{n}t[{I}:{O-1}] ? {n}t[{O-1}:0] : {{{n}t[{I}], {{{O-1}{{~{n}t[{I}]}}}}}}; end\n"); out(n,O)
    def lfsr():
        n=nm();W=r.choice([7,16,31]);T=r.randrange(W-1); body.append(f"logic [{W-1}:0] {n}; "+ff(f"if ({S(1)}) {n} <= {{{n}[{W-2}:0], {n}[{W-1}] ^ {n}[{T}]}}; else if ({S(1)}) {n} <= {S(W)};",f"{n} <= {W}'h1;")); out(n,W)
    def pack():
        n=nm();B=r.choice([4,8]);body.append(f"logic [31:0] {n}, {n}f; assign {n} = {{<<{B}{{{S(32)}}}}}; always_comb begin {{<<{B}{{{n}f}}}} = {S(32)}; end\n"); out(n,32); out(n+"f",32)
    def buf_():
        n=nm();W=r.choice([12,70]);body.append(f"logic [{W-1}:0] {n}, {n}s; logic {n}v, {n}z, {n}r; assign {n}r = {S(1)}; "+ff(f"if (!{n}z) begin if ({n}r || !{n}v) begin {n}v <= {S(1)}; {n} <= {S(W)}; end else if ({S(1)}) begin {n}z <= 1'b1; {n}s <= {S(W)}; end end else if ({n}r) begin {n}z <= 1'b0; {n} <= {n}s; end",f"{n}v <= 0; {n}z <= 0; {n} <= '0; {n}s <= '0;")); out(n,W)
    def div():
        c=r.choice(["clk"]); n=nm(); body.append(f"logic [1:0] {n}c; always_ff @(posedge clk or negedge rn) if (!rn) {n}c <= 0; else {n}c <= {n}c + 1'b1; logic [7:0] {n}; always_ff @(posedge {n}c[{r.randrange(2)}] or negedge rn) if (!rn) {n} <= 0; else {n} <= {n} + {S(8)};\n".replace(f"posedge {n}c[0]",f"posedge {n}g").replace(f"posedge {n}c[1]",f"posedge {n}g")+f"wire {n}g = {n}c[1];\n"); out(n,8)
    def simd():
        n=nm();body.append(f"logic [31:0] {n}, {n}a, {n}b; assign {n}a = {S(32)}; assign {n}b = {S(32)}; always_comb unique case ({S(2)}) 0: {n} = {n}a + {n}b; 1: for (int i=0;i<2;i++) {n}[16*i+:16] = {n}a[16*i+:16] - {n}b[16*i+:16]; 2: for (int i=0;i<4;i++) begin automatic logic [8:0] t = {n}a[8*i+:8] + {n}b[8*i+:8]; {n}[8*i+:8] = t[8] ? 8'hff : t[7:0]; end 3: begin {n}[31:16] = $signed({n}a[31:16]) > $signed({n}b[31:16]) ? {n}a[31:16] : {n}b[31:16]; {n}[15:0] = {n}a[7:0] * {n}b[7:0]; end endcase\n"); out(n,32)
    us=[bypass,rf,lrf,age,credit,structs,structs,cdc,rnd,lfsr,pack,buf_,div,simd]
    for u in r.sample(us,r.choice([3,4,5])): u()
    ps=", ".join(f"output logic [{w-1}:0] o{n}" for n,w in outs)
    return "".join(pre)+f"module {name}(input logic clk, {'ck2, ' if two else ''}rst, v, w, input logic [15:0] a, b, input logic [63:0] c, input logic [3:0] e, {ps});\nlogic rn; assign rn = ~rst;\n"+"".join(body)+"".join(f"assign o{n} = {n};\n" for n,_ in outs)+"endmodule\n"
if __name__=="__main__":
    sys.path.insert(0,os.environ["FR"]); sys.path.insert(0,"/tmp/rev_g36_b/tools"); sys.setrecursionlimit(20000)
    import run,re
    from concurrent.futures import ThreadPoolExecutor
    mod=__import__(sys.argv[1]); c=collections.Counter(); why=collections.Counter()
    def job(s):
        f=f"/tmp/rev_g36_b/g/{sys.argv[1]}_{s}.sv"; open(f,"w").write(mod.make(f"{sys.argv[1]}_{s}",random.Random(s))); return run.one(f)
    with ThreadPoolExecutor(1) as p:
        for f,(o,t,s) in p.map(job,range(int(sys.argv[2]),int(sys.argv[3]))):
            c[o]+=1; keep=False; ks=([re.sub(r"\S*\d\S*","#",x)[:70] for x in t.split("NOTE ")[1:]] or ["-"]) if o=="same" else [re.sub(r"\S*\d\S*","#",t)[:80]]
            for k in ks:
                why[o,k]+=1; keep|=why[o,k]<3 and k!="-"
            if o not in("same","stop","no reference") or s>40 or keep: print(os.path.basename(f),"|",o,"|",t[:500],"|",round(s,1),flush=True)
            else: os.remove(f)
    print("COUNT",dict(c)); [print(n,k) for k,n in why.most_common(30)]
