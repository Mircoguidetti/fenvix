"""memories and arrays: several ports, same or different clocks, = and <=, byte and bit enables, fields of packed structs, two dimensions, resets in a loop, first contents, whole-array copies, addresses computed twice, reads as clock enable / clock / reset, latched memories, big and small sizes"""
import random
def make(r,top):
    n=r.randint; two=r.random()<.4; cl=["clk"]+["ck2"]*two; W=r.choice([1,4,8,8,12,16,32,33,64,70]); D=r.choice([2,3,4,4,5,8,8,16,64,300]); H=max(1,W//2)
    AB=max(1,(D-1).bit_length()); st=r.random()<.25 and W>=4; two_d=r.random()<.25 and not st; big=r.random()<.15 and not two_d
    if big: D=r.choice([1024,2048]); AB=(D-1).bit_length()
    B=[]; o=[]
    typ=f"typedef struct packed {{logic [{W-H-1}:0] h; logic [{H-1}:0] l;}} s_{top};\n" if st else ""
    decl=(f"s_{top}" if st else f"logic [{W-1}:0]")
    B.append(f" {decl} m[0:{D-1}]{'[0:2]' if two_d else ''};")
    def ad():
        a=r.choice(["a","b","c","ra","rb",f"(a+{n(1,3)})",f"(a^b)",f"{n(0,D-1)}","{a[0],b[0]}"]); return a
    ptr=lambda: f"[{ad()}]"+(f"[{r.choice(['b[1:0]' if AB>1 else 'b',str(n(0,2)),'ra[0]'])}]" if two_d else "")
    def da(w): return r.choice([f"{w}'(d)",f"{w}'(e)",f"{w}'(d+a)",f"{w}'(m{ptr()})",f"{w}'(q0)"])
    small=D<=16 and not big
    B.append(f" logic [{AB-1}:0] ra,rb; logic [{W-1}:0] q0; always_ff @(posedge {r.choice(cl)}) begin ra<=a; rb<=b+ra; end")
    if small and r.random()<.4:
        if two_d: B.append(f" initial for(int i=0;i<{D};i++) for(int j=0;j<3;j++) m[i][j]=i*7+j;")
        else: B.append(r.choice([f" initial for(int i=0;i<{D};i++) m[i]=i*37+5;",f" initial begin m[0]=1; m[{D-1}]='1; end"]))
    allops=r.choice(["<=","<=","<=","="]); wp=n(1,3)
    for p in range(wp):
        ck=r.choice(cl if r.random()<.6 else cl[:1]); e=r.choice(["posedge","posedge","posedge","negedge"]); op=allops if r.random()<.9 else "<="; s=""
        for _ in range(n(1,2)):
            t=ptr(); c=n(0,6)
            if st and c<4: s+=f" if(we[{n(0,2)}]) m{t}.{r.choice('hl')} {op} {da(H)};"
            elif c==0 and W>=8: s+=f" for(int i=0;i<{W//8};i++) if(we[i%3]) m{t}[i*8+:8] {op} d[(i*8)%8+:8];"
            elif c==1 and W>1: s+=f" if(we[{n(0,2)}]) m{t}[{H-1}:0] {op} {da(H)};"
            elif c==2 and W>1 and W&(W-1)==0: s+=f" m{t}[d[{W.bit_length()-2}:0]] {op} we[1];"
            elif c==3: s+=f" if(we[0]) m{t} {op} {da(W)}; else if(we[1]) m{ptr()} {op} {da(W)};"
            else: s+=f" if(we[{n(0,2)}]) m{t} {op} {da(W)};"
        if p==0 and r.random()<.35 and small:
            ar=r.random()<.4 and op=="<="
            clr=f"for(int i=0;i<{D};i++) "+("for(int j=0;j<3;j++) m[i][j]" if two_d else "m[i]")+f" {op} {r.choice(['0','i',repr(chr(39)+'0').strip(chr(34)+chr(39)) if False else '0'])};"
            B.append(f" always_ff @({e} {ck}{' or negedge rn' if ar else ''}) if(!rn) {clr} else begin{s} end")
        else: B.append(f" always @({e} {ck}) begin{s}{' q0 '+r.choice([op,'<='])+' m'+ptr()+';' if p==0 else ''} end"); 
        if p==0 and "q0 " not in B[-1]: B.append(f" always @(posedge clk) q0 <= m{ptr()};")
    c=n(0,7)
    if c==0: B.append(f" logic [3:0] n0; wire g=clk&lt; logic lt; always_latch if(!clk) lt=^m{ptr()}; always @(posedge g) n0<=n0+1; assign x0=n0;")
    elif c==1: B.append(f" logic [3:0] n0; wire k=m[{n(0,D-1)}]{'[1]' if two_d else ''}{'.l' if st else ''}[0]; always @(posedge k) n0<=n0+a+1; assign x0=n0;".replace("[0];","[0];") if W>1 else " assign x0=ra;")
    elif c==2 and small and not two_d: B.append(f" {decl} w[0:{D-1}]; always @({r.choice(['posedge','negedge'])} clk) if(we[2]) w<=m; assign x0=w[a][0:0];" if not st and W>1 else " assign x0=rb;")
    elif c==3 and small and W>1 and not two_d and not st: B.append(f" logic [3:0] acc; always_comb begin acc=0; for(int i=0;i<{D};i++) acc+=m[i][0]; end assign x0=acc;")
    else: B.append(f" assign x0=ra^rb;")
    rd=[f" assign y{k}=m{ptr()};" for k in range(2)]
    ports=[f"input {c}" for c in cl]+[f"input rn,input [{AB-1}:0] a,b,c,input [2:0] we,input [{max(W,8)-1}:0] d,e,output [3:0] x0,output [{W-1}:0] y0,y1,yq,output [{AB-1}:0] za"]
    # keep addresses in range is left to Verilator: past-the-end reads of arrays are 0 there
    return typ+f"module {top}({', '.join(ports)});\n"+"\n".join(B+rd)+"\n assign yq=q0; assign za=rb;\nendmodule\n",{"clk":(2,0),**({"ck2":r.choice([(2,0),(6,1),(4,0),(6,2)])} if two else {})}
