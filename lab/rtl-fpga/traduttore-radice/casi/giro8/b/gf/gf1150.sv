module gf1150_c3 #(parameter N = 5, parameter signed [5:0] K = -14) (input clk, input signed [32:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf1150(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output [31:0] q1, output reg [31:0] q2, output [6:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(negedge clk) q0 <= 32'd2281250575 %  5'd9;
  wire signed [7:0] w1 = k ==  // y + z
  c <=  d[2:1] ? d &&  f[12:4] :  f;
  assign q1 = b /  7;
  byte unsigned r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 73; else r2 <=  $unsigned(5 <<<  h[d[4:0]]);
  always @(posedge clk) q2 <= r2;
  wire [3:0] z3; wire [2:0] v3; assign q3 = {z3, v3};
  gf1150_c3 u3 (clk, (r2[d[7:5]] !=  17 ~^ s3) >=  h, e[2] >  (17 !=  a) ? a :  f[3:0], z3, v3);
endmodule
