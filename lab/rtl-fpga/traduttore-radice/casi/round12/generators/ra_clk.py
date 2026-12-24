"""registers and wires around clocks made inside: both edges, resets, `iff`, = and <= in the same process, wires read after their source has changed, a generate with a process for each lane"""
def make(n, r):
    sig=[]; L=[]; calm=r.random()<.8
    L.append("  logic dv, tg; logic [2:0] rc; logic [3:0] p [0:1]; logic [7:0] q; logic [3:0] a, b, c, m [0:3]; logic en;")
    e1=r.choice(["=","<="]); L.append(f"  always @(posedge clk) dv {e1} {r.choice(['~dv','dv ^ d[0]','~dv & ~rst'])};")
    L.append(f"  always @({r.choice(['posedge dv','negedge dv','posedge clk','negedge clk'])}) tg {r.choice(['=','<='])} {r.choice(['~tg','tg ^ d[1]'])};")
    if r.random()<.5: L.append("  always @(posedge clk) rc[0] <= ~rc[0]; always @(negedge rc[0]) rc[1] <= ~rc[1]; always @(negedge rc[1]) rc[2] <= ~rc[2];")
    else: L.append("  always @(posedge clk) rc <= rc + 1;")
    gate=r.choice(["always_latch if (!clk) en = d[2];","always @(posedge clk) en <= d[2];","always @(negedge clk) en <= d[2] ^ tg;","assign en = d[2];"]); L.append("  "+gate)
    clks=["clk","dv","tg","rc[0]","rc[1]","(dv ^ tg)","(clk & en)","(rc == 2)","m1","rst"]
    L.append(f"  wire m1 = {r.choice(['dv ^ tg','dv & ~tg','rc[1:0] == 1','en ? dv : tg','~clk','dv | rst'])};")
    def ev():
        x=r.choice(["posedge ","negedge ","posedge ","negedge "])+r.choice(clks); k=r.random()
        if k<.2: x+=" iff "+r.choice(["en","d[3]","tg","a[0]"])
        elif k<.4: x+=r.choice([" or posedge rst"," or negedge rst"," or posedge dv"," or negedge tg"])
        return x
    vs=["a","b","c","q[3:0]","q[7:4]","p[0]","p[1]"]; w=["w1","w2"]
    L.append("  wire [3:0] w1, w2;")
    def rd(): return r.choice(["d","d","a","b","c","q[5:2]","p[0]","p[1]","w1","w2","w1","m[d[1:0]]","{rc,dv}","4'(tg)","m[a[1:0]]"])
    def ex(k=0): return rd() if k>1 or r.random()<.4 else f"({ex(k+1)} {r.choice('^+&|-')} {ex(k+1)})"
    own=list(vs); r.shuffle(own); texts=[]
    while own:
        mine=[own.pop() for _ in range(min(len(own),r.randint(1,3)))]; ops={v:("<=" if calm else r.choice(["<=","<=","="])) for v in mine}; e=ev(); body=[]
        if len(mine)>1 and r.random()<.3: ops=dict.fromkeys(mine,("<=" if calm else r.choice(["=","<="])))
        if {"q[3:0]","q[7:4]"}<=set(mine): ops["q[3:0]"]=ops["q[7:4]"]
        if {"p[0]","p[1]"}<=set(mine): ops["p[0]"]=ops["p[1]"]
        for v in mine*r.randint(1,2):
            s=f"{v} {ops[v]} {ex()};"; k=r.random()
            if k<.25: s=f"if ({rd()}[0]) {s}" if False else f"if (^{ex(1)}) {s}"
            elif k<.35 and v in "abc": s=f"{v}[{r.choice(['d[1:0]','a[1:0]','2'])}] {ops[v]} ^{ex(1)};"
            body.append(s)
        if r.random()<.3 : body.append(f"m[{r.choice(['d[1:0]','a[1:0]','rc[1:0]','1'])}] <= {ex()};") if not any("m[" in t and "] <=" in t for t in texts) and not any(t.count("//M") for t in texts) else None
        body=[x for x in body if x]
        tag=" //M" if any(x.startswith("m[") for x in body) else ""
        b=" ".join(body)
        if " or posedge rst" in e and r.random()<.7: b=f"if (rst) begin {' '.join(f'{v} {ops[v]} {r.choice([0,0,5])};' for v in mine)} end else begin {b} end"
        texts.append(f"  always @({e}) begin {b} end{tag}")
    if not any("//M" in t for t in texts): texts.append(f"  always @({ev()}) m[d[3:2]] <= {ex()};")
    if r.random()<.3: texts.append(f"  logic [7:0] g; for (genvar i=0;i<2;i++) always @({ev()}) g[i*4 +: 4] <= {ex()} + 4'(i);")
    r.shuffle(texts); L+=texts
    L.append(f"  assign w1 = {r.choice(['a','b','p[0]','q[3:0]'])} {r.choice('^+&')} {r.choice(['d','c','q[7:4]','p[1]'])};"); L.append(f"  assign w2 = {r.choice(['a','w1','p[1]'])} {r.choice('^-|')} {r.choice(['m[c[1:0]]','4{tg}'.join(['{','}']),'b'])};")
    ck="clk=2"
    return f"//C clk=2{r.choice(['',' rst'])}\nmodule {n}(input clk, rst, input [3:0] d, output [63:0] o);\n"+"\n".join(L)+f"\n  assign o = {{{'g, ' if 'logic [7:0] g' in ' '.join(L) else ''}a, b, c, q, p[0], p[1], m[0], m[1], m[2], m[3], w1, w2, rc, dv, tg}};\nendmodule\n"
