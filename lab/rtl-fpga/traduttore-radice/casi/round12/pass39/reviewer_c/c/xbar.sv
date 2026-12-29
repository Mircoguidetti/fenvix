// N x N crossbar with interfaces, rr arbiters, packed struct
interface vr_if #(parameter type T=logic)(); T d; logic v, r; modport s(input d,v, output r); modport m(output d,v, input r); endinterface
package xp; parameter int N=4; typedef struct packed {logic [1:0] dst; logic last; logic [31:0] data;} pkt_t; endpackage
module rr #(parameter N=4)(input clk, input rst_n, input [N-1:0] req, input adv, output logic [N-1:0] gnt);
 logic [N-1:0] mask; wire [N-1:0] mr = req & mask; wire [N-1:0] g1 = mr & (~mr+1'b1), g0 = req & (~req+1'b1);
 assign gnt = |mr ? g1 : g0;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) mask <= '1; else if (adv & |gnt) mask <= ~((gnt-1'b1)|gnt);
endmodule
module xbar import xp::*; (input clk, input rst_n, input pkt_t [N-1:0] id, input [N-1:0] iv, output [N-1:0] ir, output pkt_t [N-1:0] od, output [N-1:0] ov, input [N-1:0] orr);
 vr_if #(pkt_t) in [N](); vr_if #(pkt_t) out [N]();
 logic [N-1:0][N-1:0] g; logic [N-1:0][N-1:0] rq; pkt_t [N-1:0] dd; logic [N-1:0] lock; logic [N-1:0][N-1:0] lg;
 for (genvar i=0;i<N;i++) begin : gi assign in[i].d=id[i]; assign in[i].v=iv[i]; assign ir[i]=in[i].r; assign dd[i]=in[i].d;
  logic [N-1:0] cc; for (genvar o=0;o<N;o++) begin assign rq[o][i]=in[i].v & in[i].d.dst==o; assign cc[o]=(lock[o]?lg[o][i]:g[o][i])&rq[o][i]&out[o].r; end assign in[i].r=|cc; end
 for (genvar o=0;o<N;o++) begin : go
  rr #(N) a(.clk,.rst_n,.req(rq[o]),.adv(out[o].r & ~lock[o]),.gnt(g[o]));
  wire [N-1:0] sel = lock[o]?lg[o]:g[o];
  always_comb begin out[o].d='0; for (int i=0;i<N;i++) out[o].d |= {$bits(pkt_t){sel[i]}} & dd[i]; end
  assign out[o].v=|(sel&rq[o]); assign out[o].r=orr[o]; assign od[o]=out[o].d; assign ov[o]=out[o].v;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin lock[o]<=0; lg[o]<=0; end else if (out[o].v&out[o].r) begin lock[o]<=~out[o].d.last; lg[o]<=sel; end
 end
endmodule
