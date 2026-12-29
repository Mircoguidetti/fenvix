// NoC packetiser: width converter 512->128 & back, keep/last, function returning struct, arrays through ports with typedef unpacked
package tp; typedef logic [127:0] b_t [4]; typedef struct packed {logic [127:0] d; logic [15:0] k; logic l;} u_t; function automatic logic [6:0] pc(input logic [63:0] k); pc='0; foreach (k[i]) pc+=7'(k[i]); endfunction endpackage
module dn import tp::*; (input clk,rst, input b_t d, input [63:0] k, input l, v, output r, output u_t o, output ov, input or_);
 b_t q; logic [63:0] kq; logic lq; logic [1:0] c; logic b; wire lastb = c==3 || !(|(kq>>(16*(c+1)))); assign r=!b || (or_&&lastb); assign ov=b; always_comb begin o.d=q[c]; o.k=kq[c*16+:16]; o.l=lq&lastb; end
 always_ff @(posedge clk) if (rst) begin b<=0; c<=0; end else begin if (v&&r) begin q<=d; kq<=k; lq<=l; b<=|k; c<=0; end else if (or_&&b) begin if (lastb) b<=0; c<=c+1; end end
endmodule
module i5 import tp::*;(input clk,rst, input [511:0] d, input [63:0] k, input l,v, output r, output logic [511:0] q, output logic [63:0] qk, output logic ql, qv, output [6:0] n);
 b_t di; u_t m; logic mv; for (genvar i=0;i<4;i++) assign di[i]=d[i*128+:128]; dn u(clk,rst,di,k,l,v,r,m,mv,1'b1); assign n=pc(qk);
 logic [1:0] w; always_ff @(posedge clk) begin qv<=0; if (rst) begin w<=0; qk<='0; end else if (mv) begin if (w==0) qk<=64'(m.k); else qk[w*16+:16]<=m.k; q[w*128+:128]<=m.d; ql<=m.l; w<=w+1; if (m.l||w==3) begin qv<=1; w<=0; end end end
endmodule
