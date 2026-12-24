module gf1125(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg signed [3:0] q1, output reg signed [31:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input [2:0] y); reg signed [8:0] t; t = (e ? t :  y >= x) -  (s3 << 	3); begin if ((k !=  e[7:6]) >>> 
3  |  b <<<  8 ^  t) begin begin if (x[a +: 4]) begin t =  s3 %  3'sd2 %  3'sd2 ^ (y ? k[27:24] :  f) >>>  8; casez (c[1:0]) default: begin t =  t ^~  b; end 2'b0?: begin t =  1'd1 ? f[9:9] :  6; end endcase end else begin begin if (t &  (t ? e /* x */ :  f) /* x */ >=  c) begin t =  9'sh2e *  t[s3 +: 2]; t =  x; end end t[6:0] =  (c[c[1:0]] ~^  x[c[2:0]] !=  c) !=  PU; end end end else begin begin if (e[3:0] <<<  ($unsigned(x) ===  e)) begin begin if (e) begin t[3:2] =  b ===  (y ||  t) ? t[c +: 3] :  b; t =  ~& $signed(x ? b :  c); end else begin t >>= 4 >=  x; t[c[1:0] +: 1] =  b; end end end end end end t *= (y >>>  0 ^~  k) ==  9'd478 >>>  7; casez (c[1:0]) default ; 3'd1, 1: begin t[2] =  f ==  ~&
1; case (c[1:0]) default: begin t =  k[25:12] ==  (f ||  g[c]) >=  c; t =
       11; end 2'd0: begin casez (s3) -2: begin t[8:3] =	 + f[a +: 3]; t =  k; end 3'b110: begin t[7:4] =  int'(b) /* x */ >>  c; t += {y, x, 2'(d[s3])} &  ^ 13 >>  b; end 3'b1?0: begin t += $unsigned(int'(g)); end endcase end -1: begin t =   | (+ k)  &  c; end -2: begin begin if (unsigned'(unsigned'(b))) begin t =  $signed(s3 <<  2 !=  g < 
PU); t ^= 16'sh1149; end else begin t =  k >  d &&  d /* x */ -  13 /* x */ &&  s3; t[7] =  ($signed(x[6:5])	? 9'(a) :  t) // y + z
  ? c %  4'sd5 :  t; end end end endcase end endcase f0 = h; endfunction
  always @(posedge clk) begin : b0 automatic int t0_0 = $signed(b // y + z
  ^~  k) ||  /* x */ 16'd50126 ~^  s3; case (s3) 4'd2, 1: begin t0_0[4] = /* x */  + (! PS); begin if ({2{b}}) begin t0_0 =  unsigned'(e[7:3]); end end end 1: begin begin if (20'((h ? f :  h) /  5)) begin t0_0 =  (d[7:7]
? t0_0
      :  k) >=  f /* x */ !=  // y + z
  ^ t0_0	+  k[s3 +: 1]; end end case (c[1:0]) 2: begin t0_0[25] &= s3 ? {d[7:2]} :  f0(e[1:1], s3 ||  '1); end 3'd4, 3: begin t0_0[31:31] =  k ^  3'd6? (h ? f[11:10] :  k) ~^  PN >>  3 :  {1{e}} *  // y + z
  b; t0_0 =  ~&	g; end 0: begin case (c) 5'd15, 3: begin t0_0[20:18] =  $unsigned({4'(k), PS} >  3); end default: begin t0_0[d[1:0] +: 3] =  (c[3:2] ? '0 :  a ^~  g)	/  4; end endcase t0_0 =  $signed(e); end default: begin t0_0[28:28] =  k
% 	7 >=  (b <  4'd8); begin if ({h}) begin t0_0 =  c <=  k <  e ||  {f, 6'($signed(h))}; t0_0[13] =  a /  2 ~^  | s3[2:2] >>>  8; end else begin t0_0[18:18] = /* x */  {b, k, PU} /* x */ <<  3; t0_0 =  g; end end end endcase end endcase begin if (k[c +: 2] &  9'(t0_0 <=  2'sh0)) begin t0_0[29:0] =  c[3:3] !=  c ===  (f[11:8] // y + z
  ~^  c[2]) <  g[c]; end else begin case (c[1:0]) 6: begin casez (c[1:0]) 2'b11: begin t0_0 =  f[3:1]
      ||  a <<  9; end 2'b10: begin t0_0[22:21] =  e; t0_0[27:25] =  33'd1466293971 &&  t0_0; end 2'b11: begin t0_0 += {f, d}
      ^~  h[15]; t0_0 =  32'd1844911821; end default ; endcase t0_0 =	 - /* x */ (k /  8); end 3'd0, 2: begin t0_0 &= {PS, e, PS}; begin if (+ ((d ^  d)	&  b >>  /* x */ 4)) begin t0_0 =  $signed(d %  4'sd5 ==  signed'(h)); end end end -3: begin begin t0_0 -= a ? b ==  h ||  h  <<<  0 : /* x */  c[c[1:0]] ||  '0; end end -2: begin case (s3) 3: begin t0_0[12] >>>= d; end 4'd10, 0: begin t0_0[15:9] -= {4{e}} |  a; t0_0 =  '0  ^  s3; end default: begin t0_0 =  (! c ~^  g /  4) %  4'sd5; end endcase casex (c[1:0]) -2: begin t0_0[20:16] =  {1{k}}; end -2: begin t0_0 =  k -  (b <  k)	>=  {2'(k)}; t0_0 >>= $unsigned(9'd69 >>  d ==  e); end default: begin t0_0[30:29] =  ! /* x */ f ||  ('1 <  a ? a :  h); end endcase end default: begin t0_0 =
       {e}; t0_0 =  - /* x */ 32'shc16baa2d; end endcase begin if ('h5ab0f27a *  s3 <<  2) begin t0_0[13:5] =  h[s3 +: 2]*  (b ^  f); t0_0[26:23] =  17 !=  // y + z
  a >>  3 |  g[12:11] *  'h3fa13025; end else begin t0_0 =  g[14:0]; end end end end begin t0_0[31:1] =  h; t0_0[30:0] |= h &  // y + z
  a ===  c === 
{2{s3}}; end q0 <= {d, PS} ; end
  logic [2:0] w1; always_comb begin w1 = b; begin case (c[1:0]) 0: begin w1[2:2] =  h; w1 =  s3; end 2'd1: begin begin if (c) begin w1 >>= (s3 &&  (k ? b :  f[2])) // y + z
  <<  /* x */ 5; end else begin w1 =  5'd18 *  f[10] &  e; w1 *= k
      +  (g[3:1] ? 2'sh2
%  3 :  c); end end w1[0] =  a >=  s3 /  7; end default: begin begin if ((w1 &&  f +  /* x */ w1) >=  (f ==  f)) begin w1 *= e; w1 += a |  k[d[2:0] +: 4]; end end begin if ((d ? f0(w1[2:2], s3) :  w1 /  4) ~^  (s3
      ^~  16'd16202) >=  (w1 !=  c[c[1:0]])) begin w1 =
       b; end else begin w1 =  20'(f // y + z
  ===  d); w1 = 'hcd <=  c <<<  8 ==  h <<<  h; end end end endcase w1 =  e; begin begin if ($signed(- $signed(1'd0))) begin w1 |= w1; end end w1[1:1] =  f0(a, $unsigned(0) &  c); begin w1 >>= 9'(h); w1 += 32'b11001101011011111111111100001100; w1[2:2] =  {c, d, w1}; end end end begin if ((3'sh6 ||  {2{c}}) ^  k) begin case (c) -2: begin casex (c) 4'b?0x?: begin w1[2] >>= f >=  (e >=  e); w1 =  f0(h, w1) -  (h[17:7] -  20) <<  6; end 4'bxx00: begin w1 =	 (c[2:2] <=  11 &  byte'(d))  <  w1; w1 *= f <<  /* x */ 0; end -2: begin w1[2:0] += b +  ~& (| h[27]); w1[1:1] -= ((d ? e :  e)	? b :  b |  18) /* x */ ===  ~| /* x */ {f}; end 4'b??1?: begin w1 =  (5'd5 <<<  + w1[1:0]) *  d; end endcase end 4'd3: begin casex (s3) 3'b10?: begin w1 >>= $unsigned(g ===  b ? a :  b); w1[2:2] *= PU; end 4'd0, 3: begin w1 =  (PN %  2 ? ~ g :  s3[2] |  f[11:10]) ||  k <=  {f, 10'(c)}; end 3'bx1?: begin w1 =  9'({PS, s3, b}); end endcase w1 -= {k} *  k; end default: begin case (s3) 3'd2: begin w1 -= (f	&&  g) +  w1[1:1]; w1 <<<= f0(g[13:9], ~ g &&  w1 &  a); end default: begin w1 =  (& s3 !=  // y + z
  2) *  signed'(f ? s3 :  e); end endcase end endcase end end end
  always @(posedge clk) q1 <= w1;
  always @(posedge clk) begin : b2 automatic byte t2_0 = d *  w1 %  3'sd2 ^~  d; automatic logic [15:0] t2_1 = (a ? & g:  d)
      <<  1; automatic logic signed [0:0] t2_2 = 33'd6833518508 &&  /* x */ w1; t2_0 |= ^ (t2_2 ~^  t2_0) ? k %  3'sd2
