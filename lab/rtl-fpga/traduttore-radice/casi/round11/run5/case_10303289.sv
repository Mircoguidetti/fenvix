
module case_10303289(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [6:0] p);
  reg [5:0] q1 = 6'd5;
  always @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 6'd0; else q1 <= q1;
  reg [5:0] \q2.b ; always @(posedge clk) \q2.b  <= d;
  wire h3, h4;
  assign h3 = en & h4;
  assign h4 = sel | h3;
  reg [5:0] q5 = 6'd5;
  always @(posedge clk) if (h4) q5 <= (e - 6'd63);
  reg f6 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f6 <= 1; else f6 <= (~en);
  wire b7 = h4;
  reg [5:0] q8 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) q8 <= 6'd0; else q8 <= $sampled((d & d));
  wire s9 = clk2 | h4;
  wire [5:0] t10 [0:7]; assign t10[0] = d; assign t10[1] = q5; assign t10[2] = \q2.b ; assign t10[3] = e; assign t10[4] = q8; assign t10[5] = q1; assign t10[6] = \q2.b ; assign t10[7] = d;
  reg [5:0] q11; always @(posedge clk2) q11 <= t10[(((q5 + d)) / 6) % 4];
  reg [5:0] q12;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q12 <= 6'd0; else q12 <= q12;
  assign o = {q1, \q2.b , q5, q8, q11, q12}; assign p = {en, sel, h3, h4, f6, b7, s9};
endmodule
