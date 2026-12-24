module gf2040(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [32:0] q1, output reg [32:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [3:0] x, input signed [7:0] y); reg signed [4:0] t; t = (x[1:1] ~^  (s3[2:2] ? c[3:3] :  y))  <<<  9; begin if (b /* x */ ^~  (1'd0 ||  y  %  3'sd2)) begin t &= f[d[2:0] +: 1]; end end casex ({a, b}) 3'd0, 0: begin case (d[7:5]) 4'd6, 3: begin t =  | /* x */ ('0>>  y ^  e); end 4'd2, 1: begin case ({a, b}) 2'd1: begin t >>= f[6:2] // y + z
  ? ~^ (8'b1101001 ? s3:  x) :  y[s3]; end 2'd2: begin t[4:4] =  $unsigned(! x[1:0]); end 3: begin t =  x[3:1] /  4'sd5&&  /* x */ e; t =  h[23]; end default: begin t =  $unsigned({x, PS}); end endcase begin if ((h[1] ? d[3:0] :  x[2]) -  t +  /* x */ 4'(c <<  s3)) begin t[3:1] <<= ~& a &&  h; end else begin t =
 (s3 >>> 	{4{s3}})
      + 
e[2]; end end end 4'd1, 0: begin t =  k; t[4:0] &= e ==  a &&  y /  1; end default: begin begin if ((int'(b) ===  $signed(s3)) <<  1) begin t[3:1] -= & k[20:20]; t[4] ^= (f <  a) >>>  /* x */ 0; end else begin t >>= 32'sh3f32c03f +  h; t =  a; end end end endcase end 2'b0x: begin t[2] =  $unsigned(k >=   b); begin if (t) begin t[4:2] =  k ^~  g; t[2:2] >>= 4'she; end else begin t -= k; end end end endcase f0 = ^
(d && 	h)
      /  16; endfunction
  function automatic signed [9:0] f1(input signed [10:0] x, input signed [2:0] y); reg [4:0] t; t = f[7]; t *= b; begin if (signed'(! y) ===  c) begin begin if (k) begin t =  b ? t /* x */ >=  /* x */ c[c[1:0]] :  c; begin if (h) begin t =  + y -  (b &  a) |  (1'd0 ? h :  a /  3'sd2); t += (d &  g) !=  g; end end end else begin t[2:1] >>= (k ? e[s3] <=  d :  9'(x)) >>  x[s3 +: 3] - 
