module gf1041(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [31:0] q1, output reg [7:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [30:0] r0;
  always @(posedge clk) begin begin if (b >=  $unsigned(k >>  8)) begin begin if (-  (~^a)) begin r0 <=  a &  $signed(c) ~^  h; r0 <=  -(s3[2:1]>>>  3 ? e  ^  // y + z
  5 :  4'(5'd0)); end end end else begin r0 <=  (32'b10010010011010100010101111111010 ? h[29:25] :  h >>  e) ||  g; end end q0 <= r0 ; end
  reg signed [31:0] m1 [0:7]; always @(posedge clk) begin begin if (a) m1[g[10:8]][15:0] <= (s3 ===  s3[1:1] ? b :
       k /  5) <= 	(a>=  a); if (b) m1[g[10:8]][31:16] <= c; end q1 <= m1[s3] * d; end
  integer r2;
  always @(posedge clk) begin r2[30:13] <=  9'd38 <<<  (b ===  g <  9'd323); q2 <= r2 + 1; end
  byte r3;
  always @(posedge clk) begin r3 <=  (12 &&  // y + z
  a) >  e[d[7:5]] ===  h[12:6]; q3 <= r3 ^ d; end
endmodule
