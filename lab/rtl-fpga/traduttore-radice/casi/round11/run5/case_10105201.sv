interface Mu2(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd0; end
endinterface
module Mu4(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd5; end assign y = q; assign k = n[1];
endmodule
module case_10105201(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [4:0] p);
  reg [5:0] q1 = 6'd63;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q1 <= 6'd0; else q1 <= (d & 6'd5);
  Mu2 u2(.c(clk), .x(d)); wire [5:0] u2_y = u2.q; wire u2_k = u2.n[1];
  reg [5:0] z3; always @(posedge clk2) if ((en & (d[4] & sel))) z3 <= (q1 - 6'd5); else z3 = u2_y;
  wire [5:0] u4_y; wire u4_k; Mu4 u4(.c(clk2), .x(d), .y(u4_y), .k(u4_k));
  wire s5 = u4_k & sel;
  reg [5:0] q6 = 6'h2a;
  always_ff @(posedge clk iff u2_k) if (u2_k) q6 <= (q6 & z3);
  reg [5:0] q7;
  always_ff @(posedge clk iff q6[5]) q7 <= e;
  assign o = {q1, u2_y, z3, u4_y, q6, q7}; assign p = {en, sel, u2_k, u4_k, s5};
endmodule
