
module case_10302469(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [5:0] p);
  wire h1, h2;
  assign h1 = (e[0] | ((~sel) & (sel & e[0]))) & h2;
  assign h2 = en | h1;
  wire [5:0] t3 [0:7]; assign t3[0] = d; assign t3[1] = d; assign t3[2] = d; assign t3[3] = e; assign t3[4] = e; assign t3[5] = d; assign t3[6] = d; assign t3[7] = e;
  wire [5:0] q4 = t3[((((d[4] ? e : d)) / 4) % 2) & 7];
  reg [5:0] q5;
  always_ff @(posedge clk2 iff h1) if (((~h1) ^ d[1])) q5 <= (q4 & e); else q5 <= d;
  wire [3:0] k6;
  assign k6[1] = (~h2) | k6[0];
  assign k6[0] = sel & (~h2);
  assign k6[2] = sel | k6[1];
  assign k6[3] = h1 | k6[2];
  wire [5:0] w7 = (q4 ^ 6'd5);
  wire [5:0] t8 [0:7]; assign t8[0] = w7; assign t8[1] = d; assign t8[2] = q5; assign t8[3] = w7; assign t8[4] = q4; assign t8[5] = d; assign t8[6] = d; assign t8[7] = d;
  reg [5:0] q9; always @(posedge clk) q9 <= t8[(((q4) / 4) % 2) & 7];
  reg [5:0] q10 = 6'd63;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q10 <= d; else if ((~sel)) q10 <= q10;
  assign o = {q4, q5, w7, q9, q10}; assign p = {en, sel, h1, h2, k6[1], k6[3]};
endmodule
