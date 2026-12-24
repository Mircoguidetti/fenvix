module gf1151(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output [12:0] q1, output reg [3:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [3:0] x, input [7:0] y); reg [4:0] t; t = PN; casez (e[1:0] + 1)  4: begin t =  d[4:0] ~^  ^ t; case (c[1:0]) 2'd1: begin t[2] >>>= f <<<  1
      <=  // y + z
  16 >  ((x ? a :  g[1]) ? a : /* x */  s3[1:1]); begin if (a) begin t ^= y; end else begin t[0:0] =  (f <=  f ? f
: d) + 
      b; t =  PU ? (c >>>  1) -  '1 :  k[a +: 2]; end end end default: begin casex (e[1:0] + 1) default: begin t =
 g %  5; end 0: begin t =  e >>>  8 ||  x <<<  5; t &= y[3]; end 0: begin t[4:2] =  (h &&  (g ||  f)) + 	s3; t[3] =  (+ x ^~  s3)	<<<  1; end endcase t =  & signed'(+ f[c +: 3]); end endcase end endcase f0 = (g <  4 /* x */ ? a :  k ? h :  'h4cf9e351) <<  7; endfunction
  always @(posedge clk) begin : b0 automatic logic signed [11:0] t0_0 = b; automatic logic [0:0] t0_1 = d ? d[s3 +: 2] :  d[6:6] >>  5; case (c[1:0]) 2'd3: begin t0_0 =  {s3} ^~ 2'b11; t0_1 >>>= f0(a, ~| (b >=  g)); end 3'd5, 3: begin begin if (+ ((h &  33'sh1e97e32a9) >=  b)) begin t0_1 =  $unsigned($unsigned(s3)) /* x */ ? t0_1 <=  e[d[7:5]] %  5  :  k *  h; begin if ({2{9'(f |  1'sh0)}}) begin t0_0 =   ~^ (k |  f) <=  g; t0_1 *= s3[0] ~^  f ? & g[14:13] :	 {t0_0, h}; end else begin t0_0 =  b> 
((b ? k :  k) ^~  t0_1); end end end end end -3: begin t0_0 =  c <  g ? t0_0 :  c; end -2: begin t0_0[4] =  {PU}; begin if ((g <<  5) *  a) begin begin if (PS/  2 >>>  // y + z
  0 ===  '1) begin t0_1 =  b // y + z
  >>  5; end else begin t0_0 ^= e >  ((t0_0 ? 'h2e8957e9 :	 g[13:13]) // y + z
  ||  20 <<  c); t0_1 =  ((t0_0 |  b) !=  & t0_0) <<  e; end end end else begin casex (e[1:0] + 1) 4: begin t0_0 =  ^ t0_0[c +: 2]; t0_0 =  e; end 3: begin t0_1 &= t0_0; end default: begin t0_1 <<= (t0_1 ? e :  h)	< t0_1; end endcase casex (s3) 3'b?11: begin t0_0 = // y + z
   (h ? a &  b :  a ? k[38:23] :  b) *  (b +  t0_0[a +: 3] >  d / 
7); end -2: begin t0_0[5:1] =  d[d[2:0] +: 1] ||  ^ h /  5; t0_0[11:7] =  ~^ 'h79; end 3'b1?1: begin t0_1 =  (c[c[1:0]] ? b :  e) <<  9'sh1ed ^  // y + z
  (d ^~  t0_1); t0_1 -= g; end default: begin t0_1 <<= {10'(3 &&  c >=  d[6:6]), 3'(t0_0? d :  g ? h[a +: 3]
: // y + z
   33'd2940980907)}; end endcase end end end default: begin t0_0 |= t5'(t0_1 >>  7 ? 9'b11001101 |  c :  c[0]); begin if (15 <  (+ b <=  {2{t0_0[4]}})) begin case ({a, b}) default: begin t0_0[11:0] <<= f0(k |  d[7:5], k /  // y + z
  4); t0_0 =  ~^ (t0_0 !=  c); end 3'd0, 0: begin t0_0 =
 f0($signed(c[3:0]), $unsigned(b)) ~^  {3{t0_1}}; t0_1 *= b ? 19 ||  ~^ c :  (e[c[2:0]] |  t0_1) <=  k[39:14]; end 2'd3: begin t0_0[8:4] <<<= unsigned'(33'shcbdc859); end -1: begin t0_1 >>= $unsigned(t0_0); t0_0 =  b *  16 ^  + e; end -3: begin t0_0 =  e <=  ~| $signed(h); end endcase case ({a, b}) default: begin t0_0 ^= (t0_0 ? h
      :  - 2'sh0) <  // y + z
  (g |  t0_1 &&  /* x */ d ===  t0_1); t0_1 =  & (g |  s3); end -3: begin t0_0 =  t0_1	&  {a, k}; t0_1 =	 {9'(c), a, e}; end 3'd2, 1: begin t0_1 =  s3; t0_1 =  14 ? t0_1
>>  // y + z
  9  ==  a :  $signed(a); end endcase end else begin t0_0 =  k; t0_1 =  c[c[1:0]] ^~  a; end end end endcase casex (c[1:0]) 2'b1?: begin t0_0[c[1:0] +: 4] =  | c
~^  /* x */ 'h54 <  d ||  d !=  d; begin t0_1 =  d[4:3]; t0_1 =  2'd1; end end 2'd3: begin t0_0 =  + (t0_1 >=  g[d[2:0] +: 4]); t0_1 =  t0_1 ~^  {e[7:7], g[12], d}; end 2'd0: begin t0_0 <<= f ~^ c; end default: begin begin if ({3{7'(f[2:1])}} * t0_1) begin begin if (f ? b != 	int'(b) :  h <=  g) begin t0_1 =  h; t0_1 =  h |  6; end else begin t0_0 *= {9'(f[9:8])} ==  c // y + z
  |  ~| s3 >  g; end end t0_0 =  {2'({k, PU}), e[a +: 2]}; end end t0_1 >>= (h /* x */ ? t0_0[c +: 4] : /* x */  e) !=  t0_1 ===  s3[2:1]; end endcase begin if (k ^  1'sh1 |  d[4:3]) begin t0_1 =  c; end else begin t0_1 =  ~|	(d[d[2:0] +: 3] %  7); t0_0 =  t0_0 %  1 +  s3; end end q0 <= (a
      ^  g[8:3]) /* x */ >  2 ; end
  wire signed [7:0] w1 = $unsigned('0 %  2 ? g : // y + z
   {PU});
  assign q1 = a %  5;
  logic [69:0] r2;
  always @(posedge clk) begin r2 <=  9'('h4 ===  a) +  ({f, PS, h} /* x */ ~^  & h[13:13]); q2 <= r2 ^ d; end
  reg [15:0] m3 [0:7]; always @(posedge clk) begin m3[d[2:0]][7:0] <= g[15:13]; q3 <= m3[h[2:0]] * d; end
endmodule
