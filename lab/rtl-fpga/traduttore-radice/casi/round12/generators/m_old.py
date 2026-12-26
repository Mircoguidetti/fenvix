"""Verilog of 2001 as in old chips: functions and tasks that are not `automatic`, with their own reg and integer, called more times and from more processes; results of 8, 16, 32 or 64 bits (no bits left over), tasks with outputs given to pieces, `always @(list)`, blocks with names and `disable`, parameters by position, integers shared by processes, `reg` with a first value, wires with a declaration that assigns, primitives"""
def make(name,r):
    P=lambda *x:r.choice(x); i=name; L=[]; D=[]; nf=P(2,3); W=lambda: P(8,16,32,8,16); F=[]; T=[]; pre=[]
    two=r.random()<.35; ck=["clk","ck"][:1+two]
    B=["a","b","c","r0","r1","w0"]; bw={"a":8,"b":16,"c":4,"r0":8,"r1":16,"w0":8}
    def e(d=0):
        z=r.random()
        if z<.35 or d>2: return P(*B)
        if z<.5: x=P(*B); k=r.randrange(bw[x]); return P(f"{x}[{k}]",f"{x}[{bw[x]-1}:{k}]" if k<bw[x]-1 else x)
        if z<.75: return f"({e(d+1)} {P('+','-','^','&','|')} {e(d+1)})"
        if z<.85 and F: f,n=P(*F); return f"{f}({', '.join(e(d+1) for _ in range(n))})"
        if z<.93: return f"({e(d+1)} {P('<','==','>',' >= ')} {e(d+1)} ? {e(d+1)} : {e(d+1)})"
        return f"{{{P(*B)}, {P(*B)}}}"
    for q in range(nf):
        w=W(); u=W(); k=r.randrange(6); f=f"fn{q}"
        body={0:f"begin for (i = 0; i < {w}; i = i + 1) {f}[i] = x[i % {u}] ^ y[{P('0','1','i % 4')}]; end",
              1:f"begin t = x; for (i = 0; i < {u}; i = i + 1) if (y[i % 4]) t = {{t[{u-2}:0], t[{u-1}] ^ {P('1\'b0','t[0]')}}}; {f} = t; end",
              2:f"begin : s{q} {f} = 0; for (i = {u-1}; i >= 0; i = i - 1) if (x[i]) begin {f} = i{P('',' + y')}; disable s{q}; end end",
              3:f"case (y[1:0]) 0: {f} = x; 1: {f} = ~x; 2: begin {f} = x; {f}[{P('0','3',f'{w-1}:{w//2}')}] = y; end default: {f} = {P('x + y','0','{x, y}')}; endcase",
              4:f"begin n = 0; for (i = 0; i < {u}; i = i + 1) n = n + x[i]; {f} = {P('n','n * y','(n > 3) ? x : n')}; end",
              5:f"begin {f}[{w//2-1}:0] = x; {f}[{w-1}:{w//2}] = {P('y','x >> 4','{y, y}')}; {P('',f'if (y[0]) {f} = {f} + 1;')} end"}[k]
        D.append(f"function {P('','signed ') if k!=2 else ''}[{w-1}:0] {f}; input {P('','signed ')}[{u-1}:0] x; input [3:0] y; {P('integer i; integer n;','integer i, n;')} reg [{u-1}:0] t; {body} endfunction"); F.append((f,2))
    for q in range(P(1,2)):
        w=P(4,8); D.append(f"task tk{q}; input [7:0] x; input m; output [{w-1}:0] o; {P('output','inout')} [7:0] p; integer k; begin o = {P('x','x >> 2','{x[3:0], x[7:4]}')}; if (m) begin o = o + 1; p = {P('x ^ 8\'h5a','{x, m}')}; end else p = {P('~x','x','0')}; for (k = 0; k < {w}; k = k + 2) o[k] = o[k] ^ m; end endtask"); T.append((f"tk{q}",w))
    sens=lambda b: "@*" if r.random()<.6 else "@("+" or ".join(sorted({x for x in B if __import__('re').search(r'\b'+x+r'\b',b)} or {'a'}))+")"
    L+= [f"reg [7:0] r0{P('',' = 8'+chr(39)+'h3c')}; reg [15:0] r1; wire [7:0] w0 = a ^ {P('8\'h0f','{c, c}','b[11:4]')}; integer k; reg [15:0] y; reg [7:0] s, v; reg [31:0] z; reg [7:0] m [0:15];"]
    c=lambda: P("posedge ","posedge ","negedge ")+P(*ck); rst=P(""," or negedge rn"," or posedge rs")
    rc={"":"if (!rn)"," or negedge rn":"if (!rn)"," or posedge rs":"if (rs)"}[rst]
    L.append(f"always @({c()}{rst}) {rc} r0 <= {P('0','8\'hff')}; else r0 <= {e()};"); L.append(f"always @({c()}) {P('','if (c[0]) ')}r1 <= {e()};")
    b=f"begin y = {e()}; if ({P(*B)}[1]) y = {e()}; else y[{P('3:0','15:8','7')}] = {e()}; end"; L.append(f"always {sens(b) if not F or 'fn' not in b else '@*'} {b}")
    t,w=P(*T); t2,w2=P(*T); L.append(f"always @({c()}) begin : pt reg [7:0] g; g = {P('a','r0')}; {t}({e()}, {P('c[1]','a[0]')}, {P(f's[{w-1}:0]','s' if w==8 else 's[3:0]')}, g); {'s[7:4] = g;' if w==4 else ''} v = g; if (c[2]) begin {t2}(v, c[3], {P('v['+str(w2-1)+':0]')}, s); end end")
    L.append(f"always @({c()}) begin if (c[3]) m[{P('c','r1[3:0]','w0[7:4]')}] <= {e()}; for (k = 0; k < 4; k = k + 1) z[8*k +: 8] <= m[{P('k','k + c[0]','{c[1:0], k[1:0]}')}] ^ {e(2)}; end")
    ga=P("and","or","xor","nand","nor"); 
    return f"//C clk=2{',ck='+P('4@1','6@1','4@0','10@3') if two else ''} rn rs\nmodule {name} (clk, {'ck, ' if two else ''}rn, rs, a, b, c, o, p, q);\ninput clk, {'ck, ' if two else ''}rn, rs; input [7:0] a; input [15:0] b; input [3:0] c; output [31:0] o; output [15:0] p; output q;\n"+"\n".join(D+L)+f"\n{ga} (q, a[0], r1[3], ^y); assign o = z ^ {{s, v, r0, 8'd0}} ^ {F[0][0]}(b, c); assign p = y ^ r1;\nendmodule\n"
