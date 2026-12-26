"""a small system: modules with parameters, several clocks, handshakes, decoders on pieces of a register, CAM, windows of addresses, all written in Verilog that Icarus reads too"""
def make(n,r):
    W=r.choice([8,12,16,20,32]); A=r.choice([2,3,4]); N=r.choice([2,3,4,5]); two=r.random()<.5; ar=r.random()<.6; sg=lambda:r.choice(["","","signed "])
    rst=lambda c:f"always @(posedge {c}"+(" or negedge rst_n)" if ar else ")")+" if (!rst_n)"
    c1="clk"; c2="ck2" if two else "clk"
    K=lambda w:f"{w}'h{r.getrandbits(w):x}"
    lo=r.randrange(0,W-3); hi=r.randrange(lo+2,W); pw=hi-lo+1
    ops=["+","-","^","&","|"]; 
    s=f"""//C clk=2{','+r.choice(['ck2=6@1','ck2=4','ck2=2','ck2=10@3']) if two else ''} rst_n
module slot_{n} #(parameter W=8, parameter [W-1:0] ID=3, parameter K=0)(input clk, input rst_n, input en, input [W-1:0] tag, input {sg()}[W-1:0] d, input wr, output hit, output reg {sg()}[W-1:0] q, output reg v);
  reg [W-1:0] t; assign hit = v && t {r.choice(['==','==','=== '])} tag;
  {rst('clk')} begin v<=0; q<=ID; t<=ID{r.choice(['','+1','-1'])}; end
   else if (en) begin if (wr) begin t<=tag; q<=d; v<=1; end else if (hit) q <= q {r.choice(ops)} d; else if ({r.choice(["t[W-1:1]==tag[W-1:1]","t > tag","t == tag + 1","q == d","t[1:0]==K"])}) v <= {r.choice(["0","~v","d[0]"])}; end
endmodule
module {n}(input clk, input rst_n{', input ck2' if two else ''}, input [{W-1}:0] a, b, input {sg()}[{W-1}:0] d, input [{A-1}:0] i, input [2:0] op, input g, wr, output reg [{W-1}:0] y, output reg {sg()}[{W-1}:0] z, output reg [7:0] cnt, output [{N-1}:0] h, output reg [{A}:0] w, output reg e, output [{W-1}:0] mq, output gck_o, output reg [3:0] lq);
  reg [{W-1}:0] base, lim; reg {sg()}[{W-1}:0] m [0:{(1<<A)-1}]; wire [{W-1}:0] qs [0:{N-1}]; wire [{N-1}:0] vv; reg lt; wire gc = {c1} & lt; integer k;
  always @(*) if (!{c1}) lt = g {r.choice(['','| (op==3)','& ~wr'])};
  assign gck_o = |vv; assign mq = m[i];
  genvar j; generate for (j=0;j<{N};j=j+1) begin : s if (j % 2 == {r.randrange(2)}) slot_{n} #(.W({W}),.ID(j*{r.randrange(1,9)}),.K(j)) u(.clk({c1}),.rst_n(rst_n),.en(g),.tag(a),.d(d),.wr(wr && i=={r.choice(['j','j[1:0]'])}),.hit(h[j]),.q(qs[j]),.v(vv[j]));
    else slot_{n} #({W},{K(W)}) u({c2},rst_n,op[0],b,d^j,wr & i[0],h[j],qs[j],vv[j]); end endgenerate
  {rst(c2)} begin base<={K(W)}; lim<=0; cnt<=0; end else begin
    if (wr && a[{hi}:{lo}]=={K(pw)}) base <= b; if (wr && a[{hi}:{lo}]=={K(pw)} {r.choice(['&&','||'])} op=={r.randrange(8)}) lim <= d;
    if (a == base {r.choice(['+','-','^'])} lim) cnt <= cnt+1; else if (a {r.choice(['<','<=','>','>='])} base && b[{r.randrange(W)}]) cnt <= cnt {r.choice(['-1','+3','<<1','^a'])}; end
  always @(posedge gc{' or negedge rst_n' if ar else ''}) if (!rst_n) z<=0; else casez ({{op,a[{lo+1}:{lo}]}}) 5'b0??{r.randrange(4):02b}: z<=z+d; 5'b1?0??: z<=z-(d>>>i); 5'b{r.randrange(8):03b}?1: z<={{z[{W-2}:0],z[{W-1}]}}; default: z<=z{r.choice(ops)}b; endcase
  always @(posedge {c1}) begin if (wr & g) m[i {r.choice(['','^ op['+str(min(A,3)-1)+':0]'])}] <= d {r.choice(ops)} a; if (op==5) m[~i][{hi}:{lo}] <= b[{pw-1}:0]; end
  always @(*) begin y = {{{W}{{1'b0}}}}; w = 0; e = 0; for (k={N-1};k>=0;k=k-1) if (h[k]) begin y = qs[k]; w = k; e = e ^ 1; end if (!(|h)) case (op) 0: y=m[i]; 1: y=a{r.choice(ops)}b; 2: y=$signed(m[i])>>>op; 3: y={{a[0],b[{W-1}:1]}}; {'default: y=base;' if r.random()<.6 else f'4,5: y=lim; 6: y=~a; 7: y=d*b;'} endcase end
  always @(*) begin {r.choice(['lq = 0;','lq = i;',''])} if ({r.choice(['g','op[1]','a[0]&g'])}) lq = op + i; {r.choice(['','else lq = a[3:0];'])} end
endmodule
"""
    return s
