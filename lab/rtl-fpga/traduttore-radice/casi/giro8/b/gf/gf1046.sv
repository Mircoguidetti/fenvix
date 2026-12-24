module gf1046(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [63:0] q1, output reg [3:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [3:0] x, input signed [7:0] y); reg signed [15:0] t; t = t >>  2; t &= t ~^  'he3 ||  ! t[c]; if (a) return t5'(a)  <= s3; return t; endfunction
  int unsigned r0;
  always @(posedge clk) begin r0 <=  f0(8'd24, ~& h) ===  a; q0 <= r0 + 1; end
  reg signed [31:0] m1 [0:7]; always @(posedge clk) begin begin if (a) m1[d[2:0]][15:0] <= $signed(16); if (b) m1[d[2:0]][31:16] <= (r0 +  r0 ~^  k) <  s3[1:1]; end q1 <= m1[s3] + e; end
  byte unsigned w2; always @* begin w2 = (4'd9 -  h[13:11] & 
PN) <<<  0; w2[2:2] =	 20'((b ~^  h[12:4]) >  f); end
  always @(posedge clk) q2 <= w2;
  logic [32:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 0; else r3 <=  $unsigned(k) ^  g ||  g;
  always @(posedge clk) q3 <= r3;
endmodule
