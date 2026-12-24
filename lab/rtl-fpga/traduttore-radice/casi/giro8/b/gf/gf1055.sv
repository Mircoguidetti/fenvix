module gf1055_c2 #(parameter N = 4, parameter signed [5:0] K = 20) (input clk, input signed [32:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = y >>> 1;
endmodule
module gf1055(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [32:0] q0, output reg [12:0] q1, output [15:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg signed [0:0] r0;
  always @(posedge clk) begin r0 <=  (g[13:13]  |  & e) <<  6; q0 <= r0 ; end
  always @(posedge clk) begin : b1 automatic logic signed [3:0] t1_0 = ^ d +  (b <<<  0); begin t1_0 >>= {9'(~| 3'd1)} /  2; end t1_0 =  | (unsigned'(a) -  f[10:2]); q1 <= b !=  (k >  b ^~  14) ; end
  wire [7:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf1055_c2 u2 (clk, ~
      (h /  8 ? d :  c ^  r0), ~ (+ h), z2, v2);
  always @(negedge clk) q3 <= ~ e[d[7:5]] /  5'd9 ||  $unsigned(c);
endmodule
