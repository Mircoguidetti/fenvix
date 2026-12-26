"""signed and unsigned numbers of many widths together, in pieces of structs and vectors with more dimensions, on both sides: lists on the left, op= on pieces, streams, casts, nested ?:, functions with arguments of other widths and signs, results kept in registers wider or narrower"""
def make(name,r):
    P=lambda *x:r.choice(x); L=[]; O=[]; V={}   # name: (width, signed)
    def dec(n,w,s,kind="logic"): V[n]=(w,s); return f"{kind} {'signed ' if s else ''}[{w-1}:0] {n}"
    ports=[dec(n,w,s,"input") for n,w,s in (("a",P(4,8,9),r.random()<.6),("b",P(8,16,17),r.random()<.6),("c",P(31,32,33),r.random()<.5),("d",P(40,64,65,70),r.random()<.5))]; ports.append("input [2:0] i"); V["i"]=(3,False)
    A=[]   # things that may be assigned: text, width
    sw=[P(3,5,8,13,30) for _ in range(3)]; sg=[P("","signed ") for _ in range(3)]
    L.append("typedef struct packed {"+" ".join(f"logic {g}[{w-1}:0] f{k};" for k,(w,g) in enumerate(zip(sw,sg)))+"} st; st s, sr;"); 
    ew=P(3,5,8,9); eg=P("","signed "); L.append(f"typedef logic {eg}[{ew-1}:0] el; el [3:0] p; el [3:0] pr; logic signed [3:0][{ew-1}:0] ps;")
    fw=P(5,12,32,40); f1=P(7,16,33); L.append(f"function automatic logic {P('','signed ')}[{fw-1}:0] fn(input logic {P('','signed ')}[{f1-1}:0] x, input logic {P('','signed ')}[4:0] y); {P('return x + y;','fn = x >>> y[1:0]; if (y[4]) fn = -fn;','return y < 0 ? x : x * y;','return (x < y) ? -x : {x, y};')} endfunction")
    def e(d=0):
        z=r.random()
        if d>3 or z<.22: 
            n=P(*V); return n
        if z<.3: return P("s","sr","p","pr")+P(f".f{r.randrange(3)}",) if False else P(f"s.f{r.randrange(3)}",f"sr.f{r.randrange(3)}",f"p[{r.randrange(4)}]","pr[i[1:0]]",f"ps[{r.randrange(4)}]",f"pr[{r.randrange(4)}][{r.randrange(ew)}]","p[2:1]",f"sr.f0[{sw[0]-1}:1]")
        if z<.36: return P(f"{P(3,8,16,33)}'sd{r.randrange(1,4)}",f"{r.randrange(1,99)}","-1",f"{P(4,9,20)}'h{r.randrange(1,16):x}","'0")
        if z<.60: return f"({e(d+1)} {P('+','-','*','&','|','^','+','-')} {e(d+1)})"
        if z<.67: return f"({e(d+1)} {P('<','>','<=','>=','==','!=')} {e(d+1)})"
        if z<.75: return f"({e(d+1)} {P('>>>','>>','<<','<<<')} {P(r.randrange(1,9),'i','a[1:0]')})"
        if z<.82: return f"({e(d+1)} ? {e(d+1)} : {e(d+1)})"
        if z<.86: return P("~","-","~","!","^","&")+f"({e(d+1)})"
        if z<.90: return f"$signed({e(d+1)})" if r.random()<.6 else f"$unsigned({e(d+1)})"
        if z<.94: return f"{P(4,8,12,33,60)}'({e(d+1)})"
        if z<.97: return f"fn({e(d+1)}, {e(d+1)})"
        return f"{{{P('a','b','i')}, {P('c','a','sr.f1')}}}"
    L.append(f"always_comb begin s = '0; s.f{r.randrange(3)} = {e(1)}; {{s.f0, s.f2}} {P('=','^=','+=')} {e(1)}; if (i[0]) s.f1 {P('-=','+=','>>>=','*=')} {P('2','a','i')}; end".replace("{s.f0, s.f2} ^=","s.f2 ^=").replace("{s.f0, s.f2} +=","s.f0 +="))
    L.append(f"always_comb begin p = {{4{{{ew}'({P('a','b','c')})}}}}; p[i[1:0]] = {e(1)}; for (int k = 0; k < 4; k++) if (i[k % 3]) p[k] {P('+=','^=','=')} {P('a','b >>> k','el\'(k - 2)','p[3 - k]')}; ps = {P('p','{<<{p}}' if 0 else 'p ^ pr','(4*'+str(ew)+')\'(d)')}; end")
    L.append(f"always_ff @(posedge clk) begin sr.f0 <= {e(1)}; {{sr.f1, sr.f2}} <= {e(1)}; pr[i[1:0]] <= {e(1)}; if (i[2]) pr[{P('3:2','1:0','2:1')}] <= {e(1)}; end")
    for k in range(P(3,4,5)):
        w=P(1,8,16,33,64,71); s=r.random()<.4; L.append(f"{dec(f'r{k}',w,s,'logic')}; "+P(f"always_ff @(posedge clk) r{k} <= {e()};",f"always_comb r{k} = {e()};" if k==0 else f"always_ff @(posedge clk) if (i[0]) r{k} {P('<=','<=')} {e()};",f"assign r{k} = {e()};")); 
    body="\n".join(L); regs=[k for k in V if k[0]=="r"]
    # the wires made with assign may read only what comes before: names are added after the text is made, so there is no loop
    return f"//C clk=2\nmodule {name}(input clk, {', '.join(ports)}, output [70:0] y, output [{sum(sw)-1}:0] z, output [{4*ew-1}:0] w, v);\n{body}\nassign y = {' ^ '.join(f'71{chr(39)}({k})' for k in regs)}; assign z = s ^ sr; assign w = p ^ pr; assign v = ps;\nendmodule\n"
