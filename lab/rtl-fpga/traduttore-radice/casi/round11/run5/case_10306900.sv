interface Mu1(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd5; end
endinterface
module case_10306900(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [47:0] o, output [3:0] p);
  Mu1 u1(.c(clk), .x(d)); wire [5:0] u1_y = u1.q; wire u1_k = u1.n[1];
  wire b2 = (~en);
  reg [5:0] q3;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'd0; else q3 <= (u1_y[1] ? q3 : e);
  reg [5:0] \q4# ; always @(posedge clk2) \q4#  <= (d + 6'd0);
  reg [5:0] t5; always @(posedge clk) t5 = (sel ? d : \q4# );
  reg [5:0] ram6 [0:7]; wire [2:0] ram6_a = (e ^ 6'd0); wire [2:0] ram6_b = (e | \q4# ); wire [5:0] ram6_d = e; wire [5:0] ram6_e = (u1_y & 6'd0); reg [5:0] rd7;
  integer ram6_ia; always @(posedge clk) begin if (sel) for (ram6_ia = 0; ram6_ia < 3; ram6_ia = ram6_ia + 1) if (q3[ram6_ia]) ram6[ram6_a][ram6_ia * 2 +: 2] <= ram6_d[ram6_ia * 2 +: 2]; rd7 <= ram6[ram6_a]; end
  integer ram6_ib; always @(posedge clk2) begin if (sel) for (ram6_ib = 0; ram6_ib < 3; ram6_ib = ram6_ib + 1) if (e[ram6_ib]) ram6[ram6_b][ram6_ib * 2 +: 2] <= ram6_e[ram6_ib * 2 +: 2]; end
  reg [5:0] q8 = 5, q9 = 9; always @(posedge clk) if (\q4# [0]) {q8, q9} <= {q9, q8}; else {q8[2:0], q9} <= {q9[4:2], (e | d)};
  reg [5:0] q10;
  always @(negedge clk or negedge rst_n) if (!rst_n) q10 <= 6'd63; else q10 <= (e | u1_y);
  assign o = {u1_y, q3, \q4# , t5, rd7, q8, q9, q10}; assign p = {en, sel, u1_k, b2};
endmodule
