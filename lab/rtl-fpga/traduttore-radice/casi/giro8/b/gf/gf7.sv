module gf7_c0 #(parameter N = 2, parameter signed [5:0] K = -3) (input clk, input signed [7:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x - K; assign v = y - x;
endmodule
module gf7(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [15:0] q0, output reg signed [0:0] q1, output reg [63:0] q2, output reg signed [63:0] q3, output reg [3:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  gf7_c0 #(14) u0 (clk, signed'(a |  /* x */ k), (g[d[2:0] +: 2] ? f *  5'd17 >>  5 :  (h +  e[d[7:5]])  %  4) >>  1, q0[7:0], q0[15:8]);
  always @(posedge clk) begin : b1 automatic logic [47:0] t1_0 = (s3 ||  s3)  /  5 >>  3; begin if (h[11:8] ^  (c[c[1:0]] inside {5, [4:53]})	*  s3) begin case (e[1:0] + 1) default: begin t1_0 =  $unsigned(f === 
~| a); begin if (t1_0 &&  b *  f |  e) begin t1_0 =  4'd0; end else begin t1_0[27] >>= d >>  6; end end end 4: begin t1_0 <<= e[s3]? d :  k inside {8, [2:12]}; begin if (f) begin t1_0 = f; end else begin t1_0 =	 t1_0[23:23]; t1_0 =  d; end end end 3: begin t1_0 =  k[d[2:0] +: 3] +  13; t1_0 =  | {2{PS}}; end 0: begin casex (c[1:0]) 2'd3: begin t1_0[23] =  ~| ((b	? b /* x */ :
       c) |  a); end 3'd4, 2: begin t1_0[47:47] &= - g < 	k; end 2'b?1: begin t1_0 =  t1_0; end default ; endcase t1_0 =  int'({PS, t1_0, g}); end endcase end else begin case (s3) 4'd4, 1: begin t1_0[c[1:0] +: 3] =  {h, 2'(b *  /* x */ 16)}; t1_0 =  e	<  (c[3:3] inside {6, [1:88]}) ? d -  (t1_0[40:15] inside {9, [2:47]}) :  h; end 1: begin t1_0 =  16'sh2b32 << 	^ ($unsigned(f)
>  (e >  a)); end 1: begin casez (d[7:5]) 3'b?01: begin t1_0[18:16] =  ~| (^ k); end endcase t1_0[38:38] ^= h; end 6: begin t1_0 ^= 4'(9'sh58) ===  {PS, c}; t1_0 =  ~| (t1_0 ===  (2'd3 &&  t1_0) >>  1); end default: begin t1_0[45] =  f^ (b  ? (t1_0 ? d[d[7:5]] :  g) ? f ? f :  c
:  t1_0 :  {g}); begin if ($unsigned(+ s3) >=  ({s3} ===  b)) begin t1_0 =  g ~^  t1_0; end end end endcase end end begin if ({PU, 1'(f)}) begin t1_0 =  & (g[9] !=  b)~^  (unsigned'(g) >  c) <<  6; casez ({a, b}) 2'b00: begin casez ({a, b}) 4: begin t1_0 -= ~ (9'(s3[0]) |  d /* x */ << 7) %  5; t1_0 =  d ^~  a; end 2'b?1: begin t1_0[31] =  d; t1_0 *= b /* x */ ||  e <<<  {PS} *  (b ==  k); end default: begin t1_0[30:23] &= e
<  ~& b; t1_0 =  PU <<  2; end endcase begin t1_0[43:27] =  k &  s3[1:1]; t1_0[30:25] =  {1{d}}; t1_0 &= t1_0; end end 6: begin case (c) 3: begin t1_0 =  c; t1_0 -= $unsigned(signed'(byte'(9'd132))); end 5: begin t1_0 =  $signed(7 >=  | 6); t1_0 <<<= b |  $signed(k[a +: 4]) !=  a ===  s3; end 6: begin t1_0 <<<= (k ~^  b||  d[c[2:0]] ^  t1_0) ===  k ^~ 
      t1_0 inside {7, [4:11]}; t1_0 =  + (c|  t1_0) ? k &  (b |  14) :  e[3:2] ||  &	e; end -1: begin t1_0[46:25] =  h inside {9, [0:15]}; t1_0 *= h; end default: begin t1_0[44:24] =  ~| a |  (c ? a >=  g :  a) !=  f; end endcase end default: begin begin t1_0 = ~|	t1_0[20:18]; t1_0 <<= & (f >>  5) >  ((b *  g !=  k) >=  a); t1_0[32:1] <<<= {h, g[15:15], c[0]}; end begin if ($signed(a) %  {7'(s3[1:1]), a, 1'(t1_0)} / 
      $signed(g)) begin t1_0 =  (c // y + z
  <  b) %  $unsigned(a) >>>  (b ? e :  ~^ d[a +: 4]); end else begin t1_0 *= 4 || 
      d; end end end endcase end else begin t1_0 =  {PU}; t1_0[4:1] =  {1'(h), e}; end end q1 <= h[19:14]  ? c[2:2] inside {0, [1:19]} :  e ; end
  shortint w2; always @(*) begin w2 = k[39:28] >  /* x */ g; w2 += c; end
  always @(posedge clk) q2 <= w2;
  always @(posedge clk) begin : b3 automatic logic [32:0] t3_0 = f[c +: 4]; automatic logic signed [47:0] t3_1 = $unsigned(w2) >>  0; automatic logic signed [11:0] t3_2 = k // y + z
  <=  g; t3_1 = // y + z
   s3; case (d[7:5]) default: begin t3_2[9:5] =  (3'sh3 // y + z
  ~^ 	(d ? e : /* x */  w2[9:8]) ? h +  w2 <  32'sha8d0df1c :  t3_2) !=  ! {7'(t3_2
*  e)}; t3_1 *= {1{PU}}; end 4: begin t3_2[9] &= w2; t3_2 =  w2[c +: 1] |  (t3_2 &  33'd1143646149) <  {c, 12'(w2), f}; end 0: begin t3_1[14] =  $signed(& /* x */ ((t3_1 ^  g) *  (d <=  c))); t3_2[7:1] >>= (d ? d[3:0] :  a) ===  h[c +: 3]; end 2: begin t3_0 =  ((a ==  5'd5 ? s3
      ? w2  :  s3 :  f) |  f[d[2:0] +: 2]) >>>  // y + z
  3; begin if ((a ? t3_2:  d ||  b // y + z
  ~^  f) ^  t3_1 <=  t3_1[d[2:0] +: 2] // y + z
  <<  6) begin t3_1 <<<= {PS} <= 
b >>  8; end else begin begin if (signed'(d[5:3])) begin t3_2[5:3] =  ~& t3_1; t3_1[3] = + (e <<< 	(e >>>  g[6])) ? {PU, k, t3_2} :  16'd33227; end end end end end 4'd4, 3: begin begin if (! w2[8]) begin begin if ((k >  5) +  ! 5'd14) begin t3_1 =	 a; t3_2[6:4] =  ((t3_2[9:0] ||  {t3_1, 6'(e[s3 +: 1]), d}) ^~  t3_1) +  ~| (5'd12 ? t3_1[19:4] :  PI); end else begin t3_0 <<= t3_0 ~^  a inside {1, [2:87]}; end end t3_1 *= d inside {9, [0:45]}; end else begin t3_2 =  ~^ b /  5; end end casex ({a, b}) 3'd2, 1: begin t3_2 *= s3[1:0] /  5; begin if ((s3[2:2]
<  e  == 
g[10:7]) <  /* x */ t3_1 ? & a
? 3'b100 ^~  a inside {8, [4:6]} :  10 :  (16'b100001010111 !=  b) <<<  k *  d[0]) begin t3_0 =  -	2'd0; t3_0 =  ! g; end end end 2'b00: begin t3_0 -= c ? t3_0[c +: 4] %  4 %  8  ==  e :  h /  w2; end 2'bxx: begin t3_1 -= + 10 !=  'h7; case (e[1:0] + 1) 0: begin t3_0 =  {2{3'(k)}}; t3_2[0] =  $signed(w2); end 0: begin t3_0 =  h inside {0, [5:83]}; end 0: begin t3_0 >>>= 3 ===  f; t3_0 &= (c[3:1] ||  ($signed(f) ||  t3_2)) /  1; end default: begin {t3_0, t3_1} =  a; t3_1 =  'h60 * 
      (8'd224 ^~  /* x */ (a ? s3[0] :  5)) ===  & (20'(c[0:0]) >  (h &  t3_1)); end endcase end 2'b?x: begin t3_0 *= t3_1; begin if (($signed(e) |  t3_0[28:27] // y + z
  >>  e) ===  t3_0 <<  k % 	16 >  (k[37:37] inside {8, [4:47]}) +  (a  ^  4'sh5)) begin t3_2 =  $unsigned($unsigned($signed(2'b10)) ~^  (PI ? t3_0[s3 +: 3] /* x */ ^~  e:  t3_0)); end else begin t3_0 =  b ^  (e[6:5] ? w2 :  12); end end end default: begin begin t3_0 =  (h[16:3] ^  20'(k[37:37]))
>>>  7; t3_1 =  {4{c}}; t3_0[5:3] =  $unsigned(~ {e, PS, k}); end end endcase end endcase casex ({a, b}) 2'b0?: begin begin begin if (f[11:5] >>>  (| g ? t3_2 :  $unsigned(b) <  ('1 ? t3_1[45] :  s3[2]))) begin t3_2[11] =  - {8'(4'd4), w2, PS}; end end t3_2 >>= (1'sh0
      ? c[3:2] :  1'd1) >  (g ~^  d); end end 2'bxx: begin begin if (w2) begin begin t3_1[38:32] =  e ||  (g[10:7] ^~  t3_2) ===  t3_1[30]; end begin if (20'(w2[c] !=  ~& f[a +: 4])) begin t3_1 =  ~^ w2; end end end else begin begin if ($unsigned(k inside {8, [1:8]}) <  (t3_2[7:3] ==  - e[d[7:5]])) begin t3_2 |= k
      &&  (~| {c[3:0], 5'(k), PU} // y + z
  ||  32'd4224048868 |  h <<<  t3_1[36:8]); end else begin t3_1[41:2] =  h >  e; t3_1 =
 f ? unsigned'(c[3:1]) :  5'sh4; end end case (c) 5'd2, 2: begin t3_1[40:37] -= (s3 ? (d |  s3) %  w2 :  t3_1[s3 +: 2] <  t3_1) /  2; t3_2[10] =
 PN; end -3: begin t3_0[17:3] = /* x */  d !=  {a}; t3_1 *= {h, t3_0}; end -1: begin t3_0 -= $unsigned(g) <  b &  d +  a ? a ? t3_0 :  c[3:3] ==  a :	 e; t3_2[d[1:0] +: 1] =  $unsigned(c[3:0]); end 4'd11: begin t3_0 &= h[29:29]
      ===  t3_2
!=  /* x */ 16	? t3_1 %  3 :  ! w2; t3_2 =	 (({PS} ? k
:  e) == 
      (f ? 4'd10 :  w2 +  8'sh59)) >>  t3_2; end endcase end end end default: begin t3_0 =
       t3_1 <<<  4; end endcase q3 <= $unsigned(c) ; end
  reg [7:0] r4;
  always @(posedge clk) begin casez (d[7:5]) default: begin begin if ({f, PS} <  ((b ? c:  h) ^~  (h |  w2[10]) |  g)) begin r4[c[1:0] +: 1] <=  (h[31:31] // y + z
  ||  /* x */ w2) <<  5; end end begin r4[3] <=  a <<<  s3 ==  (f >>  (d ? h[24:11] :  b) ===  e /  b >>  6); r4 <=  {PS, g[3]}  +  b; end end 3'b011: begin r4[6] <=  {b, w2, 7'(h)}; begin if (b) begin begin if ((c ^  e) <=  d) begin r4 <=  $signed(a)	>>  a; r4 <=  5'sh14 // y + z
  <<  e[1] &&  s3[1:1] ? a <<<  c +  w2 &  h[a +: 4] :  {PU, s3[2:2], w2} <=  w2 ==  (1'b1
      ? 16'sha0b5 :  e) %  /* x */ 7; end else begin r4[3:2] <= /* x */  e ||  k inside {9, [1:41]}; end end r4[7:1] <=  (e
      ^  b) %  e +  ~& (~& a) | 
      c; end else begin r4 <=  ($signed(s3) <=  (f | 
w2[s3 +: 1]
      | e[c[2:0]])) *  (w2 -  (w2
      ~^  k)); begin if ({b}) begin r4 <=  (h /* x */ ||  d[5:5]) +  $unsigned(! (c[3:3] ? PI :  b)); r4[d[1:0] +: 1] <=  w2; end else begin r4[3:0] <= // y + z
   (h &  $unsigned(a)) ==  (f[11:7] &  14 &&  b); end end end end end 4'd2, 0: begin begin if (^ (!  17 ===  f)) begin casex (c) 4'b?0x0: begin r4[2] <= | {5'(PN)} +  g; end 4'bx1x0: begin r4 <=  ((k <=  c) +  /* x */ s3 ==  g) -  e[c[2:0]]; end 4'bx?11: begin r4[7:4] <=  (~& b? c :  k) %  7
      |  f; r4 <=  (g[15:5] &&  e /  3) % 
8; end default: begin r4 <=  a >>  7 <=  (|  k[19:15] /* x */ &  a)
? {h, e, c} :  | (w2[s3 +: 1] inside {4, [2:88]}); end endcase end end case (s3) 3'd3: begin begin if (b |  (~& g[5]
&&  (w2 &&  20)) /  c) begin r4 <=  b ^  ~^ 18; r4 <=  5'sh12 ^  {s3, k, f}; end else begin r4 <=  {PU, k} <<  // y + z
  9 // y + z
  ||  ~ e[s3]; r4 <=	 'hf8 |  (g ? b &  b : /* x */  PN *  f +  d); end end r4 <=  s3; end 3'd1: begin r4[3:0] <=  (c !=  /* x */ d) -  ~| ({e, d} ===  16'd53123); end default ; endcase end 2: begin r4[7:1] <=  $signed((f == 	$signed(h)) <   (d inside {0, [5:80]})); r4 <=  a -  c <=  ~^ b; end 3'b11?: begin r4 <=  c; begin if (- ((d !=  b) <<<  ~| /* x */ 5'sh8)) begin r4[7:6] <=  b; end end end endcase q4 <= r4 + 1; end
endmodule
