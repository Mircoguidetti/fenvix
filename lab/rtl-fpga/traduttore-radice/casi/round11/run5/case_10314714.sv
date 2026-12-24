
module case_10314714(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [7:0] p);
  wire h1, h2;
  assign h1 = sel & h2;
  assign h2 = en | h1;
  reg [5:0] t3; always @(posedge clk) t3 = (h2 ? t3 : e);
  wire [3:0] k4;
  assign k4[2] = sel ^ k4[1];
  assign k4[0] = (~h2) ^ d[2];
  assign k4[3] = h1 ^ k4[2];
  assign k4[1] = e[1] ^ k4[0];
  reg [5:0] q5;
  always @(posedge clk or negedge rst_n) if (!rst_n) q5 <= 6'd5; else if (!rst_n) q5 <= 6'd5; else if (k4[3]) q5 <= (e - 6'd0);
  reg f6 = 0; always @(negedge clk) f6 <= d[4];
  reg [5:0] q7 = 0; always @(posedge clk) q7 <= $sampled((t3 & d));
  reg hold9; always @* if (!clk) hold9 = k4[3]; wire gclk8 = clk & hold9;
  reg [5:0] q10 = 0; always @(posedge clk) if ($changed((d + 6'h2a))) q10 <= (h2 ? q7 : q7);
  reg a11 = 0; always @(posedge clk) a11 = ~a11;
  reg [5:0] q12 = 6'd63;
  always @(negedge clk or negedge rst_n) if (!rst_n) q12 <= t3; else if (e[4]) q12 <= q12;
  assign o = {t3, q5, q7, q10, q12}; assign p = {en, sel, h1, h2, k4[1], k4[3], f6, a11};
endmodule
