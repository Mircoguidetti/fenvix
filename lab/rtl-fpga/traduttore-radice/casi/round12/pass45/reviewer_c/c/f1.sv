// top f1_tb
// top f1_un
// top f1_wild
// top f1_hier
// top f1_ifn
// top f1_enum
// top f1_gen
// top f1_rng
// tables of config in packages: unpacked struct arrays, parameter arrays of types, nested generate
package f1_p; typedef struct packed {int unsigned rows, cols; bit [3:0] lat; bit has_acc;} blk_t; parameter int NB=3; parameter blk_t CFG [NB]='{'{4,2,3,1},'{2,8,1,0},'{rows:1,cols:4,lat:2,has_acc:1}};
 function automatic int off(input int b); off=0; for (int i=0;i<b;i++) off+=CFG[i].rows*CFG[i].cols; endfunction parameter int TOT=off(NB); parameter int unsigned PRM [4]='{7,11,13,17}; endpackage
module f1_tb import f1_p::*;(input logic clk,rst_n, input logic [TOT-1:0][3:0] d, output logic [TOT-1:0][3:0] q, output logic [NB-1:0][11:0] acc);
 for (genvar b=0;b<NB;b++) begin : blk localparam blk_t C=CFG[b]; localparam int O=off(b); logic [C.rows-1:0][C.cols-1:0][3:0] p [C.lat]; always_ff @(posedge clk) begin p[0]<=d[O+:C.rows*C.cols]; for (int i=1;i<C.lat;i++) p[i]<=p[i-1]; end assign q[O+:C.rows*C.cols]=p[C.lat-1];
  if (C.has_acc) begin : a logic [11:0] s; always_comb begin s='0; foreach (p[,r,c]) s+=12'(p[C.lat-1][r][c]); end always_ff @(posedge clk or negedge rst_n) if (!rst_n) acc[b]<='0; else acc[b]<=acc[b]+s; end else assign acc[b]=12'(PRM[b]); end
endmodule
module f1_un(input logic clk, input logic [1:0] k, input logic [31:0] x, output logic [31:0] y, output logic e);
 typedef struct packed {logic [1:0] tg; union packed {logic [29:0] raw; struct packed {logic signed [14:0] a,b;} two; logic [2:0][9:0] tri_; struct packed {logic s; logic [7:0] e; logic [20:0] m;} f;} u;} t; t r;
 always_ff @(posedge clk) begin r<={k,x[29:0]}; case (r.tg) 0: y<=r.u.raw+1; 1: y<=32'(r.u.two.a)*r.u.two.b; 2: begin y<='0; for (int i=0;i<3;i++) y[i*10+:10]<=r.u.tri_[2-i]; end 3: begin r.u.f.e<=r.u.f.e+1; y<={r.u.f.s,r.u.f.m,r.u.f.e,2'b0}; end endcase e<=^r; end
endmodule
module f1_wild(input logic [15:0] i, output logic [3:0] o, output logic [2:0] p, output logic q);
 always_comb begin o=0; case (i) inside 16'h00??: o=1; [16'h0100:16'h01ff]: o=2; 16'b1???_????_????_???1: o=3; {8'hAA,8'h55}: o=4; [16'hfff0:$]: o=5; default: o=15; endcase end
 always_comb casez ({i[3:0],i[15]}) 5'b1????: p=1; 5'b01???: p=2; 5'b001?1: p=3; 5'b0??z0: p=4; default: p=7; endcase assign q = i[7:0] inside {[8'd3:8'd9],8'h4?,8'd200} && !(i[15:8] inside {0,1,[250:255]});
endmodule
module f1_in(input logic clk, input logic [7:0] d); logic [7:0] st; logic [1:0][7:0] p; always_ff @(posedge clk) begin p<={p[0],d}; st<=p[1]+f1_hier.k; end function automatic logic [7:0] peek(input int i); return p[i]; endfunction endmodule
module f1_hier(input logic clk, input logic [7:0] d, output logic [7:0] a,b); logic [7:0] k; f1_in u0(clk,d), u1(clk,u0.st); always_ff @(posedge clk) begin k<=k+u1.p[0]; a<=u1.st^u0.p[1]; end assign b=u0.peek(0); endmodule
interface f1_i #(parameter W=8)(input logic clk,rst_n); logic v,r; logic [W-1:0] d; logic [3:0] cnt; wire fire=v&r; always_ff @(posedge clk or negedge rst_n) if (!rst_n) cnt<=0; else if (fire) cnt<=cnt+1; function automatic logic [W-1:0] rot(input logic [W-1:0] x, input int n); return (x<<n)|(x>>(W-n)); endfunction modport src(output v,d, input r,fire, import rot); modport dst(input v,d,fire,cnt, output r, import rot); endinterface
module f1_reg(f1_i.dst i, f1_i.src o); logic f; assign i.r=!f||o.r; assign o.v=f; always_ff @(posedge i.clk or negedge i.rst_n) if (!i.rst_n) begin f<=0; o.d<='0; end else if (i.r) begin f<=i.v; if (i.v) o.d<=i.rot(i.d,3)^8'(i.cnt); end endmodule
module f1_ifn(input logic clk,rst_n,v,r, input logic [7:0] d, output logic ov,ir, output logic [7:0] od, output logic [3:0] c); f1_i #(8) x [4] (.*); assign x[0].v=v, x[0].d=d, ir=x[0].r, ov=x[3].v, od=x[3].d, x[3].r=r, c=x[1].cnt; for (genvar i=0;i<3;i++) f1_reg u(x[i],x[i+1]); endmodule
module f1_enum(input logic clk,rst_n,go,st, output logic [7:0] y, output logic l); typedef enum logic [7:0] {A=8'h01,B=8'h12,C=8'h13,D=8'hF0} e; e s; int n; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s<=s.first(); else if (go) s<= st ? s.next() : s.prev(2); assign y=s; assign l=s==s.last(); assign n=s.num(); endmodule
module f1_gen #(parameter int L=3)(input logic [7:0] a,b, output logic [8:0] s, output logic [7:0] g); // kogge stone via 2d generate wires
 wire [7:0] P [0:L], G [0:L]; assign P[0]=a^b, G[0]=a&b; for (genvar l=0;l<L;l++) for (genvar i=0;i<8;i++) if (i>=(1<<l)) assign G[l+1][i]=G[l][i]|(P[l][i]&G[l][i-(1<<l)]), P[l+1][i]=P[l][i]&P[l][i-(1<<l)]; else assign {G[l+1][i],P[l+1][i]}={G[l][i],P[l][i]}; assign s={G[L][7],P[0]^{G[L][6:0],1'b0}}; assign g=G[1]; endmodule
module f1_rng(input logic clk, input logic [0:3][15:8] x, input logic [2:1] s, input logic [-1:2] w, output logic [12:5] y, output logic [0:7] z, output logic [3:0] q); logic [7:4] m [5:2]; always_ff @(posedge clk) begin y<=x[s]; z<=x[s][11-:4]; if (s!=0) m[6-s][5:4]<=x[0][9:8]; m[2]<=w; q<=m[{1'b1,s[1]}+2-1]; end endmodule
