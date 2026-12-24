module gf1145_c2 #(parameter N = 9, parameter signed [5:0] K = 6) (input clk, input [8:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf1145(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [12:0] q1, output [18:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  t5 w0; always @* begin w0 = h &  /* x */ g |  {b}; w0[0] =  {b, f}; end
  always @(posedge clk) q0 <= w0;
  always @(negedge clk) q1 <= (4 &&  e[s3 +: 1] ? f :  s3) ==  {4{f}};
  wire [15:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf1145_c2 #(.N(8), .K(-9)) u2 (clk, {4{g}}, g +  ~
f ? a :  g ==  c ? b :  k[39:37], z2, v2);
  logic [15:0] w3; always @* begin w3 = - signed'(s3); w3 |= (s3 <  d)
*  h; end
  always @(posedge clk) q3 <= w3;
endmodule
