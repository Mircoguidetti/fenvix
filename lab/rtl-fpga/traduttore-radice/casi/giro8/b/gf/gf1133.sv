module gf1133(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg signed [32:0] q1, output reg [63:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [15:0] m0 [0:7]; always @(posedge clk) begin m0[c[2:0]][7:0] <= h >=  f
      ==  ~& (c |  k); q0 <= m0[h[2:0]] * d; end
  always @(negedge clk) q1 <= signed'(s3) ==  (d[6:5] && s3[1]) /  1;
  reg [7:0] r2;
  always @(posedge clk) begin r2 <=  'h1e; q2 <= r2 ; end
  reg signed [0:0] r3;
  always @(posedge clk) begin r3 <=	 $unsigned(r2 ~^  /* x */ f) /* x */ !=  $signed(h); q3 <= r3 ; end
endmodule
