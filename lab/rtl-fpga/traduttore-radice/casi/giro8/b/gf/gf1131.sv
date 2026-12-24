module gf1131(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [7:0] q1, output reg signed [3:0] q2, output [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [10:0] x, input [2:0] y); reg signed [15:0] t; t = & 2'sh0 <<<  4 ? ^ {t[4:3], h, f} :  g[a +: 2] >>  (e ^~  e); begin if (h <<<  3) begin t =  int'(e ||  13 ^  x[9:8]); t &= {PU, PS} +  8'b11100000; end else begin casex (c[1:0]) 3'd0, 0: begin t[6] =  x[s3 +: 4] >=  unsigned'(s3); t[12] = // y + z
   $signed(k ^  d) ||  t; end 2'bx0: begin t[d[1:0] +: 3] =  g /  3 %  3; casez (d[7:5]) -3: begin t =
       t; end 3: begin t += ^ (4	^  y); end default ; endcase end 2'bx1: begin casex (e[1:0] + 1) 4: begin t =  h %  5'd9 <<  $unsigned(d) ? ! 3'b11 *  (a^ 
c) :  16; t[14:9] *= ~& ($signed(e) +  (k
? h :  a)); end 0: begin t[15:15] <<<= $signed(s3[0:0] >=  a >  c[1:1]); end 2: begin t *= ~ d[0] /* x */ ==  a <<< 2; t[10:8] ^= '1
      == ((y ||  c) &  - d[3:0]); end default: begin t[c[1:0] +: 1] =  | (3'b100	>> 
      2 << 
t); t <<<= {e} %  5'd9; end endcase t -= 3'b101
^  (s3[2:0] &&  PU) |   x[a +: 4] <=  4'(c); end 2'b??: begin t[1] =  t[15] ===  (PN ^~ 
h >=  3'd6); end default ; endcase t =  e[s3] >>>  4 ==  {x, 2'(! b), 4'(s3)}; end end casex (c[1:0]) 2'bx0: begin t =  f[5] // y + z
  -   ~& $signed(s3); case ({a, b}) 3'd2, 0: begin begin t *= c[c[1:0]]; t =  byte'(h ^~  a * 	h); end begin if (9'(x[c +: 2])	>>>  5 !=  a *  ~&
      y) begin t =  & (f ? x &&  b : // y + z
   |g); t[8:5] =  + {PU, g[c +: 2], f} ? h :  a; end else begin t =  f[7:3] > 	x; end end end 2: begin t[15] |= e /  7	&&  e ^~  d; end 5: begin t =  {PU, 12'(3'sh3)}; case ({a, b}) 5: begin t[c[1:0] +: 4] &= x; end 3'd2, 0: begin t =	 {2{b}}; end -1: begin t =  x *  a; end 2'd1: begin t =  'h4; end endcase end 3'd4, 1: begin t ^= x[s3 +: 4]; end endcase end 3'd3, 2: begin t =  (h ? k[a +: 4]:  a ? k
:  y) %  4'sd5; end endcase begin if ((d >  d) >>  /* x */ 6) begin t = $unsigned(e); t[9] += (~t[14:12] <=  a) <<<  7; end end f0 = $signed(h) <=  | (s3[2:1] ~^  f[11:0]); endfunction
  function automatic [3:0] f1(input signed [3:0] x, input signed [2:0] y); reg signed [15:0] t; t = d >=  8'd247  ? k // y + z
  :  $signed(t <<  4); begin begin if (b) begin t =  c[1:1] *  $unsigned(c[1]) %  16; end else begin t =  & e; case (s3) 4'd2, 1: begin t =  ~& (f *  h[1] |  'hf8); end default: begin t =  c >=  (c
      |  f); end endcase end end begin if (g[15:4]) begin begin t >>= x >=  ! 0; t =  (c <<<  33'sh12fe6316c %  7) %  2; end end end case (e[1:0] + 1) 2: begin t[1] =  (2'd0
& c) /* x */ >>>  7 ^~ 	c <<<  2; end 0: begin t =  {4'(f[2])} ^  a; t[9] -= f[9:7] >=  k[d[2:0] +: 4]; end default: begin casez (c) default ; 5'd29, 0: begin t =  y >  a; end 4'b010?: begin t =  ~^ b >>   7; end endcase begin t *= {a} ? s3 :  g; t |= (7 && 
g[7:7] ^  11) <<<  6; t =  19 >  (32'd2995920243 ? e[7:6]	:
       f); end end endcase end t[d[1:0] +: 1] =  $signed(c[2:1]); t &= $signed((b > 	y) <<  y); f1 = f; endfunction
  reg signed [3:0] m0 [0:7]; always @(posedge clk) begin m0[c[2:0]] <= g ~^  (b ~^ 
      (a ? h :  PS)); q0 <= m0[c[2:0]] ; end
  always @(posedge clk) begin : b1 automatic integer t1_0 = ~^ a; t1_0[31:16] -= (e ? ^ d :  b) ? c +  3 ? f /* x */ <<  2:  d :  9'(e) >=  {f[9:8]}; case (c) -1: begin t1_0[28:2] =  d; end 5'd19, 2: begin begin begin if (~ PN <=  b) begin t1_0[27:25] =  f <<<  2
