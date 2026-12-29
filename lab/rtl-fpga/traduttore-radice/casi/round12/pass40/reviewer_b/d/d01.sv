package p1; typedef struct packed { logic [3:0] tag; logic signed [11:0] v; } el_t; typedef struct packed { logic vld; el_t [3:0] e; logic [1:0] sz; } bun_t; function automatic bun_t rot(input bun_t b, input logic [1:0] k); rot=b; for (int i=0;i<4;i++) rot.e[(i+k)%4]=b.e[i]; endfunction endpackage
module d01 import p1::*; (input clk, rst, input bun_t i, input [1:0] k, input upd, input [1:0] sel, input [11:0] nv, output bun_t o, output el_t mx, output logic [1:0] mi);
 bun_t q; always_ff @(posedge clk) if (rst) q<='{vld:0,e:'{default:'{tag:'1,v:-12'sd1}},sz:2'd3}; else begin if (i.vld) q<=rot(i,k); if (upd) begin q.e[sel].v<=nv; q.e[sel].tag[k]<=~q.e[sel].tag[k]; end end
 always_comb begin mx=q.e[0]; mi=0; for (int j=1;j<=q.sz;j++) if (q.e[j].v > mx.v || (q.e[j].v==mx.v && q.e[j].tag<mx.tag)) begin mx=q.e[j]; mi=2'(j); end end assign o=q;
endmodule
