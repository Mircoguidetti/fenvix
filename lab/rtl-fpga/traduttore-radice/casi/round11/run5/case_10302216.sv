module Mu1(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
module Mu2(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd5; end assign y = q; assign k = n[1];
endmodule
module case_10302216(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [6:0] p);
  wire [5:0] u1_y; wire u1_k; Mu1 u1(.c(clk3), .x(e), .y(u1_y), .k(u1_k));
  wire [5:0] u2_y; wire u2_k; Mu2 u2(.c(clk2), .x(u1_y), .y(u2_y), .k(u2_k));
  reg [5:0] q3 = 5, q4 = 9; always @(posedge clk) if (sel) {q3, q4} = {q4, q3}; else {q3[2:0], q4} = {q4[4:2], (u1_y ^ 6'd63)};
  wire b5 = e[5];
  reg [2:0] a6_n = 0; always @(posedge clk3 or negedge rst_n) if (!rst_n) a6_n = 0; else a6_n = a6_n + 1; wire a6 = a6_n[1];
  wire s7 = u1_k & a6;
  reg [5:0] q8 = 6'd0;
  always @(posedge clk) if (a6) q8 <= (u2_y ^ 6'd0);
  assign o = {u1_y, u2_y, q3, q4, q8}; assign p = {en, sel, u1_k, u2_k, b5, a6, s7};
endmodule
