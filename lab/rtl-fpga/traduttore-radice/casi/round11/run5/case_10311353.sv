module Mu4(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
module case_10311353(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [4:0] p);
  reg [5:0] t1; always @(posedge clk) t1 = (e | 6'd0);
  reg [5:0] q2;
  always @(posedge clk3) if (t1[0]) q2 <= (d + d); else q2 <= (q2 - 6'd63);
  reg f3 = 1; always @(negedge clk2 or negedge rst_n) if (!rst_n) f3 <= 0; else f3 <= en;
  wire [5:0] u4_y; wire u4_k; Mu4 u4(.c(clk), .x(e), .y(u4_y), .k(u4_k));
  reg div5; always @(posedge clk2 or negedge rst_n) if (!rst_n) div5 <= 0; else div5 <= ~div5;
  reg [5:0] q6 = 6'h2a;
  always @(posedge div5 or negedge rst_n) if (!rst_n) q6 <= 6'd0; else q6 <= (t1[5] ? q6 : u4_y);
  assign o = {t1, q2, u4_y, q6}; assign p = {en, sel, f3, u4_k, div5};
endmodule
