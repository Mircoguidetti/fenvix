module Mu8(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd63; end assign y = q; assign k = n[1];
endmodule
module case_6038848(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [5:0] p);
  reg f1; always @(posedge clk or negedge rst_n) if (!rst_n) f1 <= 0; else f1 <= (~sel);
  reg [5:0] ram2 [0:3]; wire [2:0] ram2_a = d; wire [2:0] ram2_b = d; wire [5:0] ram2_d = (f1 ? e : d); wire [5:0] ram2_e = (d + 6'd63); reg [5:0] rd3;
  always @(posedge clk) if (en) ram2[ram2_a][1:0] <= ram2_d[1:0];
  always @(posedge clk) if (en) ram2[ram2_a][3:2] <= ram2_d[3:2];
  always @(posedge clk) if (sel) ram2[ram2_a][5:4] <= ram2_d[5:4];
  always @(posedge clk) if (f1) ram2[ram2_b][1:0] <= ram2_e[1:0];
  always @(posedge clk) if (sel) ram2[ram2_b][3:2] <= ram2_e[3:2];
  always @(posedge clk) if ((d[4] ^ (~f1))) ram2[ram2_b][5:4] <= ram2_e[5:4];
  always @(posedge clk) rd3 <= ram2[ram2_b];
  reg [5:0] t4; always @(posedge clk or negedge f1) if (!f1) t4 = 6'd0; else t4 = rd3;
  reg [2:0] a5_n = 0; always @(posedge clk or negedge f1) if (!f1) a5_n = 0; else a5_n = a5_n + 1; wire a5 = a5_n[0];
  reg [5:0] q6;
  always_ff @(posedge a5 iff en) if (rd3[0]) q6 <= (rd3 | 6'h2a);
  reg f7 = 0; always @(posedge a5 or negedge rst_n) if (!rst_n) f7 <= 0; else f7 <= (~a5);
  wire [5:0] u8_y; wire u8_k; Mu8 u8(.c(clk), .x(q6), .y(u8_y), .k(u8_k));
  reg [5:0] q9;
  always @(posedge clk or negedge rst_n or negedge f1) if (!rst_n) q9 <= 6'd0; else if (!f1) q9 <= 6'h2a; else if ((f1 ^ f1)) q9 <= (q6 + 6'd0);
  assign o = {rd3, t4, q6, u8_y, q9}; assign p = {en, sel, f1, a5, f7, u8_k};
endmodule
