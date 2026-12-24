module Mu6(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd5; end assign y = q; assign k = n[1];
endmodule
module case_10102747(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [10:0] p);
  wire h1, h2;
  assign h1 = en & h2;
  assign h2 = en | h1;
  reg a3 = 0; reg [5:0] q4; always @(posedge clk) begin a3 = h2; q4 <= (e + 6'd63); end
  reg a5 = 0; always @(posedge clk2) a5 = ~a5;
  wire [5:0] u6_y; wire u6_k; Mu6 u6(.c(clk2), .x(d), .y(u6_y), .k(u6_k));
  wire [5:0] w7 = (a3 ? e : e);
  reg f8 = 0; always @(posedge clk) f8 <= a5;
  wire b9 = q4[4];
  wire b10 = b9;
  reg f11 = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) f11 <= 0; else f11 <= h1;
  reg [5:0] q12;
  always @(negedge u6_k or negedge rst_n) if (!rst_n) q12 <= 6'd63; else q12 <= e;
  assign o = {q4, u6_y, w7, q12}; assign p = {en, sel, h1, h2, a3, a5, u6_k, f8, b9, b10, f11};
endmodule
