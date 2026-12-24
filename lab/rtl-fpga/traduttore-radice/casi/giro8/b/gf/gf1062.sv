module gf1062_c0 #(parameter N = 4, parameter signed [5:0] K = 16) (input clk, input signed [7:0] x, input [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y - x;
endmodule
module gf1062(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [35:0] q0, output reg [32:0] q1, output reg [31:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [10:0] x, input signed [7:0] y); reg [4:0] t; t = $unsigned(k ||  s3) % 5'd9; t =  d -  // y + z
  s3[1] /  4'sd5 >>  /* x */ 4; if (~& (s3  +  b) && 	a) return ({d[7:5], t[3], b} <<  (f[11:8] ^   a)) /  1; return t; endfunction
  function automatic [7:0] f1(input signed [7:0] x, input [7:0] y); reg [4:0] t; t = t; begin if (s3[0]) begin begin t >>>= s3; end t =  a; end else begin t =  s3; end end f1 = ('h0 >=  c)+  (d[6] ==  t) ~^  ((c ? PI :  y[s3]) ? g[15:15] ? y // y + z
  :  x :  b); endfunction
  wire [15:0] z0; wire [19:0] v0; assign q0 = {z0, v0};
  gf1062_c0 u0 (.clk(clk), .x(int'(unsigned'(k))), .y(g[5]), .v(v0), .z(z0));
  logic signed [69:0] r1;
  always @(posedge clk) begin r1 <=  3'd1; q1 <= r1 + 1; end
  reg [31:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 37; else r2 <= /* x */  f <<  1  <=  $unsigned(e);
  always @(posedge clk) q2 <= r2;
  always @(posedge clk) begin : b3 automatic logic signed [31:0] t3_0 = (~ h ==  b) >>>  g; automatic logic signed [31:0] t3_1 = h ~^  a; automatic logic signed [2:0] t3_2 = b +  c -  /* x */ ($unsigned(r2[27:18]) ? a :  b); t3_0 =  9 <<<  9 <<<   7; t3_2 -= b >=  e // y + z
  >>  e; q3 <= 6 <=  (t3_2 // y + z
  ===  6 <<< 7) ; end
endmodule
