
module case_10303926(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [7:0] p);
  wire h1, h2;
  assign h1 = sel & h2;
  assign h2 = d[2] | h1;
  localparam [5:0] t3 [0:7] = '{6'd5, 6'd0, 6'd0, 6'd0, 6'h2a, 6'd5, 6'd5, 6'h2a};
  wire [5:0] q4 = t3[((((d + d)) / 5) % 7) & 7];
  reg [2:0] a5_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a5_n = 0; else a5_n = a5_n + 1; wire a5 = a5_n[0];
  reg f6 = 1; always @(posedge clk or negedge rst_n) if (!rst_n) f6 <= 0; else f6 <= h2;
  always @(posedge a5) if (e[5]) $display("%d", e);
  reg [5:0] q7 = 6'd5;
  always @(posedge clk or negedge rst_n) if (!rst_n) q7 <= 6'd0; else if (!rst_n) q7 <= 6'd63; else if (e[3]) q7 <= (d - 6'd0); else q7 <= q7;
  reg [5:0] q8 = 5, q9 = 9; always @(posedge a5) if (en) {q8, q9} <= {q9, q8}; else {q8[2:0], q9} <= {q9[4:2], q4};
  wire [3:0] k10;
  assign k10[1] = (a5 ^ h2) & k10[0];
  assign k10[3] = h1 & k10[2];
  assign k10[2] = (en ^ sel) | k10[1];
  assign k10[0] = q9[1] & (f6 | h2);
  localparam [5:0] t11 [0:7] = '{6'h2a, 6'h2a, 6'd63, 6'd63, 6'd0, 6'd5, 6'h2a, 6'd63};
  reg [5:0] q12; always @(posedge clk) q12 <= t11[(((q9[4] ? q9 : d)) / 5) & 7];
  reg [5:0] q13;
  always_ff @(posedge clk iff a5) q13 <= (q13 & 6'd5);
  assign o = {q4, q7, q8, q9, q12, q13}; assign p = {en, sel, h1, h2, a5, f6, k10[1], k10[3]};
endmodule
