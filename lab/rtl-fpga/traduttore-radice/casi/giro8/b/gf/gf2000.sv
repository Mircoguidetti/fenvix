module gf2000_c2 #(parameter N = 5, parameter signed [5:0] K = 7) (input clk, input signed [8:0] x, input signed [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y - x;
endmodule
module gf2000_c3 #(parameter N = 9, parameter signed [5:0] K = -18) (input clk, input signed [32:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf2000(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [7:0] q0, output reg signed [12:0] q1, output [27:0] q2, output [18:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [7:0] w0 = | ((s3^~   c)  !=  b);
  assign q0 = $unsigned(s3[2:0]);
  reg [7:0] m1 [0:7]; always @(posedge clk) begin m1[c[2:0]][3:0] <= {f, g} ^  (8'd39 <  k[39:29]) %  7; q1 <= m1[c[2:0]] * d; end
  wire [7:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf2000_c2 #(.N(11), .K(-5)) u2 (.clk(clk), .x(c), .y({k[35:9], d[5:1], w0}), .v(v2), .z(z2));
  wire [15:0] z3; wire [2:0] v3; assign q3 = {z3, v3};
  gf2000_c3 #(11) u3 (clk, k ~^  g !=  (e[1:0] ? 8'd110 :  k[33:22]), h %  5 >  (w0[7:0] /* x */ &  a) &&  s3, z3, v3);
endmodule
