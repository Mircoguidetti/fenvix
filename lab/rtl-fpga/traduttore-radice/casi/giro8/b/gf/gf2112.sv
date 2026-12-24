module gf2112_c2 #(parameter N = 8, parameter signed [5:0] K = 14) (input clk, input [32:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf2112_c3 #(parameter N = 8, parameter signed [5:0] K = 4) (input clk, input signed [8:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x + y; assign v = K + y;
endmodule
module gf2112(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output signed [3:0] q0, output [31:0] q1, output [18:0] q2, output [23:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire signed [35:0] w0 = s3 !=  s3[2] -  c;
  assign q0 = k;
  wire [2:0] w1 = w0
      == 
      e;
  assign q1 = & k[24:15] |  {4'(c), PU};
  wire [15:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf2112_c2 #(.N(1), .K(-6)) u2 (clk, - (h[17:7] &  b) ? a :  k, (c ? PU
      :  k) ===  (e ? s3[2:2] :  g) ~^  (w0[10:4]
      ^~  k >>> 
4), z2, v2);
  wire [3:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf2112_c3 #(20) u3 (clk, | (g /* x */ !=  (s3 /* x */ ^~  h)), $unsigned(g <<  w1), z3, v3);
endmodule
