module Mu10(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd63; end assign y = q; assign k = n[1];
endmodule
module case_10016488(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [47:0] o, output [6:0] p, output logic [5:0] o_v3 [0:3]);
  reg [5:0] q1;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q1 <= 6'd63; else q1 <= (en ? e : e);
  wire [5:0] w2 = (en ? e : d);
  reg [5:0] v3 [0:3], v3_d [0:3]; always_comb begin v3_d = v3; if (w2[2]) v3_d[w2[1:0]] = v3_d[w2[1:0]] + 1; if ((~en)) v3_d[q1[1:0]] = (q1 | 6'd0); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v3 <= '{default: 0}; else v3 <= v3_d; assign o_v3 = v3;
  wire [3:0] k4;
  assign k4[0] = (~en) ^ en;
  assign k4[3] = e[4] & k4[2];
  assign k4[2] = sel | k4[1];
  assign k4[1] = en ^ k4[0];
  reg [5:0] l5; always @* if (!sel) l5 = v3[1];
  reg [5:0] q6;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q6 <= 6'd63; else q6 <= q6;
  reg a7 = 0; reg [5:0] q8; always @(posedge clk2) begin a7 = k4[1]; q8 <= (q6 ^ 6'd63); end
  reg f9; always @(posedge clk or negedge rst_n) if (!rst_n) f9 <= 1; else f9 <= a7;
  wire [5:0] u10_y; wire u10_k; Mu10 u10(.c(clk2), .x(e), .y(u10_y), .k(u10_k));
  reg [5:0] q11;
  always @(posedge clk or negedge rst_n) if (!rst_n) q11 <= 6'd5; else q11 <= q11;
  assign o = {q1, w2, v3[1], l5, q6, q8, u10_y, q11}; assign p = {en, sel, k4[1], k4[3], a7, f9, u10_k};
endmodule
