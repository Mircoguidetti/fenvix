module gf1134(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg [7:0] q1, output reg signed [7:0] q2, output reg signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [10:0] x, input signed [7:0] y); reg [4:0] t; t = (h >=  c[1:1])
%  2 / 	4'sd5; begin if ($signed(x)) begin begin if (d) begin t =  {2{b}}; end else begin case (c[1:0]) 3'd1, 1: begin t[2] =  x; t[3:2] =  k; end 2'd3: begin t =  ~ {10'(s3), s3}; t =  byte'(y) +  a; end 2'd1: begin t >>>= $signed(7); end default ; endcase begin if (x[s3 +: 2] ^~  t[3:1] |  d ===  4'd10) begin t <<<= y; t[4:4] += {f[5], k}; end end end end end end case (s3) 3'd1: begin t[3:3] >>>= x[c +: 4] ^~  {1{e}}; casez (c) 4: begin t[0:0] =  x	>=  (f[c +: 3] ||  c) |  (b ^ 
g ? a &  h :  y >  k); end 4'b??01: begin begin if (y) begin t =  f %  3'sd2; t =  c[0] %  3; end end end 4'b1??0: begin begin if ($signed(t5'(e))) begin t =  t ? (e ==  k) >=  (x[8:6] ==  g) :
 x &&  ! a; t =  {3'(f)} + h; end else begin t[3:2] =  (k	==  g) >>  0; t[3:2] =   b; end end t =  d * 
      (! f[12:5]  ? g :  t << 5); end 4'b00?1: begin begin t ^= PN /* x */ +  13 >>>  b /  2; t =  $signed(d
*  $unsigned(h[g[4:0]])); t >>= {PS, 11'(f <=  e[2]), h}; end begin if (c <  ((k ? b :  t) ~^  g)) begin t =  f	+  f; t[4] =  (y &  c) >=  - (x[8:4] ||  g[11:3]); end else begin t =  x~^  c; t[3:3] =	 y[a +: 1]; end end end default ; endcase end 4: begin t[4:4] =  s3 ~^ 	(h[29:16] /* x */ %  5'd9 |  (f |  b)); end endcase begin if (33'd8392277404 +  c) begin t <<<= s3
^  x ^~  (b ~^  s3[2:2] +  a); t =  - (^ x) ^~  {k, k[35:26], g[d[3:0]]}; end else begin t =  (9'(9'sh161) <=  32'shbe9e269e) /  4; end end f0 = s3 <  1'd1 &  f |  b < 
'heb ==  g // y + z
  <<  4; endfunction
  reg [31:0] m0 [0:7]; always @(posedge clk) begin m0[c[2:0]] <= 2'd1 >=  {PU, 7'(e[7:1])}; q0 <= m0[c[2:0]] * d; end
  always @(posedge clk) begin : b1 automatic logic [11:0] t1_0 = d[c[2:0]] %  8; automatic logic [15:0] t1_1 = k[24:24]; automatic logic signed [32:0] t1_2 = a <<<  k; t1_1 =  & d; casez (c[1:0]) 2'b??: begin t1_2[3] =  (t1_2 |  k) >  k ~^  14; casex (d[7:5]) default ; 3'd5: begin begin if (c[c[1:0]]
<  s3 ^~  {e}) begin t1_1 -= s3[2] ||  int'(b) ==  (8'd193 !=  e); end end begin if (d) begin t1_0 =  ^ (h >>  7 ? 19 :  {k, 2'(d)}); t1_0 *= s3; end else begin t1_1[15:14] =  h[s3 +: 3] /  8 / 
      4'sd5; end end end 4'd0, 1: begin begin t1_1[12:2] =  $unsigned('h1c); t1_0 >>>= ~& $signed(t1_1 %  3'sd2); t1_0 =  & (4'sh6 ~^  t1_0); end end 3'b?00: begin begin t1_2 =  t1_1; t1_0 =   t1_1
      -  g; t1_0 = // y + z
   ~ (~& f[c +: 2]); end end endcase end 2'd0: begin case (c[1:0]) 3'd5, 1: begin t1_1[11:10] |= 8'd25 ~^  ^ f >  + t1_2[30:8]; t1_1[10:5] <<= ^ b; end default ; endcase t1_2[31:16] =  {d}; end 2'b10: begin t1_1 =  e
      +  $unsigned(d) ^  d %  5; end endcase begin if (4'(t1_1 <<<  7) ^  unsigned'(k)) begin t1_2[c[1:0] +: 1] =  k || 
signed'(t1_1) >>  7; end else begin begin if ((t1_1 ? s3 :  4'sh5) >>>  1) begin t1_2 =  k[9:6]; end else begin t1_0 =  (a ===  b +   k[a +: 3])  + k[3]; t1_1 |= | (- t1_1 ? t1_2 :  d >  a); end end end end t1_1 <<= ~| g; q1 <= (PS >>  4? PI :  t1_2) <<<  2 ; end
  reg [69:0] w2; always_comb begin w2 = g; begin if (s3 /  7) begin w2 <<= b; w2[62:60] += b ~^  w2; end else begin w2 =  k -  (s3 ? d[2:1]  :  s3); begin if (b) begin begin w2[d[1:0] +: 2] =  b; w2[d[1:0] +: 2] =  a
      %  2; end w2[47:46] ^= 'h4; end end end end w2 += ($unsigned(PS)&  s3[2:1]) *  k; end
  always @(posedge clk) q2 <= w2;
  always @(posedge clk) begin : b3 automatic logic signed [3:0] t3_0 = s3 %  5; begin if (s3) begin casex ({a, b})  2'b?x: begin begin if (h) begin t3_0 =  {k, d, b}; end else begin t3_0 =  f >=  (b |  g[9] ^  // y + z
  k); t3_0 ^= s3; end end end -1: begin case (d[7:5]) default ; 3'd4: begin t3_0[0] *= $signed(t3_0) &  h[25:21] * 
      {11'(4'd8), k}; t3_0[1:0] ^= $signed(b); end 6: begin t3_0[3] += (e ==  a <<<  8) <<<  2; end endcase end -1: begin begin if (t3_0 ||  9'sh25) begin t3_0 =  | b; t3_0[1] =  g >>>  8; end end begin if (a) begin t3_0 =  k[38:32] >  b >=  g ==  s3; end end end endcase begin if (f[10:4] <  w2 ===  t5'(c)) begin t3_0 =  ~ a +  (s3 +  w2) >>  6; begin if ((c
===  k) % 
      8) begin t3_0 |= a ==  a; t3_0[2:0] =  ((h
      ? s3 :  PU) &  s3) >>>  6; end else begin t3_0 <<= (t3_0[2] *  a // y + z
  ? w2 :  2) /* x */ ^  (f[c +: 1] <<  0) + t3_0[0]; end end end end end else begin t3_0[1:0] |= b >  f *  b |  (b ? c[2] :  d[3]); t3_0[3:0] =  (a ^  e) +  b &  ('h5b ~^   s3); end end begin if ((w2 >>>  2) // y + z
  +  | (h ? c :  5'd5)) begin begin if ($unsigned(h ? 14 *  h[g[4:0]] :  w2)) begin casex (c[1:0]) 2'b1x: begin t3_0 =  ^ /* x */ {2'(f[7:5])} ? w2 :  b ||  a; t3_0 <<<= {c, PS} |  s3-  d[5:1]; end default: begin t3_0[3:0] =  b &&  c; end endcase case ({a, b}) -2: begin t3_0 >>>= e <  c; end 2'd0: begin t3_0[3:2] =  5'b1111 ^~  w2 /  3 <  (a <  33'b111001001001101101001111000100001); t3_0 =  e[5:5]; end endcase end end t3_0 = (b *  e[d[7:5]] ^~  f[c +: 1]) !=  (k &&  f &  a); end end q3 <= d  !=  w2 ===  17 *  (w2 <  e[c +: 4]) ; end
endmodule
