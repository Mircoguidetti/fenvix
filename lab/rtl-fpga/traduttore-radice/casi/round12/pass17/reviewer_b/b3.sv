interface bus_if #(parameter N=8)(input logic clk); logic [N-1:0] d; logic v; logic r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
package pk; typedef struct packed {logic [3:0] h; logic [3:0] l;} hl; function automatic logic [7:0] sw(hl x); return {x.l,x.h}; endfunction localparam hl K='{h:4'd3,l:4'd9}; typedef enum logic [1:0] {IDLE,RUN,DONE} st_e; endpackage
module c50iface(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 bus_if #(8) bi[2](clk); for (genvar i=0;i<2;i++) begin: g d50p p(.o(bi[i]), .x(i==0?a:b), .en(s[i])); end
 logic [7:0] q0=0,q1=0; always_ff @(posedge clk) begin if (bi[0].v && bi[0].r) q0<=bi[0].d; if (bi[1].v&&bi[1].r) q1<=bi[1].d; end assign bi[0].r=s[2]; assign bi[1].r=s[3];
 logic [7:0] p0=0,p1=0; always_ff @(posedge clk) begin if (s[0]&s[2]) p0<=a+8'd1; if (s[1]&s[3]) p1<=b+8'd1; end assign y={q0,q1}; assign e={p0,p1}; endmodule
module d50p(bus_if.m o, input [7:0] x, input en); assign o.d=x+1; assign o.v=en; endmodule
module c51pkg(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 import pk::*; hl v; assign v=a; assign y={sw(v),sw(b),pk::K}; assign e={a[3:0],a[7:4],b[3:0],b[7:4],8'h39}; endmodule
module c52union(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 typedef union packed {logic [15:0] r; struct packed {logic signed [7:0] hi; logic [7:0] lo;} p; logic [3:0][3:0] n;} u; u q; always_comb begin q.r=0; q.p.hi=a; q.n[1]=s; q.r[0 +: 2]=b[1:0]; end wire [15:0] t=q.p.hi>>>2; assign y={q.r,t}; assign e={a,s,2'd0,b[1:0],{10{a[7]}},a[7:2]}; endmodule
module c53fsm(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 import pk::*; st_e c=IDLE,n; logic [3:0] k=0; always_ff @(posedge clk) begin c<=n; if (c==RUN) k<=k+1; else k<=0; end always_comb begin n=c; unique case (c) IDLE: if (a[0]) n=RUN; RUN: if (k==s) n=DONE; DONE: n=IDLE; default:; endcase end
 logic [1:0] cc=0; logic [3:0] kk=0; always @(posedge clk) begin kk <= cc==1 ? kk+4'd1 : 4'd0; if (cc==0) begin if (a[0]) cc<=1; end else if (cc==1) begin if (kk==s) cc<=2; end else if (cc==2) cc<=0; end assign y={c,k}; assign e={cc,kk}; endmodule
module c54fifo(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] m[0:4]; logic [2:0] rp=0,wp=0; logic [3:0] cnt=0; wire pu=s[0]&&cnt!=5; wire po=s[1]&&cnt!=0; initial for(int i=0;i<5;i++) m[i]=0;
 always_ff @(posedge clk) begin if (pu) begin m[wp]<=a; wp<= wp==4?0:wp+1; end if (po) rp<= rp==4?'0:rp+1'b1; cnt<=cnt+pu-po; end assign y={cnt, cnt!=0? m[rp]:8'd0};
 logic [39:0] z=0; logic [3:0] n=0; always @(posedge clk) begin logic [39:0] t; logic [3:0] c; t=z; c=n; if (s[1]&&n!=0) begin t=t>>8; c=c-1; end if (s[0]&&n!=5) begin t[c*8 +: 8]=a; c=c+1; end z<=t; n<=c; end assign e={n, n!=0?z[7:0]:8'd0}; endmodule
module c55gate(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic en=0; always_latch if (!clk) en = s[0]; wire g=clk&en; logic [7:0] q=0,p=0,q2=0,p2=0; always_ff @(posedge g) begin q<=a; q2<=q; end always_ff @(posedge clk) if (s[0]) begin p<=a; p2<=p; end assign y={q,q2}; assign e={p,p2}; endmodule
module c56div(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic d=0; always @(posedge clk) d<=~d; logic [7:0] q=0,r=0; always @(posedge clk) q<=a; always @(posedge d) r<=q; logic [7:0] t=0; logic h=0; always @(posedge clk) begin h<=~h; if (!h) t<=a; end assign y=r; assign e=t; endmodule
module c57neg(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [7:0] q=0,r=0; always @(posedge clk) q<=a; always @(negedge clk) r<=q; logic [7:0] x=0; assign y=r; reg [7:0] p=0; always @(clk) if (!clk) p<=q; assign e=p; endmodule
module c58gen(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [8:0] c; assign c[0]=s[0]; wire [7:0] z; genvar i; generate for(i=0;i<8;i=i+1) begin: f if (i%2) begin: o assign {c[i+1],z[i]}=a[i]+b[i]+c[i]; end else begin: ev assign z[i]=a[i]^b[i]^c[i]; assign c[i+1]=(a[i]&b[i])|(c[i]&(a[i]^b[i])); end end endgenerate assign y={c[8],z}; assign e={1'b0,a}+{1'b0,b}+s[0]; endmodule
module c59typeparam(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 d59 #(.T(logic signed [3:0])) u(s,y); assign e={{60{s[3]}},s}; endmodule
module d59 #(type T=logic)(input T x, output [63:0] y); assign y=64'(x); endmodule
module c60brk(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [3:0] n; always_comb begin n=0; for (int i=7;i>=0;i--) begin if (b[i]) continue; if (a[i]) break; n++; end end logic [3:0] m; logic d; always_comb begin m=0;d=0; for (int i=7;i>=0;i--) if (!d) begin if (!b[i]&&a[i]) d=1; else if (!b[i]) m=m+4'd1; end end assign y=n; assign e=m; endmodule
module c61disable(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 reg [3:0] n; integer i; always @* begin: L n=8; for (i=0;i<8;i=i+1) if (a[i]) begin n=i; disable L; end end assign y=n; assign e=a[0]?0:a[1]?1:a[2]?2:a[3]?3:a[4]?4:a[5]?5:a[6]?6:a[7]?7:8; endmodule
module c62hier(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 d62 u(clk,a); assign y=u.q ^ u.K; reg [7:0] q=0; always @(posedge clk) q<=a; assign e=q^8'h2a; endmodule
module d62(input clk, input [7:0] x); localparam K=8'h2a; reg [7:0] q=0; always @(posedge clk) q<=x; endmodule
module c63tri(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire [7:0] t; assign t = s[0] ? a : 8'bz; assign t = s[0] ? 8'bz : b; assign y=t; assign e=s[0]?a:b; endmodule
module c64sext(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire signed [31:0] sw=w; wire signed [63:0] p = sw*$signed(a); assign y=p; wire [63:0] x={{32{w[31]}},w}*{{56{a[7]}},a}; assign e=x; endmodule
module c65sdiv(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 wire signed [7:0] sa=a,sb=b; wire signed [15:0] q = sb==0?0:sa/sb; wire signed [7:0] r = b==0?0:sa%sb; assign y={q,r}; wire [8:0] ua=a[7]?9'd256-a:a, ub=b[7]?9'd256-b:b; wire [8:0] uq=ub==0?0:ua/ub, ur=ub==0?0:ua%ub; wire [15:0] nq=a[7]^b[7]?16'd0-uq:uq; wire [7:0] nr=a[7]?8'd0-ur[7:0]:ur[7:0]; assign e={nq,nr}; endmodule
module c66swap(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [1:0][7:0] m; logic [7:0] n[2]; always_comb begin m={a,b}; if (a<b) {m[0],m[1]}={m[1],m[0]}; n[0]=a;n[1]=b; if (s[0]) begin logic [7:0] t; t=n[0]; n[0]=n[1]; n[1]=t; end end assign y={m,n[0],n[1]}; assign e={a<b?{b,a}:{a,b}, s[0]?{b,a}:{a,b}}; endmodule
module c67wrapidx(input clk, input [7:0] a,b, input [3:0] s, input [31:0] w, output [63:0] y,e);
 logic [31:0] v; assign v=w; assign y={v[{s[1:0],3'd0} +: 8], v[s[1:0]*8 +: 8], v[31-s -: 4], 16'(v>>s)}; assign e={8'(w>>(8*{30'd0,s[1:0]})), 8'(w>>(8*{30'd0,s[1:0]})), 4'(w>>(28-{28'd0,s})), 16'(w>>s)}; endmodule
