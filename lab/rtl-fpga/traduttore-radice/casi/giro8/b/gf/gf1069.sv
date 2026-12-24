module gf1069(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [12:0] q1, output reg [0:0] q2, output signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [15:0] t0_0 = b + 
      '1; automatic int unsigned t0_1 = s3[2:2]; automatic logic [32:0] t0_2 = c; t0_1[c[1:0] +: 4] =  s3[1] | {c}; t0_2[20:14] =  20'(h ? 3'sh5 :  a); q0 <= c >=  t0_2 ~^  (t0_1	^ 
'h2) ; end
  reg [31:0] m1 [0:7]; always @(posedge clk) begin begin if (a) m1[g[10:8]][15:0] <= d /* x */ -  b ==  ^ f; if (b) m1[g[10:8]][31:16] <= $signed(b | 	b) >=  (c >  h[31]); end q1 <= m1[c[2:0]] * d; end
  always @(negedge clk) q2 <= s3 ^~  a;
  wire signed [2:0] w3 = 4 ? (h ===  d)
*  e :  ~ 19;
  assign q3 = (c <=  b &&  {3{d[5:2]}})>=  ^ (c /* x */ -  k);
endmodule
