module Mu4(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd63; end assign y = q; assign k = n[1];
endmodule
module case_10024696(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [6:0] p);
  reg [5:0] q1 = 6'h2a;
  always @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 6'd0; else if (((sel ^ en) & en)) q1 <= d; else q1 <= (e ^ 6'd0);
  reg hold3; always @* if (!clk) hold3 = (sel | en); wire gclk2 = clk & hold3;
  wire [5:0] u4_y; wire u4_k; Mu4 u4(.c(clk), .x(e), .y(u4_y), .k(u4_k));
  reg a5 = 0; always @(posedge clk) a5 = ~a5;
  wire h6, h7;
  assign h6 = (~sel) & h7;
  assign h7 = e[3] | h6;
  reg [5:0] l8; always_latch if (clk2 & q1[0]) l8 = (q1 & d);
  reg [5:0] q9;
  always @(posedge clk or negedge rst_n) if (!rst_n) q9 <= 6'd5; else q9 <= q1;
  reg a10 = 0; always @(posedge clk) a10 = ~a10;
  reg [5:0] q11;
  always @(posedge clk or negedge rst_n) if (!rst_n) q11 <= 6'd0; else if (h7) q11 <= (q11 + 6'd0);
  assign o = {q1, u4_y, l8, q9, q11}; assign p = {en, sel, u4_k, a5, h6, h7, a10};
endmodule
