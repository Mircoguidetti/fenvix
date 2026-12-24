module gf1008(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [63:0] q1, output reg [32:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [3:0] x, input signed [7:0] y); reg [4:0] t; t = - (s3 !=  b ^~  g[7:4]); begin begin if (a -  ((a ? a :  c) &  a)) begin casex (c) default: begin t =  a
      >  g <=  (b ? h !=  b :  b); end 4'b??1x: begin t[2] *= g *  (t !=  8) // y + z
  <<  (b +  a  <<<  2); t <<= ('1 ~^ 
f) <=  ~^ 'hb2	<<<  d[7:7]; end 4'bx1?x: begin t[4:2] = {d, PS} >>>  8; end 4'b0001: begin t =  y; t[4:4] =
       k ^~  PU %  7; end 4'b?0xx: begin t =  $signed(8'b10101010); end endcase case ({a, b}) default: begin t =  33'shd7bc3697 - 	(b ? 'h80 :  s3); t =  {s3, b}; end 2: begin t =   x[c[1:0]]; t[4:4] ^= c +  PI; end 2'd1: begin t ^= b
      >>  0; t[2:1] =  g[7]; end 3'd0, 1: begin t =  ^ (x /  3'sd2 <<< 
      e); t =  x[2:2] ^~  17; end 2'd3: begin t[2:2] =  y; end endcase end end t[4:4] -= PN -  signed'(0); end begin if (g <<<  7) begin t =  ((20 ===  s3[1]) /* x */ >= 
d) -  (e[d[2:0] +: 3] === 
      g >>  1); end end if (t) return $unsigned(t ===  d) ? 9'(2) :  k ? f :  y ||  e; return t; endfunction
  function automatic [7:0] f1(input [3:0] x, input signed [7:0] y); reg signed [4:0] t; t = 1'd0 &  ^ byte'(h); begin begin if (b <<<  0) begin t[0] =  unsigned'(3'b11) >> 5; begin if ($signed(y)) begin t[3:3] <<<= (t[4:3] |  13 ? a :
 k) >=  $unsigned(b >  10); end else begin t =  + (int'(2'sh2) ? k[21:3] :  c[1]); end end end end t[2:2] =  t5'(e[5:5]) ^  {PS, c}; t =  y[6:5] ^~  9'd361 ||  c; end case (d[7:5]) 3'd0: begin begin if (d // y + z
  ? & k[39:14] :  y &  'hca) begin case ({a, b}) 2'd1: begin t[4] =  4'd3; end 2'd0: begin t |= & y[1] /  5'd9; end 3'd2, 3: begin t =  y
>>  4; t =  t	>>>  0 |  f %  4'sd5 /  8; end -3: begin t =  {h}; t -= y[1] >=  k[21]; end default: begin t =  - g; end endcase end else begin begin t =  g[15:7] <<  h[25:3] % 16 ? 7 :
 4'(e); t =  b -  a >  f[s3 +: 4] /  1; end t =  (x <<  2 ^~  x / 4) <<<  3; end end end 4: begin begin if ($signed(3'b0)) begin t += s3 ? {d, t} :  s3
      !=  a; begin if (~& y) begin t[4:1] =  h; t ^= c; end else begin t =  - 1'd0; t >>= {2{12'(6 <  PI !=  t)}}; end end end end t *= h; end 4'd8, 1: begin t =  {1{e}}; end default: begin t[3:2] >>>= 15 <<  1 ~^  {h, 11'(d[d[2:0] +: 2])} ^~   ~| (b >> 
8); begin t =  {h, 6'(c), PS}; case (s3) 4'd4, 3: begin t =
 int'(s3); t =  g + 	$unsigned(y) ^~ (a ==  g) -  (e ? 20
      :  e[6:6]); end 3'd1: begin t =  x ? f[6:5] :  b; t[0] <<= x[1] ^~  s3[0:0] >>>  4; end endcase casez (e[1:0] + 1) 1: begin t >>= c |  c <<  'h27 >>>  0; end 3: begin t[4:4] =  (y[7:3]	>  g[13:10] ~^ 
      c) >>  (a ||  t) -  t; t[0] += h; end 2: begin t <<= ~| ((y +  y) %  4); t =   (h[d[4:0]] ? f[9:7] ||  t :  ! t) >=  $signed(e) >>>   0; end default: begin t = // y + z
   | 11; t =  g -  $signed(s3 << 	3); end endcase end end endcase f1 = (e ? {h} :  e? t :  17) ? t5'(a) :  d; endfunction
  always @(posedge clk) begin : b0 automatic logic [0:0] t0_0 = ~^ $unsigned(e[6:4] <  /* x */ b); automatic logic [47:0] t0_1 = | (f ? $unsigned(d) : /* x */  k); begin if (k[27:16]) begin begin if (~^ (t0_0  <<< 
      t0_0)) begin t0_0 =  $signed(e === 
      c) ? d[4:2] :  {e, PU}; end else begin casez (d[7:5]) 3'd1: begin t0_0 *= k
      ? k ^  (d[7:7] /* x */ ||  t0_1) :  b; end 4'd15, 1: begin t0_0 =  | (~| h[d[4:0]]) ? ! t0_1[22] <= 