|  t2_2 ===  s3[1:1]
      :  h; t2_1 =  (t2_2 &&  b) >>>  2'd0 ==  (t2_1
===  g>>  w1); begin if ({c, 11'(c)}) begin begin if (e) begin begin t2_1[d[1:0] +: 1] =  ~^ ((b==  g[10:0]) >>  h[g[4:0]]); end end else begin t2_1[c[1:0] +: 1] =   b>=  $signed(1
-  '1); end end end else begin case (c) default: begin begin if (f0(e[6], b *  c)) begin t2_2 += ({b, s3, t2_2} !=   8'b10101001) -  f0(t2_2, t2_0); t2_1[13:13] &= $unsigned(a) ? (g |  k) &  h :  t2_0[s3 +: 2] <<<  c /* x */ !=  c; end else begin t2_0 += (e ? d
:   c[2:0] ? t2_0 :  g[9]) ? f[1] :  d >> 
      7; end end end 5'd20, 1: begin t2_0 =  {PU} <<<  e	~^  // y + z
  14; end 4'd6: begin t2_2 -= (b |  h ? a // y + z
  :  a) %  5; end 5'd21, 0: begin t2_1 =  ~| (s3[2:2] +  d[7:7] ~^  t2_1); begin if ({b, 8'(t2_0[6:0]), w1}) begin t2_0 =  - s3 ~^  $unsigned(a) ? t2_0[d[2:0] +: 3] ||  // y + z
  g :  k /  3'sd2 ===  s3 +  t2_1; end else begin t2_0 <<= (&
      a ? + 'h8e :  & k) >>  h; end end end endcase t2_0 =
 & e[5] <  t2_0 ~^  $unsigned(g); end end q2 <= - h <  s3 // y + z
  *  (e <=   d) ; end
  reg [31:0] m3 [0:7]; always @(posedge clk) begin if ((k ^~  {12'(c), 5'(g)})  >>  f) m3[c[2:0]] <= a +  (d <=   g); q3 <= m3[c[2:0]] + e; end
endmodule
