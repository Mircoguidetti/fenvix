module gf2108(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [12:0] q0, output reg [3:0] q1, output [31:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(negedge clk) q0 <= g[s3 +: 1] ===  b;
  reg [11:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else r1 <=  s3 <<<  0 ? ^ s3 :  d;
  always @(posedge clk) q1 <= r1;
  wire signed [35:0] w2 = {k, 8'({d, e[3:0]})};
  assign q2 = {c} &  r1;
  always @(posedge clk) begin : b3 automatic logic [7:0] t3_0 = e; begin if ((b <  h) %  4) begin t3_0 &= ~ (~  g[13:6] ^~  h[30:25]); t3_0 =  + ({PS, g, e} &&  g); end else begin begin if (^ (k /  7) ^  k[32:19]) begin t3_0[c[1:0] +: 4] =  - (! // y + z
  10) ? f[4] :	 - h; begin if (f) begin t3_0 >>>= a *  (t3_0 /  3'sd2); end end end else begin begin if ((g ? a %  7 :	 r1) +  /* x */ {4{w2}}) begin t3_0 <<<= g -  h; t3_0[4:0] =  h ? 16'sh22ae
      |  $unsigned(r1) :  a; end else begin t3_0 >>= r1>=  ((w2 ^  f) > 
h); t3_0 =  f; end end t3_0[2] =  f %  4'sd5; end end case (c[1:0]) -3: begin t3_0 -= ~^
(k ? t3_0 :  e[5:1]) <=  // y + z
  w2[a +: 1]; t3_0[7:0] =   - 9'b100; end 6: begin t3_0 <<= $unsigned(10 *  h); case (s3) -3: begin t3_0 =  b; end 3'd6: begin t3_0 =  & // y + z
  r1; t3_0 -= h // y + z
  ^ 
g; end default ; endcase end 2'd2: begin case (s3) -1: begin t3_0[3] |= 4; t3_0 |= $signed(a); end 3'd5: begin t3_0[7:6] =  ((h[22:15] &&  c) !=  s3) >>>  9; t3_0[7:7] =  r1[d[2:0] +: 1] ^~  d; end -1: begin t3_0[d[1:0] +: 1] =  (s3 <<<  5 >  8'd182 <<  w2) >>  // y + z
  3; t3_0 <<= $signed(g); end default: begin t3_0 ^= k >>  1; t3_0 =  - (k	<<  0); end endcase case (e[1:0] + 1) default: begin t3_0[2] =  4; end 1: begin t3_0[6:4] =  (PU &&  a) != 	(w2 ? d :  9) ? ('0 ? 19 :	 k) ===  f :  h ==  (a ? s3 :  r1); end endcase end -3: begin t3_0[5:4] *= {w2, 7'(b)}; begin if (e[6:6]) begin t3_0 =  9'd153; t3_0 =  -k; end end end endcase end end case (d[7:5]) -3: begin begin if (& t3_0[4:3]) begin t3_0 -= r1 /* x */ >>>  0; begin t3_0 =  w2; t3_0[4:3] =  {2'(w2), b} *  t3_0[s3]; end end end begin if ((h ||  e? g[9:9] :  signed'(f)) ? a :  $signed(d)) begin case (c) 5'd1, 2: begin t3_0 |= ((r1 ^~  b) /* x */ >>  4) -  (r1[3] ? f[a +: 3] *  /* x */ h:  d[7:7]
>>>  4); t3_0 =  g >>  0 ? (14 &&  /* x */ t3_0)
      ==  (d ? w2 :  t3_0) :  13 !=  c; end 5'd24, 0: begin t3_0[5:4] &= 6 &&  f  <<<  7 ^~  8; t3_0 =  ~ (b ==  r1) ? e :  {PS, f, s3}; end 5: begin t3_0[0:0] =   b *  a; t3_0[7:3] =
 33'd7185842600 ^  a; end default: begin t3_0 =  k[27:23]; t3_0 =  g[13:11] >=  g; end endcase end else begin casex (e[1:0] + 1) 4: begin t3_0 =  {h[28:23], PU}
|  g[13:3]
>>>  6 ? s3 :  w2 / 
      1; end 4: begin t3_0 |= t3_0 ? h :  {4{k}} ~^  4'd0; end 4: begin t3_0[6:0] <<<= b <<   9; t3_0[5:2] =	 e[6:4] !=  11; end default: begin t3_0[4] =  (k[35:10] /* x */ >  w2[c +: 3]) <<  9; t3_0 -= b; end endcase end end end 3: begin begin if (b) begin t3_0[5:0] =  r1 *  unsigned'('h26ecb449 ? e  :  d); end end end default: begin casez ({a, b}) -3: begin begin if ({PS}) begin t3_0[1:0] =  (r1 ^~  h[31]) /  5; t3_0[d[1:0] +: 4] =
       c	>>> 	0; end else begin t3_0 =  {4'(& (b >>  4)), c[3:3], d}; end end begin if ({f, e[7:3]} <<  9) begin t3_0[0] =  + f >  d ~^ 
      (h ~^  2'sh0) >=  b; t3_0 &= | '0 ~^  (2'd1 <  a &&  13); end else begin t3_0 <<<= e; end end end 2'b??: begin casex (c) 4'b111x: begin t3_0[6:6] *= e; t3_0[7:6] =  a; end endcase t3_0[0:0] =  ~& a; end 2'b?0: begin t3_0[6:5] =  | (s3 |  a); t3_0 =  unsigned'(c); end 2'b??: begin begin if (h[22:16] < 
      (f[10:9]<  h) >=  (5'sh13 ? f[a +: 1] :  ! k)) begin t3_0 =  k[36:28] ==  /* x */ 8'd68 ==   t3_0 ~^  h <  3'sh0; end else begin t3_0 =  b /* x */ >=  (g *  k[21] &&  ~& r1); t3_0 =
       s3; end end t3_0[2] =  a ^  d[5] >>  0; end endcase end endcase casez (d[7:5]) 3'b0?1: begin t3_0 =  a *  k ^  (c[3:3] ==  c) -  /* x */ {2{w2}}; end 4'd13, 0: begin t3_0 >>= k ? {PU, a} :  a; t3_0 <<= f >>  w2[1]; end 3'b000: begin case (s3) default ; 4: begin casex (c) 4'bxxx1: begin t3_0 =  $unsigned(f + 
| s3); end endcase casex (c[1:0]) default ; 2'bx?: begin t3_0 |= {h[a +: 3], g[c +: 3], 3'(~^ (!	r1[d[2:0] +: 2]))}; end 2'b?1: begin t3_0 &= ! d; t3_0[4:4] =  g[12:10] -  (d >>  3	? h  &  f[9:5] :  4'd3); end endcase end -1: begin t3_0[c[1:0] +: 2] =  2'sh1; case (d[7:5]) 1: begin t3_0 =  d /* x */ >>>  /* x */ + e; t3_0 =  33'sh676998a9  ? s3 :  c[c[1:0]]; end -3: begin t3_0 =  {3{7'(s3 <<<   2 >>>  5)}}; t3_0 =  a; end 3'd2: begin t3_0[d[1:0] +: 2] =  d; t3_0[4:2] =  t5'(d[c[2:0]])	&  a; end default: begin t3_0 = g[c] ? d :  unsigned'(f -  k[d[2:0] +: 4]); end endcase end 7: begin begin if (d[s3] >>  3) begin t3_0 =  f[11:9] ==  (d ||  // y + z
  3'b11); t3_0 = /* x */  ({1{5'(e)}} ? c // y + z
  ~^  5'd22 :  {k[31], PS, a})
||  (t3_0^  t3_0) > 	d; end end end -1: begin begin t3_0[3] &= (5'sh1d >=   a -  g[s3 +: 1]) /  7; t3_0[6:4] =  32'b1011011111110101101111111101101 ? f :  s3[1:1]; t3_0 ^= w2; end end endcase end default ; endcase q3 <= {1{PU}} ; end
endmodule
