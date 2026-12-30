`timescale 1ns/10ps
`define DLY #1
// old foundry-style: delays, full_case, translate_off, gate primitives, defparam, latch regfile, clock divider, scan mux
module mux2x (o, a, b, s); output o; input a, b, s; wire n, x, y; not g0 (n, s); nand g1 (x, a, n), g2 (y, b, s); nand g3 (o, x, y); endmodule
module sdff (q, d, si, se, ck, rn); parameter W = 1; output [W-1:0] q; input [W-1:0] d; input si, se, ck, rn; reg [W-1:0] q;
 always @(posedge ck or negedge rn) if (!rn) q <= `DLY {W{1'b0}}; else if (se) q <= `DLY {q[W-2:0], si}; else q <= `DLY d; endmodule
module rf_latch (ck, we, wa, d, ra, q); parameter AW = 3, DW = 16; input ck, we; input [AW-1:0] wa, ra; input [DW-1:0] d; output [DW-1:0] q;
 reg [DW-1:0] dl; reg [(1<<AW)-1:0] en; reg [DW-1:0] m [(1<<AW)-1:0]; reg [DW-1:0] q; integer i;
 always @(ck or d) if (ck) dl = d;
 always @(ck or we or wa) if (ck) en = we << wa;
 genvar g; generate for (g = 0; g < (1<<AW); g = g + 1) begin : w  always @(ck or en or dl) if (!ck & en[g]) m[g] = dl; end endgenerate
 always @(ra or m[0] or m[1] or m[2] or m[3] or m[4] or m[5] or m[6] or m[7])
  case (ra) // synopsys full_case parallel_case
   3'd0: q = m[0]; 3'd1: q = m[1]; 3'd2: q = m[2]; 3'd3: q = m[3]; 3'd4: q = m[4]; 3'd5: q = m[5]; 3'd6: q = m[6]; 3'd7: q = m[7]; endcase
endmodule
module alu16 (op, a, b, ci, y, co, v); input [3:0] op; input [15:0] a, b; input ci; output [15:0] y; output co, v; reg [15:0] y; reg co, v;
 reg [16:0] t;
 always @(op or a or b or ci) begin
  t = 17'bx; co = 0; v = 0;
  casez (op)
   4'b0000: t = a + b + ci;
   4'b0001: t = a - b - ci;
   4'b001?: t = {1'b0, op[0] ? a & b : a | b};
   4'b0100: t = a << b[3:0];
   4'b0101: t = a >> b[3:0];
   4'b0110: t = $signed(a) >>> b[3:0];
   4'b0111: t = {a[0], ci, a[15:1]};
   4'b10??: t = {9'b0, a[op[1:0]*4 +: 4]} * b[7:0];
   default: t = {17{a < b}} & {a[7:0], b[7:0]};
  endcase
  y = t[15:0];
  if (op[3:1] == 0) begin co = t[16]; v = (a[15] ^ b[15] ^ ~op[0]) & (a[15] ^ y[15]); end
 end
endmodule
module chip (clk, rst_n, se, si, so, ins, din, dout, div_o, flag);
 input clk, rst_n, se, si; output so; input [15:0] ins; input [15:0] din; output [15:0] dout; output div_o; output [2:0] flag;
 reg [15:0] acc; wire [15:0] rq, y, insq; wire co, v; reg cy; reg [3:0] dv; reg ck2;
 sdff #(16) u_ins (.q(insq), .d(ins), .si(si), .se(se), .ck(clk), .rn(rst_n));
 assign so = insq[15];
 rf_latch u_rf (.ck(clk), .we(insq[15] & ~se), .wa(insq[14:12]), .d(insq[11] ? din : acc), .ra(insq[10:8]), .q(rq)); defparam u_rf.DW = 16;
 alu16 u_alu (insq[3:0], acc, rq, cy, y, co, v);
 always @(posedge clk or negedge rst_n) if (~rst_n) begin acc <= `DLY 0; cy <= `DLY 0; end else if (insq[7]) {cy, acc} <= `DLY {co, y};
 always @(posedge clk or negedge rst_n) if (~rst_n) begin dv <= `DLY 4'd0; ck2 <= `DLY 1'b0; end else if (dv == insq[6:4]) begin dv <= `DLY 0; ck2 <= `DLY ~ck2; end else dv <= `DLY dv + 1;
 reg [2:0] flag; always @(posedge ck2 or negedge rst_n) if (~rst_n) flag <= `DLY 0; else flag <= `DLY {flag[1:0], v ^ co};
 genvar k; generate for (k = 0; k < 16; k = k + 1) begin : gm mux2x m (dout[k], acc[k], rq[15-k], insq[6]); end endgenerate
 assign div_o = ck2;
 // synopsys translate_off
 initial if (0) $display("chip"); 
 always @(posedge clk) if (se && !rst_n) $display("scan in reset");
 // synopsys translate_on
endmodule
