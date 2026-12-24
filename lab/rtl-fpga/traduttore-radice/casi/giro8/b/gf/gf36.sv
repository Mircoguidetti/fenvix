module gf36(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [63:0] q0, output reg signed [12:0] q1, output reg signed [31:0] q2, output reg [12:0] q3, output reg [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [10:0] x, input signed [7:0] y); reg signed [15:0] t; t = (x &  h) >  (a >  (8'd140 |  /* x */ 3)) %  3; t =  y~^  e[c[2:0]]; begin if (a) begin t -= ((b !=  g) >>  f) %  7; t =	 {k, y}
      ? k :  + (b &  k) ? d ? x ? b:  x :  a :  s3; end else begin case (s3) default: begin begin if ((d[1] ? 32'd4256521320	~^  d :  t) ^~  ~& (b ^  a) ||  e) begin t =
       c; t += byte'(9) !=  $unsigned(k) <=  f; end else begin t[15] ^= f; end end end -3: begin t =  {s3, 2'(17), PS}	<  s3 <<<  s3; t[13:12] *= ~^ g ^~  ~& {2'(unsigned'(f))}; end 0: begin t[6:3] |= 4'sh6; begin if (| (f &&   (x[a +: 3] ? 'h5e :  e) + h)) begin t[5] =  (c ? f :  {11'(x[0]), g}) ? 'h5d524357 :  a; t[12:12] &= s3 inside {8, [1:34]}; end else begin t =  (16'd58118 ^  (b ? b :  32'd2876596800))<=  h != 
k; t *= c; end end end 4'd1, 0: begin begin if ({x} &&  (~& (h ? f[11] :
       g) ? t[c] :  {g, 5'({3'(k[39:39]), PS})})) begin t ^= (s3 <  ({s3[2:1]} || 
h[27:4])) <<  g -  PN; t =  e; end else begin t[11:4] -= b; end end end endcase end end begin begin if (| (g	<<  x[9:2])) begin begin if (k &&  e inside {6, [3:60]}) begin t =  h inside {1, [1:11]} ? c &&  k  :  {PS, PU}; t[7] <<= {s3, c, g[12:11]} ===   e >>   ~& a /* x */ ? c >  b >>>  1 << {5'(6)} :  y ? (x[a +: 2] ||  h) ~^  20 :  16'shaf1d ? t[3:0] :  g ~^  h; end end t >>= k |  (| h >>  1) *  {2'(x inside {5, [1:61]}), PS, g}; end else begin t =  k; end end t |= 1 && k <<  5 >  (g ? x :  k) *  s3; end f0 = ^ a -  a; endfunction
  wire [2:0] w0 = h[c +: 3];
  assign q0 = {h, s3, g} <  ~| (d <= 
g);
  reg [69:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 22; else casez ({a, b}) 2'd3: begin case (s3) 2: begin r1 <=  PU >>  8 >>>  3 ? e ||  f0(d, f[c +: 3])	:  h; r1 <= // y + z
   9'(20) >  2; end 3'd5: begin begin if (~^ (& b) ==  {c} /  1) begin r1[67:64] <=  {9'(d[4:2]), a}; r1 <=  a; end end r1[33] <=  ^ (19 ? s3[2:2] :   33'b10011011011100001110000010101111 != 
      {PU}); end 3'd2: begin casez (c[1:0]) 2'b0?: begin r1 <= ({c, d, s3[1:0]} ? |
b :  h	<<  4) &&  (h[26] |  c %  1) ^   k[33:5]; end 2'b11: begin r1 <=  -w0[1:0]%  2; end endcase r1 <=  $unsigned(c ~^  h) /* x */ -  k *  f; end 7: begin begin if (f0(~& s3[2:1], c ===  + d) <<<  1) begin r1[d[1:0] +: 2] <=  + // y + z
  (~| e[6:4]); r1 <=  (c // y + z
  ? w0 :
       b ===  s3[2:2]) /  2'b10 ? c
      >  w0 ? k :  ~^ f0(b, 4'd8) :  h; end else begin r1[c[1:0] +: 2] <=  (33'd6108988589 ? d :  d) ? g[11:2] :  a >>  + d; r1 <=  ({8'(c), PU, w0}
      /  7 ? k :  '1) + 
      (f <<<  7 >=  (g[10]~^  e[7]) ^  (c ~^  b)); end end end default: begin begin if (t5'(h[13:7]) +  + e ^ 	e[2:0]) begin r1 <=  (e[7:3] inside {3, [3:53]}) // y + z
  >>>  9; r1 <=  ((g &&  a) +  k ||  c /* x */ >=  /* x */ 33'b111110000111101100101001101101110) /* x */ ^~  (h &&  4); end else begin r1 <=  (s3[2:2] &  d) >>  0 >=  g ^~  signed'(e-  e); r1 <=  9'({b, d[4], e[c[2:0]]}); end end end endcase end 2'b00: begin r1 <=  ((a >>>  0 /* x */ ? e[d[7:5]] :  g) <=  d) >>  6; end 2'b?1: begin r1 <=  signed'(20 >=  f); begin begin if (b) begin r1 <=  b /  3; end end case (c[1:0]) -2: begin r1[65] <= h ===  s3[1:1]	^  w0 !=  4'b1001 >=  d[c[2:0]]; r1[66:31] <=	 b ~^ 
      w0[2:2] %  3 // y + z
  <<  {PU, a, b}; end 6: begin r1 <=  - w0 &&  (3'b100 &&  (b ? a :  e[7:7])); end -2: begin r1[64] <=
 ~^ ((c <  $signed(PS)) +  (s3 +  d)); end -3: begin r1 <= // y + z
   $unsigned(g ? c :  b /* x */ ? f :  s3[0:0]) >  h; end default ; endcase r1 <=  f0(e
%   1, b &  c |  32'd271795681); end end 2'b??: begin r1 <=  (& a <<<  (c
      > 
      14)) - 
      ((f ===  f) <  (b ? d inside {9, [4:72]} :  d)); end endcase
  always @(posedge clk) q1 <= r1;
  always @(posedge clk) begin : b2 automatic logic signed [3:0] t2_0 = (f ? b ===  8'd70 :  d &  b) ~^  g
>>>  5; begin if ((a <=  $signed(18 ^  a)) >>  8) begin case (c) 5: begin begin t2_0 =  t2_0[3:1] >>>  (int'(a) ? 2'd1 :  ~| h[31:31]); t2_0 =  f0(^ (s3 >=  t2_0[1:1]), s3) <<<  h; t2_0 =	 f; end t2_0 =  20'(& /* x */ f); end default: begin t2_0 -= f0($signed(g)	>=  a, r1); begin if (^
t2_0) begin t2_0 <<<= {3{PU}} >>>  2; end end end endcase t2_0 =
 f %  4; end end t2_0 |= b; begin if ((r1[61:0] ? c :  t2_0[c[1:0]]) ==  s3 >>>  8) begin begin t2_0 &= r1[d[2:0] +: 3] <  (a &  b) >  {h[23:7]}; begin if (^ (a *  w0 &  2'sh0) /  7) begin t2_0 *= w0[1] ^ 	w0 >  /* x */ w0; t2_0 ^= c; end else begin t2_0 =  w0[0:0] inside {8, [4:90]} !=  ~ (f ? f :   k !=  w0[2:2]); end end case (e[1:0] + 1) default: begin t2_0 ^= t2_0[2:2] !=  b  <<< 	6 ^~  (w0^~  k[c +: 4] ? unsigned'(a) |  (f[3]
? c[c[1:0]] :  w0) :  h); end 2: begin t2_0 |= g !=  s3 ||   g // y + z
  !=  (k inside {7, [3:54]}) <<  5; end 2: begin t2_0 =   (t2_0[3:2] &&  f) *  ((a ? 1'd0 :  w0) /  7) <<<  9; t2_0 =	 r1; end 1: begin t2_0[3:0] =  (t2_0[c[1:0]] <<  0 ~^  a) >>  9 |  e; end endcase end end else begin case ({a, b}) -2: begin begin if (h[d[2:0] +: 1] !=  'h83 ==  + e -  t2_0) begin t2_0[2] >>>= + c; end else begin t2_0 ^= b &  s3; t2_0[3:3] =  r1 ? w0 :  (t2_0 >>>  2) *  (h[23]	<  ! g); end end t2_0 *= e; end 2'd1: begin casex (c[1:0]) 2'b?0: begin t2_0[3:1] >>>= (d[2] ? k <<<  2 ? e // y + z
  :  s3 >>> 
4 :  (a ||  '1) <<<  8) >=  s3; t2_0[2] = /* x */  f[d[2:0] +: 2] <   2'd2; end default: begin t2_0 =  (a ==  ! (! g)) >  ~ (r1 %   8); end endcase begin if (a) begin t2_0 =  {d, PU, k}; t2_0[3:3] =  9'(f[12:10]); end else begin t2_0[3:1] =  c *  h[21:17]; end end end 2'd0: begin t2_0 =  ~| (r1[d[2:0] +: 2] ~^  d[4:1]	^  ~| w0); t2_0 *= (~| 32'd1348481672? s3
      :  c[c[1:0]]) *  (e /  5); end -2: begin case (d[7:5]) 6: begin t2_0[2] =  byte'(g[15]) >>>  (33'sh166d20b7b >=  h <=  a <  a); t2_0 -= {4{PS}}; end default: begin t2_0[2:0] =  20'({d, g}); end endcase end endcase end end q2 <= f ; end
  logic signed [2:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PU; else begin if (r1 >>  (k ? k[s3 +: 1] ~^  20 :  d[4:1] ^  ~| h)) begin r3 <=  ~& ((b ? 9'(h) :  r1) >>  9); end end
  always @(posedge clk) q3 <= r3;
  byte unsigned r4 = 1;
  always @(posedge clk) begin r4[7:0] <= // y + z
   a inside {0, [3:55]}; q4 <= r4 ^ d; end
endmodule
