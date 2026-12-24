module Mu7(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd63; end assign y = q; assign k = n[1];
endmodule
module case_10307047(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [3:0] p);
  localparam [5:0] t1 [0:7] = '{6'd5, 6'd5, 6'd0, 6'h2a, 6'd0, 6'h2a, 6'd63, 6'd63};
  wire [5:0] q2 = t1[((d) / 5) & 7];
  wire b3 = (~en);
  reg [5:0] q4;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q4 <= 6'h2a; else if (q2[5]) q4 <= (e | 6'd5); else q4 <= (e + 6'h2a);
  reg [5:0] t5 [0:7]; integer t5_i; always @(posedge clk2 or negedge rst_n) if (!rst_n) for (t5_i = 0; t5_i < 8; t5_i = t5_i + 1) t5[t5_i] <= t5_i * 9; else t5[(q2 / 9) & 7] <= d;
  wire [5:0] q6 = t5[(d) / d];
  wire [5:0] u7_y; wire u7_k; Mu7 u7(.c(clk2), .x(q6), .y(u7_y), .k(u7_k));
  reg [5:0] q8;
  always @(negedge clk or negedge rst_n) if (!rst_n) q8 <= 6'd63; else if ((~u7_k)) q8 <= q2;
  reg [5:0] t9 [0:7]; integer t9_i; always @(posedge clk or negedge rst_n) if (!rst_n) for (t9_i = 0; t9_i < 8; t9_i = t9_i + 1) t9[t9_i] <= t9_i * 9; else t9[(e / 9) & 7] <= q8;
  wire [5:0] q10 = t9[(((e) / 3) % 7) & 7];
  reg [5:0] q11;
  always @(posedge clk or negedge rst_n) if (!rst_n) q11 <= 6'd63; else if (e[4]) q11 <= q2;
  assign o = {q2, q4, q6, u7_y, q8, q10, q11}; assign p = {en, sel, b3, u7_k};
endmodule
