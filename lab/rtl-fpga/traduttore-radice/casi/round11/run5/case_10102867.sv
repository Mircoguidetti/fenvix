module Mu7(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd63; end assign y = q; assign k = n[1];
endmodule
module case_10102867(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [8:0] p);
  reg [5:0] q1;
  always @(negedge clk) if (e[2]) q1 <= (d | 6'h2a);
  reg [5:0] q2 = 6'd0;
  always @(negedge clk) q2 <= (sel ? d : d);
  reg a3 = 0; always @(posedge clk) a3 = ~a3;
  reg f4; always @(negedge clk) f4 <= en;
  reg a5 = 0; always @(posedge clk) a5 = ~a5;
  wire [3:0] k6;
  assign k6[1] = q1[0] | k6[0];
  assign k6[3] = (~sel) | k6[2];
  assign k6[0] = (~f4) & a5;
  assign k6[2] = q2[1] | k6[1];
  wire [5:0] u7_y; wire u7_k; Mu7 u7(.c(clk), .x(q2), .y(u7_y), .k(u7_k));
  reg div8 = 0; always @(posedge u7_k or negedge rst_n) if (!rst_n) div8 <= 0; else div8 <= ~div8;
  reg [5:0] q9;
  always @(posedge u7_k or negedge rst_n) if (!rst_n) q9 <= 6'd63; else q9 <= (k6[3] ? q1 : u7_y);
  reg [5:0] q10;
  always @(posedge div8 or negedge a3) if (!a3) q10 <= 6'd63; else if (div8) q10 <= (q1[5] ? d : e);
  assign o = {q1, q2, u7_y, q9, q10}; assign p = {en, sel, a3, f4, a5, k6[1], k6[3], u7_k, div8};
endmodule
