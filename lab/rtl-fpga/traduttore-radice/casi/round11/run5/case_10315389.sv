module Mu9(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd63; end assign y = q; assign k = n[1];
endmodule
module case_10315389(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [6:0] p);
  reg f1 = 1; always @(posedge clk) f1 <= (~en);
  reg [5:0] q2 = 0; always @(posedge clk2) if (!rst_n) q2 <= 6'd63; else q2 <= $past(d);
  wire s3 = clk2 ^ en;
  reg f4 = 0; always @(negedge clk or negedge rst_n) if (!rst_n) f4 <= 0; else f4 <= en;
  reg [1:0] r5_s; always @(posedge clk2 or negedge rst_n) if (!rst_n) r5_s <= 0; else r5_s <= {r5_s[0], 1'b1}; wire r5 = r5_s[1];
  reg [5:0] m6; always @(posedge clk) if ((f1 ^ (en | d[2]))) m6[3:0] <= d; always @(posedge clk3) if (q2[4]) m6[5:2] <= q2;
  reg [5:0] q7 = 0; always @(posedge clk or negedge f1) if (!f1) q7 <= 6'd63; else q7 <= $past((q2[1] ? d : d));
  reg f8 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f8 <= 1; else f8 <= e[0];
  wire [5:0] u9_y; wire u9_k; Mu9 u9(.c(clk), .x(m6), .y(u9_y), .k(u9_k));
  reg [5:0] q10;
  always @(posedge clk2) q10 <= e;
  assign o = {q2, m6, q7, u9_y, q10}; assign p = {en, sel, f1, s3, f4, f8, u9_k};
endmodule
