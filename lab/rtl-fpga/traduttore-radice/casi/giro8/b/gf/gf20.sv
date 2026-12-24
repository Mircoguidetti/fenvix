module gf20(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output signed [12:0] q0, output reg [0:0] q1, output reg [31:0] q2, output reg [31:0] q3, output reg [7:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire signed [35:0] w0 = $signed(4 <<<  6);
  assign q0 = (-
      {PS} &&  h[g[4:0]]) &  a;
  reg signed [15:0] w1; always @* begin w1 = {c}; w1[14:10] =  | a; end
  always @(posedge clk) q1 <= w1;
  reg signed [31:0] m2 [0:7]; always @(posedge clk) begin m2[d[2:0]] <= (c >>>  s3 ? d[d[2:0] +: 4] :  k %  e) ===  (s3 ^  e ? w0 :  e) <<< 7; q2 <= m2[c[2:0]] ; end
  always @(posedge clk) begin : b3 automatic logic signed [15:0] t3_0 = w0[34:23] <<<  (e &  w0); automatic logic signed [7:0] t3_1 = a ? & (w0[30] <<  2) :  'h3 +  /* x */ g ^~  h[15:9] inside {2, [0:27]} !=  b; case (c) 3: begin t3_0 &= ~| $unsigned(w0); begin if (~& w1[15]) begin begin if (t3_1[6:6] inside {6, [5:71]}) begin t3_0 =  - (|
(^ w0)) ? 9 :  k; end end end else begin begin if (~|(e -  2'b1 ===  d)) begin t3_1[2:1] =  e  |  d[s3] ===  a &&  s3 == 	g[12:1] -  t3_0[d[3:0]] &&  w1; t3_1 &= -
      (- (t3_0 ==  g[c])) ===  w0 /  5; end end t3_0[c[1:0] +: 3] *= $signed(h); end end end -3: begin begin t3_0[15:15] >>>= ({2{PU}} |  t3_0 ^  byte'(4)) ==  (h||  c[3:0]); end end 4'd11: begin case (c[1:0]) 3'd1, 3: begin t3_0[15:15] =  int'(d ==  (c ? a :  a)); end -2: begin t3_1 += ~^	(c inside {8, [4:61]}); end -3: begin begin if (((t3_0[8:7] ? f :  t5'(k[a +: 1])) <  f[c +: 3] <<  0) +  f[4]) begin t3_0[9:9] =  ~& (e[6:2]	/  // y + z
  8); end else begin t3_1 ^= | (s3 ||  s3) &&  '0 & 
b; end end casez (e[1:0] + 1) 4: begin t3_1 =  t3_1 <<<  9; t3_1[6:6] >>>= {f, c, 1'(t3_1)}; end 1: begin t3_0 =  & (d[5:2]
&& 
a) ||  (k inside {2, [1:83]} ? w1 &&  k	:  4'b110 <<<  b ~^  /* x */ (k &&  b)); t3_1 =
 {w0, 5'(k &&  /* x */ (1'd1 ? '1 :  e) ? d[4:0] :  f[a +: 4] >>  w0[s3 +: 4] >  5'b10010), t3_1[a +: 3]}; end 3: begin t3_0[9:6] =  {b, PU, d} ||  (6
|  d) %  byte'(| h); t3_0 <<<= $signed($unsigned(f)); end default: begin t3_0[7:4] =  g inside {8, [2:69]}; t3_0[14:10] = // y + z
   '1; end endcase end -1: begin begin t3_1 =  {PS, h}; t3_0 *= h; end end default ; endcase t3_1[3:1] |= d inside {0, [5:66]}; end default: begin casex (c) 4'b?xx1: begin t3_0 ^= f[d[2:0] +: 3]; end 4'd15: begin t3_1[7:7] =   byte'(w1); end 4'b100x: begin t3_0 -= - PS <<  /* x */ 5 // y + z
  <=  (b
      ? a :  $unsigned(w1)); casex (d[7:5]) 3'b??0: begin t3_1 ^= g; t3_0[11] =  ^ s3 ===  t5'(t3_1 *  e) !=  (h ===  /* x */ b >>>  2); end 3'b11x: begin t3_1 =  (b |  (e >>>  t3_1  ? {4{s3}} :  d)) ~^ 
      f inside {9, [5:54]}; t3_1 =  t3_0 /* x */ +  t3_0 >>>  6; end 7: begin t3_1 >>= b; end default: begin t3_1[d[1:0] +: 1] =  (a ? k // y + z
  :  {w0, PS, 3'(d)}) <  f ? h /* x */ ? g <=  k :
 e ^  s3[2:2] :  $signed(8'd108) >>  0 <<  {b}; end endcase end 5'd14, 2: begin case (s3)  3'd1: begin t3_1[6:5] |= (t3_1 ~^  t3_0[15:13]) -  ((d ? t3_0[15:15] :  f) -  d) ^  a; end endcase t3_0 =  $unsigned(| ((b &&  w0[s3 +: 4]) /  5)); end default: begin t3_0 =  a; begin t3_0 =  t3_0 ^  b ||  t3_0[14:12] >=  b; t3_0[12:12] =  ('0 | 	e)^~  {11'(32'sh262b301a)}; end end endcase end endcase begin if (e >>>  2 ==  3) begin begin if ((t3_0	<< 	6) // y + z
  +  ((a ==  g) >  s3 ==  - w0)) begin case (c[1:0]) 5: begin t3_0 =  4'(w0 &   a <  g[c +: 1]) ? $unsigned(h) : /* x */  g[12:6] |  k ||  s3 inside {3, [2:65]}; t3_0[c[1:0] +: 1] &= (s3 inside {5, [2:41]}) >= 
      (t3_0 ===  g[15:15]); end 6: begin t3_1 =  c &&  t3_0 ? ! (f[12:1] ^  c[c[1:0]] ||  w0 inside {8, [3:40]})  :  g[a +: 2] ? w0[28] :  h; end default: begin t3_0 =  {e, g, g}; end endcase end else begin t3_0 <<<= $unsigned(+ e); end end end end t3_1[7:4] = /* x */  ~&h; q3 <= 33'b101110110101101110100000110100101	&&  d /  7 &  b >  (s3 ||  g) ; end
  always @(posedge clk) begin : b4 automatic logic signed [31:0] t4_0 = 8'd102; automatic shortint t4_1 = h; automatic t5 t4_2 = f[a +: 2]; casex (d[7:5]) 4'd13, 0: begin begin if (4'($unsigned(h[d[4:0]]))) begin t4_0[3:0] =  & t4_2 <  e <<<  3; end else begin t4_2[4:1] =  e ? signed'(w1[12:9] >>  k) :  (c -  3'd2 &&  'h13fe6138) ==   h <  ^ b; t4_0[27] &= b &&  0 *  w1; end end t4_0 = /* x */  $unsigned((k[38:28] ? h ? 2'b0 :  t4_1 :  g ? 1 :  k) &  $signed(20)); end endcase begin if ($signed(t4_1 ||  t4_1 ? w0 :  e[5] <=  e)) begin begin if (+ a) begin begin if (d) begin t4_2[2] =  (d ? & (33'd4499106519 ^~  t4_0) :  c) ~^   t4_2[4:4]; t4_0 =  {10'(w0)}; end else begin t4_2[2:0] =  (k -  t4_1 ? byte'(c) :  w0) ^  'h6; t4_1[15:15] -= ! w0 |  d[0]; end end end end t4_2 =  + (t4_0 !=  c[1:0]) ? & w0 :  k[a +: 1]; end else begin t4_1[13:5] >>>= -{PS, f}; t4_2[4] += d ==  (w0 <=  w0[33:22]	>>>  PU&&  d  <=  'h5); end end begin if (a %  5 /* x */ <<<  2) begin t4_0[17:2] =  $unsigned(w0); t4_0[23:12] =  (w0[13:9] >>>  1 &&  f) +  (4 ? k :  d  !=  k); end end q4 <= (d ~^  h ^~  (g ? c :  t4_2[1:0]) / 
      byte'(t4_0)) >  (w1 |  e <<<  2) ; end
endmodule
