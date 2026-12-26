//C clk=4@0 rst
module Mc0(input ck, input rn, output logic [7:0] s); logic [7:0] n; logic [7:0] t [0:1];
  task hit(input logic [7:0] x, input logic k); t[k] <= x; if (x[7]) n <= n + x; endtask
  function automatic logic [7:0] peek(input logic k); return t[k] ^ n; endfunction
  always_comb s = t[n[0]]; endmodule
module Af1 #(parameter A = 3, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; logic [W-1:0] q_; always_ff @(posedge rc) if (rd) q_ <= m[rb[A-1:0]]; assign q = q_; endmodule
module K3 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module K4 #(parameter N = 3)(input ck, input rn, output logic g); logic [1:0] n; always_ff @(posedge ck or negedge rn) if (!rn) begin n <= 0; g <= 0; end else if (n == N - 1) begin n <= 0; g <= ~g; end else n <= n + 1; endmodule
module case_1613004112(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [71:0] o, output [4:0] p); wire rst_n = ~rst;
wire [7:0] mc0; Mc0 mi0(.ck(clk), .rn(rst_n), .s(mc0)); always @(posedge clk) begin if (en) mi0.hit((a ^ b), en);  end
wire [7:0] w0_ = (mc0 + mi0.n);
logic [7:0] q1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 8'd198; else if ((f & w0_[5])) q1 <= w0_;
wire [7:0] fq1; wire ff1, fe1; Af1 fi1(.wc(clk), .rc(clk), .rn(rst_n), .wr(en), .rd(f), .d(a), .q(fq1), .full(ff1), .empty(fe1));
wire [7:0] w1_ = fq1;
logic [7:0] la2 [0:3]; logic [1:0] lw2; logic [7:0] ld2; logic le2; always_ff @(posedge clk) begin lw2 <= 2'(w1_); ld2 <= (a + q1); le2 <= !ff1; end for (genvar g = 0; g < 4; g++) begin : lg2 wire ws = le2 & (lw2 == g) & ~clk; always_latch if (ws) la2[g] <= ld2; end
wire [7:0] w2_ = (la2[2'(q1)] ^ la2[2]);
logic [7:0] q2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 8'd188; else if (en) q2 <= (a ^ w2_);
wire [7:0] w3_ = q2;
logic [7:0] u24; wire us4 = en; always @(posedge clk or posedge us4 or negedge rst_n) if (us4) u24 <= (a - a); else if (!rst_n) u24 <= 8'd248; else u24 <= (w3_ ^ w2_);
wire [7:0] w4_ = u24;
wire k3; K3 #(2) k3_i(.ck(clk), .an(rst_n), .rn(k3));
logic [7:0] sr5, so5; logic [2:0] sc5; logic sm5, sk5; wire se5 = k3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sk5 <= 0; sc5 <= 0; end else if (se5) begin sk5 <= ~sk5; if (sk5) sc5 <= sc5 + 1; end always_ff @(posedge sk5) sr5 <= {sr5[6:0], sm5}; always_ff @(negedge sk5 or negedge rst_n) if (!rst_n) so5 <= 8'hA5; else so5 <= sc5 == 7 ? (w2_ ^ q2) : so5 << 1; assign sm5 = so5[7];
wire [7:0] w5_ = sr5;
wire k4; K4 #(1) k4_i(.ck(clk), .rn(rst_n), .g(k4));
logic [7:0] q5; always_ff @(posedge clk or negedge rst_n or negedge k3) if (!rst_n) q5 <= 8'd169; else if (!k3) q5 <= 8'd242; else q5 <= (q2 + a);
assign o = {w0_, q1, w1_, w2_, q2, w3_, w4_, w5_, q5}; assign p = {1'b0, ff1, fe1, k3, k4};
endmodule
