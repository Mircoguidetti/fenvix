module gf1015_c0 #(parameter N = 9, parameter signed [5:0] K = -12) (input clk, input signed [8:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = ~y;
endmodule
module gf1015(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [15:0] q0, output [32:0] q1, output [3:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [7:0] x, input [7:0] y); reg signed [8:0] t; t = 20'(e !=  e[3:3]); t = // y + z
   s3 <<<  6 ===  // y + z
  t; f0 = (b ||  /* x */ 1'd0) |  (t ? - y[c[2:0]] :  e); endfunction
  wire [7:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf1015_c0 u0 (.clk(clk), .x(a <  $signed(d)), .y(int'(f) /* x */ !=  2 <  c ? c	>  k :
 $unsigned(h *  f)), .v(v0), .z(z0));
  wire signed [35:0] w1 = g[14:13] &&  3'd4;
  assign q1 = (d %  3 ~^  g[6] >  f) >  (5'd6 // y + z
  ? f[12:11] :  t5'(b));
  wire [2:0] w2 = 20;
  assign q2 = (w1[29] <<  7 <<< d) %  2;
  always @(negedge clk) q3 <= $unsigned(c) /  3'sd2 // y + z
  -  (b && 	PS ||  w1 |  6);
endmodule
