module gf1079(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output [7:0] q1, output reg [12:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input signed [7:0] y); reg signed [4:0] t; t = + k[24:15]; begin if (((a ^  k) <<< 
d) %  5'd9) begin begin if (b /  5'd9) begin t[2:1] =	 t5'({1{5'(e[5:5])}}); t[3:2] <<= d ===  4'(c); end end end else begin begin begin t[1] += (f -  x &   (t[4:4]? k :  e[1])) -  4'b10 *  x; end t >>>= ~|
f[s3 +: 4]; end t =  f <  'h26 ? x[3:0] +  d	>  b :  b; end end f0 = g[13:11]; endfunction
  reg [31:0] m0 [0:7]; always @(posedge clk) begin m0[g[10:8]] <= (32'd1566029368 ==  10) < 	f0(g, b) ===  f; q0 <= m0[s3] + e; end
  wire signed [7:0] w1 = f <<<  8;
  assign q1 = g;
  always @(posedge clk) begin : b2 automatic byte unsigned t2_0 = {s3, h, PU} ? f :  g ^  h[14:7] ^~   c; automatic logic [0:0] t2_1 = {5'(c)}; casex (s3) 3'b00x: begin begin if ({3{3'(h <<<  (w1[1:0] >>  /* x */ k))}}) begin case (e[1:0] + 1) 3: begin t2_0[c[1:0] +: 2] =  e %  /* x */ 16 ? ~^ a ~^  e :  b; end default: begin t2_0 -= ~& e / 
7 <  f0(t2_1, t2_0); t2_0 ^= (k >  e) <<<  t2_0; end endcase end else begin begin if (~| (s3 >>  7) +  (byte'(t2_1) ||  'h7)) begin t2_0 >>>= 9'd442  /  5 >=  {w1[a +: 4], g, t2_0[5:2]}; end else begin t2_1 |= (g !=  '1	? c :  k) -  f0(8'b111011 ==  b, w1 *  f[12:3]); t2_1 >>= ({a}  >=  w1
      <<  3) <<<  g; end end begin t2_0[6:6] =  t2_0 ^~  f0(t2_1, b) | 
      w1[0]; t2_1 &= k |  b; end end end casex (e[1:0] + 1) 4: begin begin if (h >> 
5) begin t2_0 |= {3'('h0), d}; end else begin t2_0 =  5'd31; end end end 2: begin case (e[1:0] + 1) 1: begin t2_0 =  t2_1 /  3'sd2; end 1: begin t2_0[c[1:0] +: 3] =  (PI ? ~| t2_1 :
       e) <  f[12:9]; t2_1 =  t5'(e[s3]); end default: begin t2_0 += {PS}; end endcase t2_1 =  t2_1 >>>  k[38:32] |   (g[c] ? d :  w1) >=  f[4:2]; end 4: begin t2_0 =  h >>  9; t2_1 |= t2_0 <  (d[5:0] <  w1)	? f0(h, 7) &&  h :  s3 >=  (e
      ||  s3[1:0]); end 1: begin begin if (e
<= 
k[a +: 1]) begin t2_1 =  s3	&&  (h |  g) - 
      t2_1; t2_0[6:6] =
 - (b <<  6); end else begin t2_0[4:0] =  {t2_0, PU, 8'(f)}; t2_1 =  {PS}; end end t2_0[6] += g; end default ; endcase end 3'bxxx: begin casez (c) 6: begin t2_0[5:4] >>= k // y + z
  <=  c; t2_1 <<<= $signed(k); end 4'b1010: begin t2_0[4:4] =  a; begin t2_0[6:5] =  $signed(d[5:5] > 
      33'sh1bab6a5ff); end end endcase end 3'b110: begin t2_0 =	 $unsigned(b // y + z
  &  (w1 ~^  a)); end default: begin t2_0 ^= ~&  (h[27:13]
      &  // y + z
  s3 -  // y + z
  s3[2:0]); begin t2_0 =  t2_1 -  a >>>  0 &  (t2_1 ~^ 
(g ? c :  b)); end end endcase begin if (k[d[2:0] +: 1] &&  (k ||  k)) begin t2_0 = g -  t2_1 <<  4; end else begin t2_0[4:1] =  d[6:6] !=  $unsigned(t2_1) ===  // y + z
  g[d[2:0] +: 4]; end end begin if (w1[7:6]) begin begin if ((d ? '0 ~^  a :  e) ~^  (w1 ==  t2_0[7:4]) >=  (e ? f :
       f)) begin t2_0[c[1:0] +: 2] -= 1 <  t2_1 !=  h <<<  /* x */ 0 ? w1 ? + s3 :	 w1 : // y + z
   b; end end begin t2_0 *= f[12:12] /  7; t2_0[7:5] += (t2_0&  t2_1) >  /* x */ f[12:12] <<  4; end end else begin begin if ($signed(b)) begin begin if (c ===  /* x */ k ^~   (e[s3]
      ^~  t2_1 ||  3'sh6)) begin t2_1 -= ($unsigned(s3) <=  (g ~^  e)) +  (b >=  (e >=  g)); end end t2_1 =  - // y + z
  b; end else begin t2_1 =  t2_1 +  (d ^  w1 ==  t2_0); begin if (e) begin t2_0[d[1:0] +: 4] =  ((f ? t2_1 :  e[6:5]) |  b) ^~  (f &  f ~^  a >=  /* x */ 11); t2_1 += c; end else begin t2_1 <<<= {PS, s3, w1[2:0]}
&  (h &  t2_0[s3]) >=  a; t2_0[6:1] <<<= f[11:11]; end end end end end end t2_0 ^= f0(f // y + z
  ~^  k[a +: 4], 8'sh81) ^~ 	c[3:2]; q2 <= {5'(7), s3, c} ; end
  t5 r3;
  always @(posedge clk) begin r3 <= /* x */  d; q3 <= r3 ; end
endmodule
