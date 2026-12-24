module gf1061(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output reg signed [0:0] q1, output reg [12:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [7:0] m0 [0:7]; always @(posedge clk) begin if (c /  /* x */ 4) m0[s3] <= f ==  k[d[2:0] +: 4] >>  6 ~^ 
a /* x */ %  4'sd5; q0 <= m0[h[2:0]] * d; end
  reg [15:0] m1 [0:7]; always @(posedge clk) begin if (h ^  d) m1[s3] <= b > 
(g ? $unsigned(f) :  'hce); q1 <= m1[h[2:0]] >>> 1; end
  always @(negedge clk) q2 <= k <<  6 ? c :  $unsigned(k) *  (g <<  7);
  logic [6:0] r3;
  always @(posedge clk) begin r3 <=  ~^	e; q3 <= r3 ^ d; end
endmodule
