
module case_10302753(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [5:0] p);
  reg [5:0] q1 = 6'd0;
  always @(negedge clk or negedge rst_n) if (!rst_n) q1 <= 6'h2a; else if (sel) q1 <= (q1 + e);
  reg [5:0] t2 [0:7]; integer t2_i; always @(posedge clk or negedge rst_n) if (!rst_n) for (t2_i = 0; t2_i < 8; t2_i = t2_i + 1) t2[t2_i] <= t2_i * 9; else t2[(d / 9) & 7] <= e;
  reg [5:0] q3; always @(posedge clk) q3 <= t2[(((e & 6'd5)) / 5) & 7];
  wire h4, h5;
  assign h4 = (~en) & h5;
  assign h5 = en | h4;
  reg [5:0] q6;
  always @(posedge clk) q6 <= q6;
  reg f7; always @(posedge clk or negedge rst_n) if (!rst_n) f7 <= 0; else f7 <= (q3[1] | q6[0]);
  reg [5:0] z8; always @(posedge clk) if (en) z8 <= (q3 ^ d); else z8 = (q3 - q3);
  reg [5:0] q9 = 0; always @(posedge clk) if ($rose(q6[4])) q9 <= q9 + 1;
  reg [5:0] q10 = 6'h2a;
  always @(posedge clk or negedge rst_n) if (!rst_n) q10 <= 6'd5; else if (!rst_n) q10 <= 6'h2a; else if (h5) q10 <= (q10 - 6'd0);
  reg a11 = 0; always @(posedge clk) a11 = ~a11;
  reg [5:0] q12;
  always @(negedge a11 or negedge rst_n) if (!rst_n) q12 <= 6'd63; else q12 <= q12;
  assign o = {q1, q3, q6, q9, q10, q12}; assign p = {en, sel, h4, h5, f7, a11};
endmodule
