
module case_10304982(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [6:0] p);
  reg [5:0] t1 [0:7]; integer t1_i; always @(posedge clk or negedge rst_n) if (!rst_n) for (t1_i = 0; t1_i < 8; t1_i = t1_i + 1) t1[t1_i] <= t1_i * 9; else t1[(d / 9) & 7] <= e;
  reg [5:0] q2; always @(posedge clk) q2 <= t1[((((d ^ 6'h2a)) / 5) % 6) & 7];
  reg [5:0] q3;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q3 <= 6'd0; else q3 <= (q2 | e);
  reg [5:0] \q4.b ; always @(posedge clk2) \q4.b  <= (e | 6'h2a);
  reg [2:0] a5_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a5_n = 0; else a5_n = a5_n + 1; wire a5 = a5_n[0];
  reg f6 = 0; always @(negedge clk or negedge rst_n) if (!rst_n) f6 <= 0; else f6 <= en;
  wire s7 = clk2 ^ en;
  wire h8, h9;
  assign h9 = en | h8;
  assign h8 = (~sel) & h9;
  reg [5:0] q10;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q10 <= d; else if (q3[2]) q10 <= (q10 + 6'd63); else q10 <= (q3 - e);
  reg [5:0] q11 = 6'h2a;
  always @(posedge clk or negedge rst_n) if (!rst_n) q11 <= e; else if (h8) q11 <= (q10 | 6'd63);
  assign o = {q2, q3, \q4.b , q10, q11}; assign p = {en, sel, a5, f6, s7, h8, h9};
endmodule
