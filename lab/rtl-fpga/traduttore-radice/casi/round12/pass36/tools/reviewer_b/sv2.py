"""many forms of SystemVerilog at random, on small units with a typed random expression maker. sv2.py FIRST LAST [JOBS]"""
import random,sys,os,collections
def make(name,r):
    P=[];B=[];outs=[];N=[0]
    PK=f"pk_{name}"; EW=r.choice([2,3]); EN=r.sample(range(1<<EW),3 if EW==2 else 5)
    FW=r.choice([4,6,8]); GW=r.choice([3,5,8]); HW=r.choice([1,2])
    P.append(f"package {PK};\ntypedef enum logic [{EW-1}:0] {{{', '.join(f'E{i}={EW}\'d{v}' for i,v in enumerate(EN))}}} en;\n"
      f"typedef struct packed {{ logic [{FW-1}:0] f; logic signed [{GW-1}:0] g; logic [{HW-1}:0] h; en e; }} st;\ntypedef union packed {{ st s; logic [{FW+GW+HW+EW-1}:0] raw; logic [{FW+GW+HW+EW-1}:0][0:0] bits; }} un;\n"
      f"localparam int TB [4] = '{{{r.randrange(9)}, -{r.randrange(1,9)}, {r.randrange(300)}, 7}}; localparam st K = '{{f: {r.randrange(1<<FW)}, g: -1, h: '1, e: E1}};\n"
      f"function automatic logic [7:0] mix(input logic [7:0] x, input logic signed [7:0] y, output logic c); logic [8:0] t; t = x + y; c = t[8]; return t[7:0] ^ {{y[3:0], x[7:4]}}; endfunction\n"
      f"function automatic st mk(logic [{FW-1}:0] a, logic signed [{GW-1}:0] b); mk = K; mk.f = a; mk.g = b >>> 1; if (a[0]) mk.e = E2; endfunction\nendpackage\n")
    SW=FW+GW+HW+EW
    V=[("a",8,0),("b",8,1),("w",12,0),("sel",3,0),("up[2:6]",5,0),("le[1:4]",4,0),("ne[1:-2]",4,0),("s.f",FW,0),("s.g",GW,1),("s.h",HW,0),("s.e",EW,0),("s",SW,0),("u.raw",SW,0),("sa[1].f",FW,0),("sa[sel[0]].g",GW,1),("m2[1]",6,0),("m2[2][sel]" if r.random()<.1 else "m2[sel[0]][3:1]",3 if 1 else 1,0)]
    V=[v for v in V if v[0]!="m2[2][sel]"]
    def lit(w): return r.choice([f"{w}'d{r.randrange(1<<w)}",f"{w}'sd{r.randrange(1<<max(1,w-1))}",f"{w}'h{r.randrange(1<<w):x}"])
    def ex(d=0):
        if d>2 or r.random()<.25:
            v=r.choice(V); return r.choice([v[0]]*6+[lit(r.choice([3,8,12])),f"$signed({v[0]})",f"$unsigned({v[0]})"])
        e=lambda: ex(d+1); k=r.randrange(26)
        if k<9: return f"({e()} {r.choice(['+','-','*','&','|','^','~^'])} {e()})"
        if k<11: return f"({e()} {r.choice(['<<','>>','>>>','<<<'])} {r.choice(['sel','sel[1:0]','a[3:0]',str(r.randrange(9))])})"
        if k<13: return f"({e()} {r.choice(['<','<=','>','>=','==','!='])} {e()} ? {e()} : {e()})"
        if k==13: return f"{{{r.choice(V)[0]}, {r.choice(V)[0]}}}"
        if k==14: return f"{r.choice([5,9,16])}'({e()})"
        if k==15: return f"(-{e()})"
        if k==16: return f"({r.choice(['&','|','^','~^','!'])}{r.choice(V)[0]})"
        if k==17: return f"({r.choice(V)[0]} inside {{[{r.randrange(3)}:{r.randrange(4,7)}], {r.randrange(8)}, 3'd{r.randrange(8)}}})"
        if k==18: return f"({r.choice('ab')} {r.choice(['==?','!=?'])} 8'b{''.join(r.choice('01?') for _ in range(8))})"
        if k==19: return f"$countones({r.choice(V)[0]})"
        if k==20: return f"({e()} % {r.choice(['4\'d5','3','$signed(4\'sd3)','(b|1)'])})"
        if k==21: return f"signed'({r.choice(V)[0]})"
        if k==22: return f"{{<<{r.choice([1,2,4])}{{{r.choice(V)[0]}}}}}" if d>9 else f"TB[sel[1:0]]"
        if k==23: return f"{r.choice(['up','le','ne','w','a'])}[{r.choice(['2','1'])}]"
        if k==24: return f"w[{r.choice(['sel','sel+1'])} +: {r.choice([2,4])}]"
        return f"(~{e()})"
    def nm(w,s=0,decl="logic"): N[0]+=1; n=f"o{N[0]}"; outs.append((n,w,s)); return n
    W=lambda: r.choice([1,4,8,8,13,20,32,40,64,70])
    ck=r.choice(["posedge clk","posedge clk","posedge clk or posedge rst","posedge clk or negedge rn"]); cond="rst" if "rn" not in ck else "!rn"
    def u_as(): w=W();s=r.random()<.4; n=nm(w,s); B.append(f"assign {n} = {ex()};")
    def u_ff():
        w=W();s=r.random()<.4; n=nm(w,s); B.append(f"always_ff @({ck}) if ({cond}) {n} <= {r.choice(['0',chr(39)+'1',lit(4)])}; else {r.choice(['','if ('+ex()+') '])}{n} <= {r.choice([ex(),n+' + '+ex(),n+' - '+ex()])};")
    def u_comb():
        w=W(); n=nm(w); B.append(f"always_comb begin automatic int t = {ex()}; {n} = {ex()}; {r.choice(['if','unique0 if','priority if'])} ({ex()}) {n} {r.choice(['+=','^=','-=','|=','<<=','>>='])} {r.choice(['sel','a'])}; else if ({ex()}) begin t++; {n} = t; end else {n}[0] = ^t; end")
    def u_case():
        w=W(); n=nm(w); kw=r.choice(["case","unique case","casez","case"]); x=r.choice(["sel","s.e","{sel,s.h}","a[3:0]"]); 
        B.append(f"always_comb {kw} ({x}) " + (f"{PK}::E0, {PK}::E1: {n} = {ex()}; {PK}::E2: {n} = {ex()};" if x=="s.e" else f"1, 3: {n} = {ex()}; 2: {n} = {ex()};" if kw!="casez" else f"4'b1??0: {n} = {ex()}; 4'b??1?: {n} = {ex()};")+f" default: {n} = {ex()}; endcase")
    def u_struct():
        n=nm(SW); B.append(f"{PK}::st {n}q [3]; always_ff @(posedge clk) begin for (int i = 0, j = 2; i < 3; i++, j--) if (sel == i) {n}q[j] <= {r.choice([f'{PK}::mk({ex()}, {ex()})','s','sa[1]',PK+'::K'])}; else if (sel[2]) {n}q[i].{r.choice('fgh')} <= {ex()}; if (rst) {n}q[1] <= '{{default: '0, e: {PK}::E1}}; end assign {n} = {n}q[sel[1:0] % 3];")
    def u_fn():
        w=r.choice([8,8,12]); n=nm(w); m=nm(1); B.append(f"always_comb begin {n} = 0; {n} = {PK}::mix({ex()}, {ex()}, {m}); end")
    def u_task():
        w=r.choice([5,8,33]); n=nm(w); m=nm(w); B.append(f"task automatic t{n}(input logic signed [{w-1}:0] x, output logic [{w-1}:0] y, z); {{y, z}} = {{x, x}} >>> 3; if (x < 0) y = -x; endtask\nalways_comb t{n}({ex()}, {n}, {m});")
    def u_str():
        w=r.choice([8,12]); n=nm(w); x="a" if w==8 else "w"; B.append(f"assign {n} = {{{r.choice(['<<','<<2','<<3','<<4','>>'])}{{{x}}}}};")
    def u_inst():
        w=r.choice([3,6,8]); n=nm(4*w); m=f"{name}_{n}"; P.append(f"module {m} #(parameter int W = 2, parameter type T = logic [W-1:0], parameter logic signed [3:0] Q = -2)(input logic clk, input T i, input logic [W-1:0] k [2], output T o); T r; always_ff @(posedge clk) r <= i + k[1]; generate if (Q < 0) assign o = r ^ k[0]; else begin : g assign o = r - W'(Q); end endgenerate endmodule\n")
        B.append(f"{m} #(.W({w}), .Q({r.choice([-1,3,'4\'sb1000'])})) {n}u [3:0] (.clk, .i({4*w}'({ex()})), .k('{{{w}'({ex()}), {w}'(a)}}), .o({n}));")
    def u_nba():
        n=nm(8); m=nm(9); B.append(f"always_ff @(posedge clk) begin {{{n}[3:0], {m}, {n}[7:4]}} <= {ex()}; if (sel[1]) {n}[sel] <= {r.choice(V)[0]}[0]; end".replace("]"+"[0];","];") if 0 else f"always_ff @(posedge clk) begin {{{n}[3:0], {m}, {n}[7:4]}} <= {ex()}; if (sel[1]) {n}[sel] <= {ex()}; end")
    def u_loop():
        w=r.choice([7,16]); n=nm(w); B.append(f"always_comb begin int k; {n} = 0; k = 0; do begin if (k == {r.randrange(1,w)}) begin k += 2; continue; end {n}[k] = a[k % 8] ^ w[k % 12]; k++; end while (k < {w}); end")
    def u_enum():
        n=nm(EW); B.append(f"{PK}::en {n}s; always_ff @({ck}) if ({cond}) {n}s <= {PK}::E0; else case ({n}s) {PK}::E0: if ({ex()}) {n}s <= {PK}::E1; {PK}::E1: {n}s <= {r.choice([PK+'::E2',f'{PK}::en'+chr(39)+'(sel)'])}; default: {n}s <= a[0] ? {PK}::E0 : {n}s.next(); endcase assign {n} = {n}s;".replace(f": {n}s.next()",f": {PK}::E1"))
    def u_lat(): w=r.choice([4,8,40]); n=nm(w); B.append(f"always_latch if ({r.choice(['a[0]','sel[0] & !clk','!clk','&sel'])}) {n} = {ex()};")
    def u_mem():
        w=r.choice([4,9,36]);d=r.choice([3,5,8]); n=nm(w); B.append(f"logic [{w-1}:0] {n}m [{r.choice([f'0:{d-1}',f'{d-1}:0',f'1:{d}'])}]; always_ff @(posedge clk) begin if (a[1]) {n}m[{r.choice(['sel','a[4:2]'])}] <= {ex()}; end assign {n} = {n}m[{r.choice(['sel','w[2:0]'])}];")
    us=[u_as,u_as,u_ff,u_ff,u_comb,u_comb,u_case,u_struct,u_fn,u_task,u_str,u_inst,u_nba,u_loop,u_enum,u_lat,u_mem]
    for _ in range(r.choice([4,5,6,7])): r.choice(us)()
    # the outputs of others enter in what follows
    return "".join(P)+f"module {name} import {PK}::*; (input logic clk, rst, input logic [7:0] a, input logic signed [7:0] b, input logic [11:0] w, input logic [2:0] sel, input logic [2:6] up, input logic [1:4] le, input logic [1:-2] ne, input st s, input un u, input st [2:0] sa, input logic [1:0][5:0] m2, "+", ".join(f"output logic {'signed ' if s_ else ''}[{w_-1}:0] {n}" for n,w_,s_ in outs)+");\nlogic rn; assign rn = !rst;\n"+"\n".join(B)+"\nendmodule\n"
if __name__=="__main__":
    sys.path.insert(0,os.environ["FR"]); sys.path.insert(0,"/tmp/rev_g36_b/tools"); sys.setrecursionlimit(20000)
    import run,re
    from concurrent.futures import ThreadPoolExecutor
    J=int(sys.argv[3]) if len(sys.argv)>3 else 1; c=collections.Counter(); why=collections.Counter()
    def job(s):
        f=f"/tmp/rev_g36_b/g/sv{s}.sv"; open(f,"w").write(make(f"sv{s}",random.Random(s))); return run.one(f)
    with ThreadPoolExecutor(J) as p:
        for f,(o,t,s) in p.map(job,range(int(sys.argv[1]),int(sys.argv[2]))):
            c[o]+=1; k=re.sub(r"[\w.]*\d[\w.]*","#",t)[:80]; why[o,k]+=o in("stop","no reference")
            if o not in("same","stop","no reference") or s>40 or o in("stop","no reference") and why[o,k]<3: print(os.path.basename(f),"|",o,"|",t[:500],"|",round(s,1),flush=True)
            elif o=="same": os.remove(f)
    print("COUNT",dict(c)); [print(n,k) for k,n in why.most_common(15) if n]
