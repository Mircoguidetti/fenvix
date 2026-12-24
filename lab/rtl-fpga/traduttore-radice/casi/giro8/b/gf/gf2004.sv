module gf2004_c1 #(parameter N = 6, parameter signed [5:0] K = 15) (input clk, input signed [3:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = ~y;
endmodule
module gf2004(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output [11:0] q1, output [32:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [31:0] m0 [0:7]; always @(posedge clk) begin if (h[27] ^ 
      s3) m0[g[10:8]] <= h[c +: 3]; q0 <= m0[c[2:0]] + e; end
  wire [3:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf2004_c1 #(30) u1 (clk, f, g[12:5] ===  k ? {f, 3'(h	<<<  7), b} :  PI <<  4, z1, v1);
  wire [35:0] w2 = g[13] ==  (d[4] <<  0) -  f;
  assign q2 = (s3 ? {e} :  s3 |   c) ? 9'(c) :  d[2] >>>  9 >= 	s3[0:0];
  reg [31:0] m3 [0:7]; always @(posedge clk) begin m3[g[10:8]] <= + a <<  4 &&  s3; q3 <= m3[s3] ; end
endmodule
