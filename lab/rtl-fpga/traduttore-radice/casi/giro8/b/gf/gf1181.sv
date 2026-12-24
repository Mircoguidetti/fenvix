module gf1181_c1 #(parameter N = 9, parameter signed [5:0] K = -10) (input clk, input [32:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = K + y;
endmodule
module gf1181(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output signed [63:0] q0, output [35:0] q1, output [32:0] q2, output [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire signed [35:0] w0 = h;
  assign q0 = signed'(d[7:2]<  a !=  {3{b}});
  wire [15:0] z1; wire [19:0] v1; assign q1 = {z1, v1};
  gf1181_c1 #(3) u1 (.clk(clk), .x(s3[2:2] !=  {1{PU}} ? w0[12] %  5'd9 :  f == 
      a), .y(e[1:0]), .v(v1), .z(z1));
  wire [35:0] w2 = b;
  assign q2 = (w0 <= 
e ||  e) ===  {3{10'(a)}};
  wire signed [35:0] w3 = s3[0] ^  (g |  // y + z
  w0) >>  1;
  assign q3 = $signed(a ^ 
      a >  14);
endmodule
