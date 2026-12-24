module Mu7(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd0; end assign y = q; assign k = n[1];
endmodule
module Mu9(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
module case_20312083(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [6:0] p);
  reg a1 = 0; always @(posedge clk2) a1 = ~a1;
  localparam [5:0] t2 [0:7] = '{6'h2a, 6'd5, 6'd63, 6'd63, 6'd0, 6'd5, 6'd0, 6'd63};
  wire [5:0] q3 = t2[(d) / d];
  reg [5:0] q4; always @(posedge clk) q4[q3[2:0] +: 3] <= ((a1 | q3[3]) ? d : d);
  reg div5 = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) div5 <= 0; else div5 <= ~div5;
  reg [5:0] q6 = 0; always @(posedge clk) if (!rst_n) q6 <= 6'd5; else q6 <= $past((e + d), 2);
  wire [5:0] u7_y; wire u7_k; Mu7 u7(.c(clk), .x(q6), .y(u7_y), .k(u7_k));
  reg [5:0] q8;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q8 <= 6'd0; else q8 <= ((~sel) ? q3 : q6);
  wire [5:0] u9_y; wire u9_k; Mu9 u9(.c(clk2), .x(q3), .y(u9_y), .k(u9_k));
  reg f10 = 1; always @(posedge a1 or negedge rst_n) if (!rst_n) f10 <= 1; else f10 <= u9_k;
  reg [5:0] q11;
  always @(negedge clk2 or negedge rst_n) if (!rst_n) q11 <= q8; else q11 <= u9_y;
  assign o = {q3, q4, q6, u7_y, q8, u9_y, q11}; assign p = {en, sel, a1, div5, u7_k, u9_k, f10};
endmodule
