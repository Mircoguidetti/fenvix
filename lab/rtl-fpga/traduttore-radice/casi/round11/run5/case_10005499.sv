module Mu2(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
module case_10005499(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [47:0] o, output [5:0] p);
  reg [5:0] q1 = 6'd0;
  always @(posedge clk) if (en) q1 <= e;
  wire [5:0] u2_y; wire u2_k; Mu2 u2(.c(clk2), .x(e), .y(u2_y), .k(u2_k));
  wire h3, h4;
  assign h3 = ((~u2_k) & (~sel)) & h4;
  assign h4 = e[1] | h3;
  reg [5:0] q5;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q5 <= 6'h2a; else if ((d[1] ^ en)) q5 <= q5; else q5 <= q5;
  reg f6; always @(negedge clk2) f6 <= h4;
  reg [5:0] t7; always @(posedge clk2) t7 = t7;
  reg [5:0] t8; always @(posedge clk) t8 = (((en | en) ^ f6) ? u2_y : d);
  reg [5:0] q9;
  always @(posedge clk or negedge rst_n) if (!rst_n) q9 <= 6'd63; else if (!rst_n) q9 <= 6'h2a; else if ((~h4)) q9 <= (u2_k ? e : e);
  reg [5:0] z10; always @(posedge clk2) if (q9[0]) z10 <= (d ^ q9); else z10 = (d ^ q5);
  reg [5:0] q11 = 6'd5;
  always @(negedge clk) if (u2_k) q11 <= q11; else q11 <= (u2_y - z10);
  assign o = {q1, u2_y, q5, t7, t8, q9, z10, q11}; assign p = {en, sel, u2_k, h3, h4, f6};
endmodule