k :  k[35:34] // y + z
  &&  k; t0_0 =  k[a +: 1]; end 3'b??0: begin t0_0 *= t0_0 <<<  9; end 3'd3: begin t0_0 =	 ~ (g[15:8]  >=  8'shc9); t0_0 =  {5'(c[2:1]), PS, k} <=  t0_1 ^  b; end default ; endcase case (e[1:0] + 1) 4: begin t0_1 >>>= a  |  t0_1 *  $unsigned(t0_0); t0_1 <<<= 20'(f[12:8] ? h
-  a :  4'd14); end default ; endcase end end begin if (f[3:0]  <<<  8) begin casex (d[7:5]) 4'd14, 3: begin t0_1[c[1:0] +: 2] =
 t0_0; end default ; endcase end else begin t0_1 ^= byte'(c); end end end else begin casex (d[7:5]) 3'd4: begin t0_0 =  e ? g :  a; end 3'bx?0: begin t0_1 =  k; end 3'd0: begin t0_0 =
       20'(h) >>  (b /* x */ ||  f) ? e : 13 ^  // y + z
  t0_1; begin if (e<  k[39:19]) begin t0_0 += h; end else begin t0_0 =   ((b ==   k) >>  3) *  8'b1010110; t0_1[42:30] &= ~& b ? t0_0&&  s3 :  k; end end end default: begin t0_1 =  k  +  (h %  4 ==  a); case (s3) -3: begin t0_0 =  + 2'd1; t0_1 =  k +  (s3 && a >>  5); end 4'd4, 1: begin t0_1 -= $signed(s3); t0_0 <<= $unsigned(h[19:18] ? t0_1 :  + a); end 4'd12, 0: begin t0_0 =
       e ? int'(d) :  ! d; t0_0 =  (a && 
e) < (t0_1
      >  5'sh3) &  h ===  h[21]; end -3: begin t0_1[41] =  t0_0; end default: begin t0_1[36:13] =  (h &&  'h2) +  (k[a +: 4] ^~  s3 ~^  c); t0_1 *= g ~^  g &&  9'b110100011; end endcase end endcase end end begin if ((t0_1[d[2:0] +: 1] // y + z
  >>  5 ^  c) <=  d) begin begin if (t0_0 /  7) begin t0_1 =  b ~^  $signed(b -  16); begin if (f0(a |  b, f[8:4]) >=  f) begin t0_0 =  $unsigned(t5'(k) ~^  ~^ a); t0_1[44:39] <<= f0(t0_1 /* x */ <<  9, f); end end end else begin t0_0 <<= (h /* x */ -  a) %  7; end end t0_1 =	 ^ /* x */ (a - 
(k[36] -  k[9])); end else begin begin if (c) begin begin if (b) begin t0_1 <<= g >> 
4; end end t0_1[23:10] -= {PS, g} +  b; end else begin t0_0 >>= f1(f[5:5]
      ? s3 :  s3[2:2] ? k :  a, (h !=  'h7) <  a); begin t0_0 ^= ~& (f  /  1 ? h ==  33'd2026988044 :  t0_0 ? t0_1 :  f); end end end case ({a, b}) 3'd1, 3: begin t0_0 >>>= (a ~^  'h72724c79) &  16'sh401b; casex ({a, b}) 2'b10: begin t0_0 =  (~ f ^  k // y + z
  <=  PN) <<< 