f; case ({a, b}) -1: begin t[4] =  (g[d[3:0]] >  f) >> 
('hfe >>  1) ||  (y ? a :  b) ^~  x[7:6]; end -2: begin t[4:4] =	 ~& (d[s3 +: 3] >  ~&
x[c +: 2]); t <<<= y; end 3'd0, 3: begin t =  + x; end 3: begin t[3] >>= {a} |  b ? b :  {7'(3'b100), e} &&  (c ? s3 :  e[a +: 2]); t -= f[8:8]; end default: begin t[1] =  4'd0 *  a ===  (h ^~  g[15:14]  ^  (c ~^  b)); end endcase end end case (s3) 4'd2, 0: begin t =  (3'd5 ===  h) -  ^ a; end 3'd6: begin casex (c[1:0]) 2'b??: begin t[3:1] -= {a, d, k} <  g *  f[s3 +: 3]; t ^= ! c ? b :  '1; end default: begin t[2:0] &= a; end endcase t =  d[7:5] >= 
d[a +: 2]; end 3'd1: begin t =  d; end endcase end end f1 = t[4:2]; endfunction
  always @(posedge clk) begin : b0 automatic logic [2:0] t0_0 = $signed((k[3:0]	&&  h) === 	13 // y + z
  <  PI); automatic logic [30:0] t0_1 = c[2]; automatic logic [11:0] t0_2 = d[3]; t0_2[c[1:0] +: 1] =  ~ (^ (h ^~  t0_0[2:2])); t0_1[27:27] =  {k}; t0_1[29] *= (t0_0 ? 16'd22831  ^  10 :  t0_1)
      |  b; q0 <= - g /  5'd9 ; end
  logic [2:0] w1; always @(*) begin w1 = + c &&  k[29]; begin if ({2'($unsigned(k))}) begin begin w1 =  (f0(e, h) ? k[36:3] >>>  s3 :	 s3
-  d) ||  (g ? w1 :  b); begin if (20'(| g)) begin w1 =  (b & c ===  d[4:2])
      <<<  s3; w1 =  (w1 &&  '0) ^~  (k /* x */ ~^ 
'h5a6cd810 |  /* x */ -	b); end else begin w1[2:2] =  $unsigned(c[3:2]) |  {3{a}}; w1 <<<= g[7:5] <<  2; end end begin if (b >= 	w1 || f %   3'sd2) begin w1[1:1] =  ~ (^ a >=  f); end else begin w1 =  + h; end end end w1 =  e; end else begin w1 >>>= & ((k >=  c[3:3])
-  & // y + z
  f); end end begin if (($signed(a)  ? a :  s3) <<  4) begin casez (c) 4'd3: begin w1 =  b <<<  // y + z
  7 <<<  3 <  d; end 4'b0???: begin begin if (k[34:19] >>  6 <=  t5'({k[28:11], 12'(c)})) begin w1[1:0] =
 $unsigned(a) /  3; end else begin w1 =  c; w1[2:2] -= k +  e; end end end 4'b0011: begin w1 =  - 4'(h); case (c[1:0]) -1: begin w1[0:0] =  d <<<  0; end default: begin w1 &= b; end endcase end 4'b0?00: begin begin if ({PS, h, k}) begin w1[1:0] -= (a ? {k[s3 +: 1], g} : // y + z
   byte'(f)) -  b; w1 <<<= w1[1:1]; end else begin w1 =  11 <<  8 ? s3 :  $unsigned(a) ? f :  f0(a, 8'd147); w1 =  (k ^~  g[s3 +: 1]) /* x */ -  k[35:34] ^~  (h !=  c ||  s3); end end w1[2:2] =  20'(e[c +: 2] ~^  {c, s3[2:1], PU}); end default: begin w1 =  w1 >>  8; w1 ^= d[c[2:0]] <  f <<  2; end endcase casez (c) -3: begin begin w1[1:0] ^= 20'(h <=   b ? w1 :  w1[2:1]); w1 =  ~(f[0] /  // y + z
  5); w1 =  g %  5'd9 <<<  9'sh1b6; end end 4'b??00: begin begin w1 |= (a | 	5 > f[6:2]) >>> 
      4; w1 <<<= (c <  5'd12	^~  {f, a, e}) /  2; w1 >>>= $unsigned(c); end end 5'd20, 0: begin begin if (f <<<  (d &&  d) !=  s3 <   14 >  d >>  // y + z
  2) begin w1 >>>= (h >>  0)-  9'sh1af; end end end -1: begin casex (c) 4'bx?0x: begin w1 =  ($unsigned(g[6:0]) ===  (4'b110 ? g[14:8] :  a)) -  h; end 4'b111?: begin w1 =  s3 !=  ((c[2:2] |  8) ==  b /  2); end 4'b?1x1: begin w1 =  g <  k ==  signed'(c) >>  e; w1 >>>= {f}	<<  7; end 4'b0?1x: begin w1 =  (f[8:3] ? a :  h) <= 
      s3
      |  g; end default: begin w1 =  a ? PN >  b :  18; w1 >>= ! b; end endcase case (c[1:0]) default: begin w1[0:0] <<<= a <<  0; end 2'd2: begin w1 =  | b; end 2'd2: begin w1 *= {f} >>>  (w1 <<<  a /  3'sd2); w1 -= ! (f ? f[10:1] /* x */ :  h); end endcase end default: begin w1 =  k[18:1] /  4 >=  'h39b3b5b9; begin if (^ {g}) begin w1[2:1] =  {1{9'(h[c +: 3])}}; end end end endcase end end end
  always @(posedge clk) q1 <= w1;
  always @(posedge clk) begin : b2 automatic logic [2:0] t2_0 = $unsigned(s3[0]); t2_0 =  $unsigned({s3, 4'(a /  2)}); begin if (f >=  (a  >>>  c[3:3]) /  7) begin t2_0[0] += w1 -  ^ 14 ===  c; casex (c[1:0]) 2'b?1: begin t2_0 =  f0(g, h[19:12] <=  b); casex (d[7:5]) default: begin t2_0[0:0] =  e[6:3] ===  h; end 3'd1: begin t2_0 =  {8'(g), s3, PU}; end 3'b01x: begin t2_0 |= 'h55e698f6; end 3'bx?x: begin t2_0 =  {d} ~^  f0(c, h); end 3'b0?x: begin t2_0 =
       32'she1aac4c8; end endcase end 4: begin t2_0[0:0] = /* x */  (t2_0 !=  e) > 	! (e ||  d[d[7:5]]); t2_0[0] >>= c; end 2'b?0: begin case (e[1:0] + 1)  4: begin t2_0 =  f1(s3 /  16, e[c[2:0]]); end 3: begin t2_0 =  | {2'(s3), 3'(s3)}; t2_0 =  h[g[4:0]] &  + {2'(f[8]), e}; end endcase t2_0 *= {g, b}; end default: begin t2_0[2:2] =  | g; end endcase end end q2 <= (s3 ? h :  {a, 10'(h)})  ^  t2_0[2:2] ; end
  always @(negedge clk) q3 <= | 3'd7;
endmodule
