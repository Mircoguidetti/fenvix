module gf2030(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [3:0] q1, output reg [32:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic shortint t0_0 = ^ (~ g); t0_0[c[1:0] +: 2] =	 a; t0_0[d[1:0] +: 2] =  $signed(20) %  5; casex (s3) 7: begin begin t0_0 |= $unsigned(s3 +  t0_0[9:9]) ? a :  s3; end begin if (s3) begin t0_0 =  $unsigned(a); end end end endcase q0 <= s3 <  h[18:3] ; end
  reg [0:0] r1 = 1;
  always @(posedge clk) begin begin r1 <=  g ~^  g; r1 <=  $unsigned(a <<<   8'sh7a <<  6); end q1 <= r1 ^ d; end
  bit signed [9:0] r2;
  always @(posedge clk) begin begin if ($unsigned(& (PN /  3'sd2))) begin r2[0] <=  4'sha; r2[1] <=  - k >=  (b <  (a !=  /* x */ h)); end end q2 <= r2 ^ d; end
  int r3;
  always @(posedge clk) begin r3 <=  (c ^~ 
      a)==  - (b == 	g); q3 <= r3 ^ d; end
endmodule