8; end -2: begin t0_0 += byte'(f[11:7] ~^  e) ^ 
(g[6] <=  t0_1) /* x */ + 
      g[15:2]; end 2'b1?: begin t0_0 =  f0(t0_0 /  5'd9, h[d[4:0]] // y + z
  /  3) <  & unsigned'(b); end default: begin t0_1[18] =  k <<<  3; t0_1 =  |
      ($signed(b) +  $unsigned(e)); end endcase end -1: begin t0_1 &= 33'd5343450713 ^  ~& t0_1; end default: begin casez (e[1:0] + 1) default: begin t0_1 &= | s3 &  c &&  (e &&  h); t0_1[31] =  16'b1100101011101000 >>  8; end 2: begin t0_0 =  ~^ t0_0 && 	c > 
h[a +: 4]; t0_0 =  f; end 2: begin t0_0 <<= s3; t0_1[36:6] &= t0_1 >=  // y + z
  f &&  b ? d[4:1] :  a; end endcase t0_0 =  - t0_1[a +: 3]; end endcase end end q0 <= f0(k[26] >=  k ? a
:  $signed(a), b ||  b != 	e) ; end
  logic [47:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PS; else begin r1 <=  $signed(f[11:11]); begin r1 <=  f
      %  5'd9; end r1 <=  !'h35660640 %  3 % 	16; end
  always @(posedge clk) q1 <= r1;
  always @(posedge clk) begin : b2 automatic logic [3:0] t2_0 = (PN <<  1) *  (f /* x */ ===  2'sh1 /* x */ ~^  f); automatic logic [47:0] t2_1 = r1; automatic logic signed [30:0] t2_2 = a >  f; case ({a, b}) -2: begin t2_1 =  k <<<  9 |  {c[c[1:0]], c}; end default: begin t2_2[15:9] &= {t2_0, PS}; t2_1 =   ~^ ('1 // y + z
  +  c) ^~ e; end endcase begin if (d) begin begin if ((c ? c[3:2] :  1'sh0) <<<  'h4cf50014) begin t2_1[21:5] =  a; begin if (signed'(~ t2_1 >>>  4)) begin t2_2 >>= 20
? ~& f :  b; end else begin t2_0 >>>= k -  (1'sh1 ? ^ d // y + z
  :  f[a +: 2] >>>   0); t2_2[c[1:0] +: 4] =  (a ? g :  r1) >  (t2_2
^  g)	? e ? d /* x */ :  $signed(g) :  s3; end end end else begin t2_2 -= g <  (d <  b ~^  t2_2); t2_2 =  s3 &  {1{3'(4'(b))}}; end end begin if (~^ t2_0) begin case (c) 3: begin t2_2[30:29] =  4'(d ^  d  ? f[s3 +: 3] :  c &&  d); end -2: begin t2_1 =  (e ? e :  c) >=  5'd1 ? r1 &  t2_0 :  d /  3 ? e :  s3; t2_0 *= g >=  b ==  (b ? k != 
t2_0 :  b %   8); end 4'd9: begin t2_1[42] <<= t2_1 /  5; t2_0 *= (k[a +: 4] <= 
      (t2_1 === 
      g)) -   f[s3 +: 4]; end 4'd1: begin t2_1 =  (f ===  k[d[2:0] +: 3])
      /  4 +  (b ==  15 ||  k[34:29]); end endcase t2_1[47:47] =  {4'(1), 3'(g %  4), g[1]} +  g; end else begin casex (e[1:0] + 1) 0: begin t2_0[0] =  e; end 3: begin t2_2[26:23] |= | g[10:7]; t2_0[3:3] =  $signed(signed'(t2_2[30:28]) ? h[13:10] :  t2_2>>>  d); end 1: begin t2_1[c[1:0] +: 3] <<= ~^ 'h43  <<<  0 ~^  f1(k, h[d[4:0]]) ===  (d[5:5] |  t2_2); end default ; endcase end end end else begin t2_2[27:12] <<= f !=  t2_1[39:37]	+  r1 /* x */ ^  (a ~^  ^ a); end end t2_2 <<<= ((2'b11 ^  8) &  s3) /  7; t2_1 =  (f[9:7] ===  a) >>>  7; q2 <= + d ; end
  byte r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PS; else r3[6:6] <=  b;
  always @(posedge clk) q3 <= r3;
endmodule
