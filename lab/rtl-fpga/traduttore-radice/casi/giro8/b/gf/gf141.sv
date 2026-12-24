module gf141(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [0:0] q1, output reg [31:0] q2, output reg [7:0] q3, output reg [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [31:0] m0 [0:7]; always @(posedge clk) begin if ({1'(^ (g ? e :  h)), h, h}) m0[s3] <= e  >  (d[c[2:0]] ? e : f) ^  32'sh9c797dea /  4; q0 <= m0[h[2:0]] + e; end
  reg [31:0] m1 [0:7]; always @(posedge clk) begin begin if (a) m1[d[2:0]][15:0] <= ~&  c; if (b) m1[d[2:0]][31:16] <= 0 <  | d; end q1 <= m1[h[2:0]] ; end
  reg signed [7:0] m2 [0:7]; always @(posedge clk) begin begin if (a) m2[g[10:8]][3:0] <= g[d[3:0]]; if (b) m2[g[10:8]][7:4] <= {c, c, k[38:31]}; end q2 <= m2[h[2:0]] >>> 1; end
  reg signed [7:0] m3 [0:7]; always @(posedge clk) begin if (d ||  $unsigned(12 & 	b)) m3[s3] <= (b ~^  a) <<  20 &  (f[0] ==  h[11:11]) -  c; q3 <= m3[s3] ; end
  logic [2:0] r4;
  always @(posedge clk) begin begin if (|	a *  (d +  s3)) begin r4[2] <=  {PU}; end end q4 <= r4 ; end
endmodule
