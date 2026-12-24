module gf1080(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [0:0] q0, output reg signed [7:0] q1, output reg signed [12:0] q2, output reg signed [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [2:0] r0;
  always @(posedge clk) begin r0 <=  (g / 	3'sd2 >  k) <<< 	2; q0 <= r0 ; end
  logic signed [32:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else r1 <=  ! ($signed(b) ==  a);
  always @(posedge clk) q1 <= r1;
  int r2 = 0;
  always @(posedge clk) begin r2 <=  g[15:14] >>>  4; q2 <= r2 ; end
  integer r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 68; else begin if (~& (e ? 8'shc8 :  16'sh223a) %  1) begin begin begin if ((h ? s3 :  r2)==  unsigned'(r1[c +: 4]) !=  // y + z
  (b &&  1'sh1)) begin r3[25] <=  (r2 %  5'd9 &  s3) %  2; end else begin r3[31:5] <=  ('h4 ||  r2) ==  $signed(c /* x */ %  3); r3[0] <=  9'(- 11 >  (33'sh926324f1 ^~  e)); end end end r3 <= | f; end else begin r3 <=  $unsigned(b); r3 <=	 (d ||  /* x */ f) <<  f[12:11]; end end
  always @(posedge clk) q3 <= r3;
endmodule
