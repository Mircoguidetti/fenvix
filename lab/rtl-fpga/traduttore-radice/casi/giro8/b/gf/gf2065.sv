module gf2065(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [0:0] q0, output [0:0] q1, output reg signed [63:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [7:0] x, input [7:0] y); reg signed [15:0] t; t = x; begin if ({6'(s3), PS, x}) begin t += h ? t :  a ^  k; t[13] =  t5'(1); end else begin begin if (f[6]) begin case (e[1:0] + 1) default: begin t =  15 ^  c; t =  $signed('h5cac6ec1); end 1: begin t =  - (e &  (b &&  t)); t[15:13] >>>= d; end 3: begin t[13:0] ^= + e[a +: 4]; end 4: begin t[c[1:0] +: 2] >>= (y <=  t &  $unsigned(c)) /  5; end 0: begin t[15] >>>= ! t; end endcase end else begin t =   | k >=  e ===  33'd1315449441; begin if (x) begin t =  4'(d +  (t <=  e)); t[1] *= | PS; end else begin t =  t ||  c ? f :  17; t >>>= | (y >=  s3[2]) |  s3 >>>  1; end end end end begin if (! {h, 9'(f)}) begin begin if (f &  $unsigned(a // y + z
  %  2)) begin t =  $unsigned(f ? x /  2 :  d[5:2] |  x); end end case ({a, b}) default: begin t[2] <<= (a <<  6) /  4'sd5 ? $unsigned(f >>  2) :  | (d[c[2:0]] <<  7); t[12:8] =  3; end -3: begin t[12] =  d[7:3]; t |= $unsigned(x); end 4: begin t =  (k <  k[21:2]) /  1; end endcase end end end end casez (e[1:0] + 1) 4: begin begin t[14:13] =  s3 // y + z
  *   a<<  3; begin t[12:5] <<= s3
      >  (d[6:3] ==  ~| f); t = ^ x &  d[s3]; t =  g[11:11] <<  0; end begin if (b ? (d ^  f) *  s3 :  | a) begin t[4:4] =  ~| (t <=  int'(x)); t[10:10] >>>= y[7:0] ? x :  h[d[4:0]]; end end end case (s3) 5: begin begin if (+ (d[3:2]  >=  b) /   16) begin t[9:5] |= c -  // y + z
  '1; t =  d[7:5] ||  t[10] &&  PU; end else begin t[10] = h; t -= f; end end begin if (~| (8'd92  >=  h *  s3[2:1])) begin t =  (~ d ^~  & t) ==  ~ b; end else begin t =  $signed(s3); end end end -1: begin begin if ($unsigned(d[a +: 3]  <  t[12])) begin t[8:6] =  f ? {8'(e)} :  ^ (x <<  9); end else begin t[d[1:0] +: 2] = // y + z
   d; t[15:8] =  h /* x */ >>  9; end end end 7: begin t =  k ===  a <=  9'd261; end default: begin t[9:8] += d; end endcase end 0: begin t =  ((PI !=  x[7:5]) >>>  0) %  4'sd5; end 1: begin case (d[7:5]) 4'd0, 2: begin begin if (^  4'b1111 <  5'd31 > 	s3) begin t =  (32'shb7137f0b !=  s3)  >=  b >=  d; end else begin t =  ((b	|  a) &  h) %  3; t[c[1:0] +: 3] &= 14 *  s3[1:0] ===  ~ g <<  4; end end end 3'd2: begin t =  k; end -1: begin t[6] =  g ~^  s3 &&  t > 
      g ==  y
>>  h[11:10]; t =  a; end 7: begin case (c) 5'd14, 0: begin t =  $signed(s3 <  a) ? s3 ==  h :  c; end 4'd0: begin t =  $unsigned(16'd48723) ? ~ (s3 ^~   f[12:2]) :  32'sh3b75b2b0 &  11; end 4'd3: begin t =   c ^~  (y[s3] |  b <<  1); end -2: begin t =   e >>>  8; t =  y[7:5]; end default: begin t[1:0] |= x ^  t ===  x +  h[g[4:0]]; t[c[1:0] +: 1] =  ~ (t *  a); end endcase begin if (((b ||  g) |  d) %  4'sd5) begin t[10:0] =  x[d[7:5]] |  (h ^  d) <  a; end end end endcase end default: begin t[15:15] |= (h ~^  s3) *  a *  (s3 ||  a << 
      9); t = d; end endcase begin begin t =  (c // y + z
  ^  a) >>>  6; end end f0 = (f
>  x) -  d; endfunction
  function automatic [7:0] f1(input [3:0] x, input signed [7:0] y); reg [15:0] t; t = x &&  g; begin if ((h[8] !=  (t[15:15]  !=  d)) /  16) begin case ({a, b}) 3: begin t[15:7] =  ~| x[2] ==  d ^  (g
|  s3) +  y; t <<= ~^ 9'(17) // y + z
  <<  6; end 6: begin t =  (t ? y :  {PS}) <  14; end 3: begin begin if (- c -  (PI // y + z
  ===  d[c[2:0]] ? ~| k :  1'd0 %  8)) begin t =	 {3{x}}
      <<<  (10 !=  g) -  b /  4; t[d[1:0] +: 3] =  s3[2]; end end casez (e[1:0] + 1) 3: begin t |= g; t[c[1:0] +: 2] =  & x[3:2] === (y ~^  d * 
e); end 2: begin t =  $unsigned(~| x ? 3 ||  b :  t[c]); t[7] =  c[1] -  x[1:1]; end endcase end default: begin begin if (c
<=  x	%  /* x */ 1) begin t <<<= + s3; end else begin t =  g -  c; end end end endcase end end f1 = (b  ^~  t &  t) /  7; endfunction
  wire [7:0] w0 = s3[1:1];
  assign q0 = | k;
  wire [2:0] w1 = a	>>>  {b, 7'(19)} &  (a >  k[37:16]) +  (d[c[2:0]] <  b);
  assign q1 = ~ (d &  e);
  always @(posedge clk) begin : b2 automatic int unsigned t2_0 = 8'd169 &&  a <<  0 <<<  8; automatic logic [3:0] t2_1 = 1'd1<<  (f <=  PN); t2_0[17:16] =   $signed(t2_0 -  (6 <<  6)); begin if (10 >>  0 <<  15 /  1) begin t2_1 =  t2_1 &&  c; begin if ({4{1'(s3)}}) begin case (d[7:5]) 2: begin t2_0 =  h; end 6: begin t2_0 = /* x */  ~ (f !=  // y + z
  2'd1); end 6: begin t2_1 &= {s3, PU, e} <= 	(e !=  b) <=  a; t2_0 >>>= b ? h:  3'sh6; end 3'd7: begin t2_1 =  s3[0:0] ? 9'b111000100 :  s3; end default: begin t2_0 ^= $signed(d &  w1 %  4); end endcase end else begin t2_0[30:5] |= 1'd0	? f :  t2_0[9:6]; t2_0[28:10] |= g[5]; end end end else begin casez (d[7:5]) 3'b100: begin t2_0 =  (c + 
      s3 <   f <<  0) %  5; t2_0 =  ! (f ~^  e); end 5: begin begin t2_0 ^= 3'b10; end end 3'b000: begin t2_1 =  ~ // y + z
  (w0 ==  (32'd750336789 ? k :  h[14:12])); end 3'b?00: begin t2_0[26:17] =  t2_0[25] /  16 ~^  (f
      ==  g ||  // y + z
  k); begin if (b) begin t2_1 |= e  *  w0 <  h; end else begin t2_1 =  w0 +  c[2] /* x */ &&  e  >>> 
a; t2_1 <<= 2 >>  7 >  (a &  f ? f !=  16'd10241 // y + z
  :  t2_1); end end end default: begin t2_0[25:10] =  h[28:27] >  ((w1
==  g) <=   e); end endcase begin if (h) begin begin if (b *  d[4:2]) begin t2_0 =  s3 %  1; end else begin t2_0[d[1:0] +: 2] =
 w1 ===  /* x */ s3; end end begin if (12) begin t2_1 <<= ((d
? k :  9'd17) ? w0 |  h[d[4:0]] : /* x */  w0 ===  d) ? t2_0[25] <<<  // y + z
  3 :  'h4cb07541; end else begin t2_1[1:0] <<<= k; end end end else begin begin t2_0[21] >>>= g -  k[33:32] >>  1 >=  (h[24:13]	~^  w0); end begin if (w1[1:1] || w0 |  16) begin t2_1 >>>= f0(f, b >>  (s3 ==  w1)); t2_1[1] =  a; end end end end end end begin if (k[36]	== 	a // y + z
  ==  t2_0) begin t2_0 =  + h &&  d[a +: 1]; end else begin begin if (& (PS <=  f0(w1, h))) begin t2_0 =  t2_1[3:3]; t2_0[29:24] =  t2_0 ~^ $signed('0
      ===  d); end else begin t2_0 <<= a; end end end end t2_0 =  b <<<  9; q2 <= a <=  (a ^  t2_1 !=  t2_0) ; end
  reg signed [30:0] w3; always @(*) begin w3 = f[6:3] ==  ~
      (k |  17); casez (c) 4'b11?1: begin w3[24:6] *= w0; case (d[7:5]) 3'd1: begin w3 -= $unsigned(d)
<<<  ('h65b9e331 &  k) ? w1 :  a; end default: begin casez (e[1:0] + 1) default ; 4: begin w3[13] =  w3 <=  g[4]	^  {PU, w0, w3[c +: 1]} <  s3; w3 =  $signed(w0); end endcase begin if (& $unsigned(g[s3 +: 2] ^  k[a +: 2])) begin w3[25:22] >>= 18 !=  a ? $signed(PI) :
 e; w3[19] <<= ~& g[11:3] !=  (w3 <  f[10:8] ? a :  h[18]); end else begin w3[24:22] =  s3; end end end endcase end 4'b10?0: begin casex (c[1:0]) 2'b1x: begin begin if ((d >>>  k ? d :  g
      >=  '0) ^  h[8:7] %  3) begin w3[26:15] *= c; w3 =  a >  {f}; end end end 2'b0?: begin begin w3 =  e; w3[c[1:0] +: 2] =
 unsigned'(b); end begin if ({PU} > g[11:9] <  (w0 /* x */ >  ~& b)) begin w3[25:23] =  +	8'd184 >>  0 ~^  1'sh1; w3 += 13 +  {d[5:4], h, g[12:11]}; end else begin w3 >>>= 18 !=  s3[1:0]; w3 <<= ~| h; end end end 2'b0?: begin w3 <<<= | b; w3 ^= (a >=  w1 ? 32'd2013912667
      :   ~& f[2:1]) >>>  // y + z
  8; end 2'b??: begin casez (s3) -1: begin w3 ^= s3[2:2]; end default: begin w3 =  w1[2:2] >>  7; end endcase end default: begin case (c[1:0]) -2: begin w3 >>>= ~^ b ===  (w3[5:3] &&  e) /  1; end 5: begin w3 =  (h >>  8) %  16; end 7: begin w3 += (g[1] >  f0(w1, f)) >>  (a ? & '1 :  e); w3 =  b; end default: begin w3[10:3] =  $signed(g != 
(g[4] ||  d[6:6])); w3 <<<= 16'shfeee &  a >>>  k; end endcase begin if ({3'(d[7:0] ~^  g[3:2]), f, w0} <<<  1) begin w3 >>= 16'b1001010110101111 *   (a <=  a); w3[29] =  {g[9:9], k, w3}; end else begin w3 ^= (w1[1:1] /* x */ ? a // y + z
  :  w0[d[7:5]] ? f // y + z
  :  s3[0]) >>  4; end end end endcase end 4'b1?11: begin w3 ^= h &  {d[7]}; end 4'b?100: begin w3 <<= (~^ d[s3 +: 1] // y + z
  ? w1 :  $unsigned(c[3:2])) ? h :	 w3[a +: 1] &  b %  3; case (e[1:0] + 1) default: begin begin if (e[6:4] -  c[2]) begin w3 =  2'd0 %  2 >>>  0; w3[25] =  ~| (33'sh17bc16484
      ==  9'b11001000) /  2; end else begin w3 >>= a; end end w3[d[1:0] +: 4] =  e +  'hb94168f &  16'shd551 ||  $unsigned(w0 == 
      a); end 4: begin w3[d[1:0] +: 4] += w1 >=  w3^  (g[7:4] ^  8) ||  6; w3 <<= 20'(a); end 2: begin case (s3) 4'd4, 2: begin w3 >>= PU +  & (s3
      ===  e); end -2: begin w3 =  w1; end -3: begin w3[27:27] <<<= - d[7]; end -3: begin w3[8:7] =  6 >  w3; w3 =  f1('1 ==  b, w3); end default: begin w3[18] =  c ? s3 ===  g ? b
      :  b : | 14; w3 >>= 2'sh0 ==  w1 <=  ~ f; end endcase end 4: begin w3[13:12] *= {4{5'((e <<<  5) +  k)}}; begin w3[28] =
 ~^ a || 
$signed(e[c +: 4] /* x */ %  // y + z
  8); w3[23:12] =  f0((e[4] ? f :  d[s3 +: 4]) |  f, 16'd23764); end end endcase end default: begin w3 =  $unsigned(g ~^ 
b ? d :   33'd815562472
      <=  b); end endcase w3[d[1:0] +: 2] =  w3; end
  always @(posedge clk) q3 <= w3;
endmodule
