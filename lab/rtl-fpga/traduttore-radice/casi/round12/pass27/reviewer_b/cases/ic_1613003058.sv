//C clk=4@0 rst
module In3(input logic kk, input logic [7:0] dd = 8'd29, input logic ee = 1'b1, output logic [7:0] q, z); assign z = dd + 1; always_ff @(posedge kk) if (ee) q <= dd + z; endmodule
module K4(input ck, input ck2, input rn, input [7:0] d, output logic [7:0] q); logic [7:0] g1, g2; logic [7:0] n; always_ff @(posedge ck or negedge rn) if (!rn) n <= 0; else n <= n + d; always_ff @(posedge ck2 or negedge rn) if (!rn) {q, g2, g1} <= 0; else {q, g2, g1} <= {g2, g1, n ^ (n >> 1)}; endmodule
module Af4 #(parameter A = 3, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; logic [W-1:0] q_; always_ff @(posedge rc) if (rd) q_ <= m[rb[A-1:0]]; assign q = q_; endmodule
module case_1613003058(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [87:0] o, output [3:0] p); wire rst_n = ~rst;
logic [1:0] op0, on0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) op0 <= 0; else op0 <= op0 == 2 ? 0 : op0 + 1; always_ff @(negedge clk or negedge rst_n) if (!rst_n) on0 <= 0; else on0 <= op0; wire oc0 = (op0 == 2) | (on0 == 2); logic [7:0] oq0; always_ff @(posedge oc0) oq0 <= oq0 + {a[1:0], b[7:4]};
wire [7:0] w0_ = oq0;
logic [7:0] q1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 8'd73; else q1 <= (!en ? w0_ : b);
logic [7:0] q2 = 8'd143; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 8'd19; else if (f) q2 <= q1;
wire [7:0] w1_ = q2;
logic s02, s12, r02, r12; wire sl2 = en; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r02 <= 0; else r02 <= !sl2 & !s12; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s02 <= 0; else s02 <= r02; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r12 <= 0; else r12 <= sl2 & !s02; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s12 <= 0; else s12 <= r12; wire cx2 = (clk & s02) | (clk & s12); logic [7:0] cq2; always_ff @(posedge cx2 or negedge rst_n) if (!rst_n) cq2 <= 0; else cq2 <= cq2 + 1;
wire [7:0] w2_ = cq2;
logic [7:0] q3; always_ff @(posedge cx2 or negedge rst_n) if (!rst_n) q3 <= 8'd100; else q3 <= (q3 & q1);
wire [7:0] nz3, nq3; if (1) begin : nb3 wire kk = clk; wire [7:0] dd = {q1[1:0], w1_[7:4]}; wire ee = f; In3 u(.kk, .dd, .q(nq3), .z(nz3)); end
wire [7:0] w3_ = (nq3 ^ nz3);
wire [7:0] k4; K4 k4_i(cx2, cx2, rst_n, (a ^ a), k4);
wire [7:0] fq4; wire ff4, fe4; Af4 fi4(.wc(cx2), .rc(cx2), .rn(rst_n), .wr(en), .rd((f ^ k4[4])), .d(w1_), .q(fq4), .full(ff4), .empty(fe4));
wire [7:0] w4_ = fq4;
logic pt5; logic [2:0] ps5; logic [7:0] ph5, pq5; wire pv5 = !en; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {pt5, ph5} <= 0; else if (pv5) begin pt5 <= ~pt5; ph5 <= (w1_ | b); end always_ff @(posedge clk or negedge rst_n) if (!rst_n) ps5 <= 0; else ps5 <= {ps5[1:0], pt5}; wire pe5 = ps5[2] ^ ps5[1]; always_ff @(posedge clk) if (pe5) pq5 <= ph5;
wire [7:0] w5_ = pq5;
logic [7:0] q5 = 8'd117; always_ff @(negedge cx2 or negedge rst_n) if (!rst_n) q5 <= 8'd102; else q5 <= (q5 & w4_);
assign o = {w0_, q1, q2, w1_, w2_, q3, w3_, k4, w4_, w5_, q5}; assign p = {1'b0, ff4, fe4, pe5};
endmodule
