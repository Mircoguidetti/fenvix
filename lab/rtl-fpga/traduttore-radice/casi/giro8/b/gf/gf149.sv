module gf149_c0 #(parameter N = 3, parameter signed [5:0] K = -14) (input clk, input [32:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf149(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [6:0] q0, output reg [63:0] q1, output reg signed [12:0] q2, output reg [3:0] q3, output reg [63:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [10:0] x, input [2:0] y); reg [15:0] t; t = & d; t[12:8] += a; f0 = - s3; endfunction
  wire [3:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf149_c0 u0 (.clk(clk), .x(f), .y(k[d[2:0] +: 3] /  5'd9), .v(v0), .z(z0));
  logic signed [69:0] r1 = 0;
  always @(posedge clk) begin r1 <=  $signed(h) ^~  (f ? f :  20); q1 <= r1 + 1; end
  reg [32:0] r2;
  always @(posedge clk) begin r2[c[1:0] +: 4] <=  k ||  h; q2 <= r2 ; end
  reg signed [3:0] m3 [0:7]; always @(posedge clk) begin m3[g[10:8]] <= a ==  (g[15:15] ~^  (a |  0)); q3 <= m3[c[2:0]] ; end
  logic signed [2:0] r4; always @(posedge clk or negedge rst_n) if (~rst_n) r4 <= 0; else r4 <=  b
<=  a;
  always @(posedge clk) q4 <= r4;
endmodule
