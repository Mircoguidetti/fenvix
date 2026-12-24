module gf2014(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg signed [12:0] q1, output reg [63:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [7:0] r0;
  always @(posedge clk) begin begin if ($signed(| (g<< 
      'h46))) begin casez (c) default ; 4'b0?01: begin begin if ((s3 ^  c) <<<  5) begin r0 <=  4'(b); r0[4] <=  (^1 ? d /* x */ :  PI) ===  d  <<<  7; end else begin r0[5:4] <=
 f |  b /* x */ ===  e |  h[28:26]; end end begin r0 <=  $signed(s3 >  a) ^  ($unsigned(11) |  ~ d[a +: 3]); r0 <=	 h <<<  7; r0 <=  ^ k %  4 <=  f[3:0]; end end 4'b1110: begin r0[2] <=  ~^ a; r0 <=  k ==  2'd2; end endcase begin if (h) begin casex (c) 4'b1x01: begin r0[4:1] <=  g[14:0]; end endcase begin if ((e[7:7] ^~  a) /  2) begin r0 <=  ~& c[c[1:0]]; r0 <=  + (s3 == 
(a ^~  k[s3 +: 2])); end else begin r0[7:4] <=  (d ^~  g -  c) *  (c ===  s3 <<<   0); end end end end end end q0 <= r0 ; end
  bit signed [9:0] r1 = 1;
  always @(posedge clk) begin r1 <=  (d ? s3 :  h[d[4:0]]) >  ~ d ||  f &  PS; q1 <= r1 + 1; end
  reg signed [31:0] m2 [0:7]; always @(posedge clk) begin begin if (a) m2[s3][15:0] <= (~& r1[d[2:0] +: 4] !=  (g ? c[1:1] // y + z
  :  s3[0:0])) -  (r0 |  g !=  d); if (b) m2[s3][31:16] <= ! (g ? k :  h)&  {9'(- a)}; end q2 <= m2[c[2:0]] ; end
  always @(posedge clk) begin : b3 automatic logic signed [0:0] t3_0 = + (h
==  d[6]); t3_0 =  ~ (s3 ~^  r0) <=  ((e ==  f) <=  $unsigned(d)); t3_0 =  r0 /* x */ <<  2 ~^  (e |  (f[10:9] ? t3_0 :  e)); q3 <= (k ? 3'sh5 // y + z
  >=  k[22:14] :  c ===  a) /  4 ; end
endmodule