<  e; t1_0 =  ~& (e[s3 +: 3] <<  9); end else begin t1_0 =  ({f, e, PU} ? 4'd3 :  7 ? 33'sh8aed6032 :  c) ^  (a||  b); t1_0[20] &= (f >=  (g ||   PI)) %  5; end end t1_0 =  h[30] /* x */ <<  6; casex (c[1:0]) default: begin t1_0 =  (d && 	d <  t1_0) >=  ($unsigned(4'd10) ? '0 >=  a :  f); end 2'bx0: begin t1_0 =  b /  3'sd2; end -3: begin t1_0 <<= b <<  // y + z
  0; t1_0 =  e %  4'sd5; end 2'd2: begin t1_0 =  b; t1_0 =   t1_0[5]; end 4: begin t1_0 <<= t1_0; end endcase end end -3: begin begin if (b) begin begin if (c[1:1]) begin t1_0 =  (e ^  h |  a) <  $signed(h); t1_0 =  &2'd1; end end end else begin t1_0 =  f1(h, $signed(t1_0)); begin if (e &  k  / 	4'sd5) begin t1_0[18:18] =  ! s3; end end end end t1_0[c[1:0] +: 2] =  g; end default ; endcase case ({a, b}) -1: begin t1_0[2] = $unsigned(k); t1_0[30] += | d *  h[d[4:0]]; end 7: begin t1_0 =  PI; end 3'd1, 3: begin t1_0[31:31] =  e <=  a ? (s3 /* x */ !=  a) >=  d :  c ^~  c; end 2'd1: begin t1_0 =  s3; begin if (f1(f <<  3, t1_0)) begin case (c[1:0]) default: begin t1_0 ^= a ~^  e; t1_0[15] =  & {a, h}; end 3'd2, 0: begin t1_0 -= e >>  5  >>>  k; t1_0 =  s3 ^  {b}; end 2'd2: begin t1_0 -= $signed(1 -  g); end 3'd0, 2: begin t1_0[27:16] -= ! g ? g[14:5] :  t1_0 ||  f >  7; t1_0[d[1:0] +: 1] =  (e[6:4] ? a :  f ^~  5'shd) ? ~^  (s3 %  8) :  $unsigned(f[8:7] &&  k); end -1: begin t1_0 <<<= & b	%  4'sd5; t1_0 =  h /  7 ^~  (b <  f[11:2]
^  e); end endcase t1_0 += (d[a +: 3]  ? ~^ e[7:4] :  d[s3 +: 4]) ^~  k; end else begin t1_0 &= e[6] >>>  5; end end end default: begin begin t1_0 += h *  (b &  d << 
      10); begin t1_0 =  b <<  2 ===  f1(33'd774710084, c); end end case (c[1:0]) -3: begin t1_0[d[1:0] +: 4] >>>= 16'she748; t1_0 =
 t1_0	||  k <  g; end 4: begin begin if (h &  // y + z
  (c >=  k) /  7) begin t1_0 =  {c[0:0], b}; end end t1_0[28:11] = /* x */  ~&
(g -  (h[23:18] >  d)); end 2'd3: begin t1_0 =  e ? s3 :  e; end default: begin t1_0[29:29] += f // y + z
  *  (f[d[2:0] +: 4] -  d) >  {h, PS}; end endcase end endcase q1 <= a %  2 +  ($unsigned(c) <<  7) ; end
  reg [15:0] m2 [0:7]; always @(posedge clk) begin m2[g[10:8]] <= a >>  6; q2 <= m2[c[2:0]] >>> 1; end
  wire signed [35:0] w3 = 5'sh3 ? {1'(h)} ===  PU :  'hac;
  assign q3 = b |  '1;
endmodule
