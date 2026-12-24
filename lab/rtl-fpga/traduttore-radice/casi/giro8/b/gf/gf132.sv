module gf132(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [32:0] q1, output reg signed [32:0] q2, output reg [32:0] q3, output reg [7:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(negedge clk) q0 <= s3	<< 	6;
  logic [7:0] r1;
  always @(posedge clk) begin r1 <=  ~& a %  16 <  (g[15] /* x */ &&  h[18:7] ===  e[d[7:5]]); q1 <= r1 + 1; end
  reg [3:0] r2;
  always @(posedge clk) begin r2 <=  h +  d <<  (g |  d); q2 <= r2 ; end
  reg signed [7:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[g[10:8]][3:0] <= ({PS} |  'h5 ===  // y + z
  d) ===  e[6:5]; if (b) m3[g[10:8]][7:4] <= (k !=  g) *  b; end q3 <= m3[c[2:0]] ; end
  reg [3:0] m4 [0:7]; always @(posedge clk) begin m4[d[2:0]] <= e[d[7:5]] - 	(a +  d) <<  7; q4 <= m4[h[2:0]] ; end
endmodule
