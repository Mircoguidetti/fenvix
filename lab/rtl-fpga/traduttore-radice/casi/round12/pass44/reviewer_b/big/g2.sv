// NoC router ring of N nodes, with credit, struct flits in arrays through ports
package np; typedef struct packed {logic [5:0] dst; logic [2:0] vc; logic last; logic [63:0] d;} flit_t; endpackage
module node import np::*; #(parameter ID=0)(input clk, rst, input flit_t in, input inv, output flit_t out, output logic outv, input flit_t lin, input linv, output logic linr, output flit_t lout, output logic loutv);
 flit_t [3:0] q; logic [2:0] c; logic take, push; assign take = !inv || in.dst==ID; assign linr = c<4; assign push = linv && linr;
 always_ff @(posedge clk) if (rst) begin c<='0; outv<=0; loutv<=0; end else begin
  loutv <= inv && in.dst==ID; if (inv && in.dst==ID) lout<=in; outv <= !take || c!=0;
  if (!take) out<=in; else if (c!=0) begin out<=q[0]; for (int i=0;i<3;i++) q[i]<=q[i+1]; end
  if (push) q[(take && c!=0) ? c-1 : c] <= lin; c <= c + push - (take && c!=0); end
endmodule
module g2 import np::*; #(parameter N=16)(input clk, rst, input flit_t [N-1:0] li, input [N-1:0] lv, output [N-1:0] lr, output flit_t [N-1:0] lo, output [N-1:0] lov);
 flit_t r [N]; logic v [N]; for (genvar i=0;i<N;i++) begin : g node #(i) n(clk,rst,r[(i+N-1)%N],v[(i+N-1)%N],r[i],v[i],li[i],lv[i],lr[i],lo[i],lov[i]); end
endmodule
