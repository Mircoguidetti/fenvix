//TOP t
// crossbar with round robin arbiters, valid ready skid buffers, structs in arrays via ports
package q; typedef struct packed {logic [1:0] dst; logic last; logic [12:0] data;} flit_t; endpackage
module skid import q::*; (input clk, rst_n, input v, output r, input flit_t d, output logic ov, input ordy, output flit_t od);
 flit_t b; logic bv; assign r = ~bv; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ov <= 0; bv <= 0; od <= '0; b <= '0; end else begin
  if (~ov | ordy) begin ov <= v | bv; od <= bv ? b : d; bv <= 0; end else if (v & r) begin bv <= 1; b <= d; end end endmodule
module rr #(parameter N=4) (input clk, rst_n, input [N-1:0] rq, input ack, output logic [N-1:0] gn); logic [N-1:0] mk; wire [N-1:0] hi = rq & mk;
 assign gn = |hi ? hi & -hi : rq & -rq; always_ff @(posedge clk or negedge rst_n) if (!rst_n) mk <= '1; else if (ack & |rq) mk <= ~((gn - 1) | gn); endmodule
module t import q::*; (input clk, rst_n, input [3:0] iv, output [3:0] ir, input flit_t id [4], output logic [3:0] ov, input [3:0] ordy, output flit_t od [4]);
 flit_t s [4]; logic [3:0] sv, sr; logic [3:0][3:0] rq, gn; logic [3:0] lock; logic [3:0][3:0] own;
 skid u[3:0](.clk, .rst_n, .v(iv), .r(ir), .d(id), .ov(sv), .ordy(sr), .od(s));
 for (genvar o = 0; o < 4; o++) begin : O for (genvar i = 0; i < 4; i++) assign rq[o][i] = sv[i] & s[i].dst == o & (~lock[o] | own[o][i]); rr a(.clk, .rst_n, .rq(rq[o]), .ack(ordy[o]), .gn(gn[o]));
  always_comb begin od[o] = '0; for (int i = 0; i < 4; i++) if (gn[o][i]) od[o] |= s[i]; ov[o] = |gn[o]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin lock[o] <= 0; own[o] <= 0; end else if (ov[o] & ordy[o]) begin lock[o] <= ~od[o].last; own[o] <= gn[o]; end end
 always_comb begin sr = '0; for (int o = 0; o < 4; o++) for (int i = 0; i < 4; i++) sr[i] |= gn[o][i] & ordy[o]; end
endmodule
