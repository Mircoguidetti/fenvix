"""small systems made of cells as designers write them (clock gates, dividers, synchronisers, FIFOs, register files, latches, resets of both polarities, handshakes, memories with byte enables), wired at random across the clock domains"""
import random
CELLS=r'''
module cg#(parameter T=0)(input clk,input en,input te,output gclk); logic l; generate if(T==0) begin always_latch if(!clk) l=en|te; assign gclk=clk&l; end else if(T==1) begin always @(clk or en or te) if(~clk) l<=en|te; assign gclk=l&clk; end else begin always_latch if(clk) l=~(en|te); assign gclk=clk|l; end endgenerate endmodule
module sync#(parameter N=2,parameter V=0)(input clk,input rst_n,input d,output q); logic [N-1:0] s; always_ff @(posedge clk or negedge rst_n) if(!rst_n) s<={N{V[0]}}; else s<={s[N-2:0],d}; assign q=s[N-1]; endmodule
module rsync(input clk,input arst_n,output rst_n); logic [1:0] s; always_ff @(posedge clk or negedge arst_n) if(!arst_n) s<=2'b0; else s<={s[0],1'b1}; assign rst_n=s[1]; endmodule
module divc#(parameter N=2)(input clk,input rst_n,output logic o); logic [N-1:0] c; always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin c<=0; o<=0; end else if(c==N-1) begin c<=0; o<=~o; end else c<=c+1; endmodule
module divb(input clk,input rst_n,output reg o); always @(posedge clk or negedge rst_n) if(!rst_n) o=1'b0; else o=~o; endmodule
module cmux(input a,input b,input s,input rst_n,output o); reg a1,a2,b1,b2; always @(posedge a or negedge rst_n) if(!rst_n) a1<=0; else a1<=~s&~b2; always @(negedge a or negedge rst_n) if(!rst_n) a2<=0; else a2<=a1; always @(posedge b or negedge rst_n) if(!rst_n) b1<=0; else b1<=s&~a2; always @(negedge b or negedge rst_n) if(!rst_n) b2<=0; else b2<=b1; assign o=(a&a2)|(b&b2); endmodule
module afifo#(parameter W=8,A=2)(input wc,input wr_n,input w,input [W-1:0] d,output reg f,input rc,input rr_n,input r,output [W-1:0] q,output reg e); reg [W-1:0] m[0:(1<<A)-1]; reg [A:0] wb,wg,rb,rg,w1,w2,r1,r2; wire [A:0] wbn=wb+(w&~f), wgn=(wbn>>1)^wbn, rbn=rb+(r&~e), rgn=(rbn>>1)^rbn;
 always @(posedge wc) if(w&&!f) m[wb[A-1:0]]<=d; assign q=m[rb[A-1:0]]; always @(posedge wc or negedge wr_n) if(!wr_n) {wb,wg}<=0; else {wb,wg}<={wbn,wgn}; always @(posedge rc or negedge rr_n) if(!rr_n) {rb,rg}<=0; else {rb,rg}<={rbn,rgn};
 always @(posedge wc or negedge wr_n) if(!wr_n) {r2,r1}<=0; else {r2,r1}<={r1,rg}; always @(posedge rc or negedge rr_n) if(!rr_n) {w2,w1}<=0; else {w2,w1}<={w1,wg};
 always @(posedge wc or negedge wr_n) if(!wr_n) f<=0; else f<=(wgn=={~r2[A:A-1],r2[A-2:0]}); always @(posedge rc or negedge rr_n) if(!rr_n) e<=1; else e<=(rgn==w2); endmodule
module bram#(parameter W=16,A=3,M=0)(input ca,input cb,input [W/8-1:0] we,input en,input [A-1:0] aa,ab,input [W-1:0] d,output reg [W-1:0] qa,qb); reg [W-1:0] m[0:(1<<A)-1]; integer i; always @(posedge ca) if(en) begin for(i=0;i<W/8;i=i+1) if(we[i]) m[aa][8*i+:8]<=d[8*i+:8]; if(M==0) qa<=m[aa]; else if(~|we) qa<=m[aa]; end always @(posedge cb) qb<=m[ab]; endmodule
module rfl#(parameter W=8,A=2)(input clk,input we,input [A-1:0] wa,ra,input [W-1:0] d,output [W-1:0] q); reg [W-1:0] m[0:(1<<A)-1]; reg [W-1:0] dl; reg [(1<<A)-1:0] en; always_latch if(clk) dl=d; genvar i; generate for(i=0;i<(1<<A);i=i+1) begin:g always_latch if(clk) en[i]=we&&wa==i; always_latch if(en[i]&~clk) m[i]=dl; end endgenerate assign q=m[ra]; endmodule
module hs#(parameter W=8)(input ca,input cb,input ra_n,input rb_n,input go,input [W-1:0] d,output reg [W-1:0] q,output bsy,output v); reg t; reg [W-1:0] h; wire s,k; reg s1; sync sb(cb,rb_n,t,s); sync sa(ca,ra_n,s,k); assign bsy=t^k; assign v=s^s1; always @(posedge ca or negedge ra_n) if(!ra_n) begin t<=0; h<=0; end else if(go&~bsy) begin t<=~t; h<=d; end always @(posedge cb or negedge rb_n) if(!rb_n) begin s1<=0; q<=0; end else begin s1<=s; if(v) q<=h; end endmodule
module lfsr#(parameter W=8)(input clk,input rst,input en,output reg [W-1:0] q); always @(posedge clk or posedge rst) if(rst) q<=1; else if(en) q<={q[W-2:0],q[W-1]^q[W/2]}; endmodule
module cnt#(parameter W=8)(input clk,input rst,input ld,input up,input [W-1:0] d,output reg [W-1:0] q,output tc); assign tc=up?&q:~|q; always @(posedge clk) if(rst) q<=0; else if(ld) q<=d; else if(up) q<=q+1'b1; else q<=q-1'b1; endmodule
module fsm(input clk,input rst_n,input a,b,c,output reg [1:0] o,output reg p); localparam S0=0,S1=1,S2=2,S3=3; reg [1:0] s,n; always @(posedge clk or negedge rst_n) if(!rst_n) s<=S0; else s<=n; always @(*) begin n=s; p=0; case(s) S0: if(a) n=S1; S1: begin p=b; if(b) n=S2; else if(c) n=S0; end S2: n=c?S3:S2; S3: begin n=S0; p=1; end endcase end always @(posedge clk) o<=n^s; endmodule
module det(input clk,input d,output r,output f); reg q=1'b0; always @(posedge clk) q<=d; assign r=d&~q; assign f=~d&q; endmodule
module ddr#(parameter W=4)(input clk,input [W-1:0] a,b,output [W-1:0] q); reg [W-1:0] x,y; always @(posedge clk) x<=a; always @(negedge clk) y<=b; assign q=clk?x:y; endmodule
module wdt(input clk,input kick,input rst_n,output reg bark); reg [3:0] c; wire clr=kick|~rst_n; always @(posedge clk or posedge clr) if(clr) c<=0; else if(!bark) c<=c+1; always @(posedge clk or negedge rst_n) if(!rst_n) bark<=0; else bark<=(c==4'd9); endmodule
module sreg#(parameter W=8)(input clk,input ld,input si,input [W-1:0] d,output so,output [W-1:0] pq); reg [W-1:0] s; integer k; always @(posedge clk) begin if(ld) s=d; else begin for(k=W-1;k>0;k=k-1) s[k]=s[k-1]; s[0]=si; end end assign so=s[W-1]; assign pq=s; endmodule
module mst(input clk,input en,input d,output q); reg m,s; always @(clk or d) if(!clk) m=d; always @(clk or m) if(clk) s=m; assign q=s; endmodule
'''
def make(r,top):
    n=r.randint; two=r.random()<.55; B=[]; D=[]
    clks=["clk"]+(["clk2"] if two else []); rstn=["rst_n"]; bits=["x0","x1","x2"]; vecs=[("d0",8),("d1",16),("d2",4)]; k=[0]
    def new(w=1):
        k[0]+=1; x=f"n{k[0]}"; D.append(f" wire {'['+str(w-1)+':0] ' if w>1 else ''}{x};"); return x
    def b():
        c=r.random()
        if c<.55: return r.choice(bits)
        if c<.7: v,w=r.choice(vecs); return f"{v}[{n(0,w-1)}]"
        if c<.8: return f"({r.choice(bits)}{r.choice('&|^')}{r.choice(bits)})"
        if c<.9: v,w=r.choice(vecs); return f"({r.choice('&|^')}{v})"
        return f"~{r.choice(bits)}"
    def v(w):
        c=r.random(); x,a=r.choice(vecs)
        if c<.5: return x if a==w else f"{w}'({x})"
        y,z=r.choice(vecs)
        return f"{w}'({x}{r.choice(['+','^','-','&'])}{y})"
    ck=lambda: r.choice(clks); 
    def rst(): return r.choice(rstn)
    def rh(): return r.choice(["~"+r.choice(rstn),"~"+r.choice(rstn),"rst"])
    def add(t,outs):
        t=t.split(" ",1); t=(t[0]+" "+t[1][:t[1].index("))")+2],t[1][t[1].index("))")+2:]) if t[1][0]=="#" else t; B.append(f" {t[0]} u{len(B)}{t[1]};")
        for x,w in outs: (bits.append(x) if w==1 else vecs.append((x,w)))
    for _ in range(n(4,11)):
        c=n(0,21)
        if c==0: x=new(); add(f"cg #(.T({n(0,2)}))({ck()},{b()},{b() if r.random()<.3 else 0},{x})".replace("cg ","cg ",1),[]); clks.append(x)
        elif c==1: x=new(); add(f"sync #(.N({n(2,3)}),.V({n(0,1)}))({ck()},{rst()},{b()},{x})",[(x,1)])
        elif c==2: x=new(); add(f"rsync ({ck()},{rst()},{x})",[]); rstn.append(x)
        elif c==3: x=new(); add(f"divc #(.N({n(1,3)}))({ck()},{rst()},{x})",[]); clks.append(x)
        elif c==4: x=new(); add(f"divb ({ck()},{rst()},{x})",[]); clks.append(x)
        elif c==5 and r.random()<.6: x=new(); add(f"cmux ({ck()},{ck()},{b()},{rst()},{x})",[]); clks.append(x)
        elif c in(6,7): W=r.choice([4,8]); q,f,e=new(W),new(),new(); add(f"afifo #(.W({W}),.A({n(2,3)}))({ck()},{rst()},{b()},{v(W)},{f},{ck()},{rst()},{b()},{q},{e})",[(q,W),(f,1),(e,1)])
        elif c in(8,9): W=r.choice([8,16,32]); A=n(2,4); p,q=new(W),new(W); a=ck(); add(f"bram #(.W({W}),.A({A}),.M({n(0,1)}))({a},{r.choice([a,ck()])},{v(W//8)},{b()},{v(A)},{v(A)},{v(W)},{p},{q})",[(p,W),(q,W)])
        elif c==10: q=new(8); add(f"rfl ({ck()},{b()},{v(2)},{v(2)},{v(8)},{q})",[(q,8)])
        elif c==11: q,s,t=new(8),new(),new(); add(f"hs ({ck()},{ck()},{rst()},{rst()},{b()},{v(8)},{q},{s},{t})",[(q,8),(s,1),(t,1)])
        elif c==12: q=new(8); add(f"lfsr ({ck()},{rh()},{b()},{q})",[(q,8)])
        elif c in(13,14): W=r.choice([4,8,16]); q,t=new(W),new(); add(f"cnt #(.W({W}))({ck()},{rh()},{b()},{b()},{v(W)},{q},{t})",[(q,W),(t,1)])
        elif c==15: q,t=new(2),new(); add(f"fsm ({ck()},{rst()},{b()},{b()},{b()},{q},{t})",[(q,2),(t,1)])
        elif c==16: q,t=new(),new(); add(f"det ({ck()},{b()},{q},{t})",[(q,1),(t,1)])
        elif c==17: q=new(4); add(f"ddr ({ck()},{v(4)},{v(4)},{q})",[(q,4)])
        elif c==18: q=new(); add(f"wdt ({ck()},{b()},{rst()},{q})",[(q,1)]); (rstn.append("~"+q) if False else None)
        elif c==19: q,t=new(),new(8); add(f"sreg ({ck()},{b()},{b()},{v(8)},{q},{t})",[(q,1),(t,8)])
        elif c==20: q=new(); add(f"mst ({ck()},{b()},{b()},{q})",[(q,1)])
        else: q=new(); B.append(f" assign {q} = {'~' if r.random()<.6 else ''}{ck()};"); clks.append(q)
    outs=[(x,1) for x in bits if x[0]=='n']+[(x,w) for x,w in vecs if x[0]=='n']+[(x,1) for x in rstn if x[0]=='n']
    ports=[f"input {c}" for c in clks if c in("clk","clk2")]+["input rst_n","input rst","input x0,x1,x2","input [7:0] d0","input [15:0] d1","input [3:0] d2"]+[f"output {'['+str(w-1)+':0] ' if w>1 else ''}o_{x}" for x,w in outs]
    text=f"module {top}({', '.join(ports)});\n"+"\n".join(D+B)+"\n"+"".join(f" assign o_{x}={x};\n" for x,_ in outs)+"endmodule\n"
    used="\n".join(l for l in CELLS.strip().split("\nmodule "))
    return CELLS+text, {"clk":(2,0),**({"clk2":r.choice([(2,0),(4,0),(6,1),(6,2),(10,3)])} if two else {})}
