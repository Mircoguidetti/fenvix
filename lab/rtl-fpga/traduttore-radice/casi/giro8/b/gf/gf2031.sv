module gf2031(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [3:0] q1, output reg [32:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [30:0] r0 = 0;
  always @(posedge clk) begin r0 <=  a ? d :  s3; q0 <= r0 + 1; end
  always @(posedge clk) begin : b1 automatic logic signed [0:0] t1_0 = k +  f; automatic logic [15:0] t1_1 = a >=  (g ^  b) ||  $signed(+ s3[2:2]); begin if ($signed(b >  d)) begin t1_1 =  d; end else begin case (s3) -2: begin t1_0 <<= b >=  {12'(g &&  f[c +: 3])}; t1_1[d[1:0] +: 4] =  s3 |  a ===  f; end -2: begin case (d[7:5]) 4'd1, 1: begin t1_0 <<<= b ==  (b &&  {2{r0}}); end default: begin t1_1 *= (f ^~  t1_1[12]) !=  (k[16] ^ 	k[s3 +: 3]); end endcase t1_1 =  e !=  12; end 4'd3, 2: begin t1_1[3] =  t1_0; t1_1 -= f; end default: begin t1_1 =  ~| {g}; begin if (r0[c +: 1] &&  3) begin t1_0 =  k <=  b; end else begin t1_1 =  +
(c[3:3] >  b); end end end endcase begin if (({s3, PU} ||  d &  c) &  // y + z
  (r0 ~^  g)) begin case (c) -1: begin t1_0 =  r0; end 2: begin t1_1 >>>= s3; t1_1[8] += b; end default: begin t1_0 =  ~ f[s3 +: 1]; t1_1 =  $unsigned(e[6:5] >=  e[d[2:0] +: 4]) ===  (c[0]	? unsigned'(b) :  ^  s3); end endcase end else begin t1_1 =  h; t1_0 =  -  h[27:25]; end end end end t1_1[d[1:0] +: 1] *= (s3[2] <<  e[1] *  /* x */ k) -  r0; t1_1 >>>= b / 
      3'sd2; t1_1[3:1] =  signed'(e[5]); q1 <= h // y + z
  ==  r0 ===  // y + z
  r0 ; end
  reg [30:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PS; else begin if (r0 ||  b) begin begin if (g &  s3) begin r2 <=  d; begin if (g <<<  3) begin r2 <=  a ^  (b &&  b); r2 <=  f; end else begin r2 <=  b <<<  4; r2 <=   20'(~ (b	<<<  1)); end end end end end else begin begin if (^ (k[37:37]|| 	h) >=  // y + z
  17) begin r2[2] <=  (b &&   s3) +  (a  <<<  0) -  b; begin if (r0[d[2:0] +: 1] ===   g) begin r2 <=  {b} |  d; r2 <=  {7'(18 >  /* x */ s3
      ? $unsigned(a) :  a), g, PS}; end end end else begin r2 <=  (a <  e) >>  b | 
      g; r2[30] <=  e[0] // y + z
  >  (e[s3] | 
20) ==  s3[2:0]; end end r2 <=  e[5:1]; end end
  always @(posedge clk) q2 <= r2;
  shortint r3;
  always @(posedge clk) begin begin if ((r0 ||  r0[29]
<= 
      4'd14) &&  'h1 -  (c[3:3] >  b)) begin r3 <=  + ($unsigned(g[8:3])  ? 11 <<<  3 :  r2 /* x */ ===  b); begin if (~| (r2 ? c :  h) ===  e[5:4] >=  (a /* x */ | h)) begin begin if (f ? s3 >=   byte'(8'd18) :  c[c[1:0]] >=  r0[s3 +: 4] ? d :  f) begin r3 <=  ~& b |  r0[27]; r3 <=  g ~^  (d ? a
|  1 :  a); end end end end end else begin case (s3) 7: begin begin r3[13:13] <=  - (r0[1] <<<  8 ^~ 
      {10'(e), 5'(s3)}); r3 <=  k // y + z
  -  - /* x */ d[6]; end begin r3[c[1:0] +: 2] <=  $unsigned(b) >>> 	0 ^~  (k[36:27] |  ~
h); r3[13:10] <= // y + z
   r2*  (r2 +  0 <<<  (s3 ? e :	 k)); end end 4'd4, 2: begin r3[13:3] <=	 - ((e == 
10) >  {3{a}}); r3 <=
       k &  s3 &  a /* x */ === 
      d; end 4'd11, 2: begin begin r3[13:2] <=  + b; r3[9:5] <=  (PS !=  c[c[1:0]]) /* x */ <<<  3 &&  k *  'h7f063340; r3 <=  $unsigned((b <=  e) % 
      16); end r3[0:0] <=  r2; end default ; endcase end end q3 <= r3 ^ d; end
endmodule
