module gf1073(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [31:0] q1, output reg signed [12:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input signed [7:0] y); reg [8:0] t; t = $unsigned(a -  c  !=  8'sh55); t -= f // y + z
  >=  ^ d ? PS ? s3[1:1] ? c[c[1:0]] :  b :
       g :  x <  (g ? k :  c); casez (d[7:5]) 4'd2, 2: begin t =  y >>  2 &  y >>>  f[s3 +: 1]; begin if (d[7:6] !=  (a ^~  h[g[4:0]] ^~  (a ? y :  b))) begin t[1] =  $signed(a) >>  0; t =  {b, a}; end else begin casex (d[7:5]) 3'b111: begin t[0] =  f; t =  ~ // y + z
  $signed(d) &  a; end 3'b??x: begin t = // y + z
   (t /* x */ <<  (s3 ||  g[13:6])) %  4'sd5; end 3'bx00: begin t[8:8] =  e >>  3; end 3'b000: begin t |= a +  a  <<<  5 >  ^ k; end default: begin t[4] =  a
      >>>  4 <=  t[5:1]; t[7] =  h[22:3]; end endcase end end end 3'b1?0: begin t =  PU -  g; end endcase if ((signed'(y) ? d :  a) !=  11 <<  2) return x; return t; endfunction
  function automatic signed [3:0] f1(input [3:0] x, input signed [7:0] y); reg [15:0] t; t = h
      <  1
>  f  /  8 *  // y + z
  c; t = /* x */  d; f1 = 14 >>  c %  16~^  | b; endfunction
  byte r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= 61; else begin if ((g |  32'sh115e675e) ^~  c) begin begin if (f0(d> 	f, 16'd9128 ^~  9 ? 14 /   2 :  f)) begin r0[7:5] <=  (d &&  d <<  g[9:9])+  (8'd28 &&  b) %  2; end end end end
  always @(posedge clk) q0 <= r0;
  reg [69:0] w1; always @* begin w1 = e <<<  4 <=  e ~^  ~& s3; case (c[1:0]) -3: begin w1 =  8'sh4a; end default: begin begin if (c) begin begin if (16'sh36d3) begin w1 -= c !=  ~^ f; w1 =  ^ 3; end end end else begin begin if ((r0[s3] +  a &&  d  +  b) &  {f[a +: 1], 1'(h), c}) begin w1 =  $signed(r0) >=  s3 === c; w1[61:25] =  e; end else begin w1 =  {PU}; w1 |= (a && b) ~^  $signed(f); end end w1 =
       b; end end end endcase casez (d[7:5])  3'b10?: begin begin if ({PS, 5'(unsigned'(a <=  f))}) begin w1 =  k[30:30] -  ({b, PU} &  c[3:3]); end else begin begin w1 =
 e[4:2] <=  unsigned'(10) >>  9; w1[17:17] += g; w1 =  c[3:1] <  // y + z
  f &&  c[3:3]	*  s3 &&  /* x */ d %  3'sd2 >>>  8; end end end w1 =  f[12:10]; end 3'd7: begin case (d[7:5]) -1: begin begin if (~| d[6:4] %  8 -  g[c]) begin w1 =  a <<<  5 <<<  f; w1 =	 3'd4 /  5; end else begin w1[47:16] =  a -  f[8:1] >=  {r0[d[7:5]]}; w1 = /* x */  9'((c[3:2] <<  4) /  4); end end end 4'd1, 0: begin w1[50] += ~| d[a +: 4] <<  (h[30:4] ^~ 
      b)  ? (s3	<=  d[7:4]) >>  /* x */ 7 // y + z
  :  c  >>>  5 < 
      k[s3 +: 4]; casex (c) 4'bx?x1: begin w1 =  PN <<<  5; w1 =  (h[c +: 1] ~^  e) %  4 -  f0(r0 ===  PU, 10); end 4'b1x00: begin w1 =  ~^ 12	~^  ~ (a +  k[39:39]); end default ; endcase end 3'd4: begin w1[44:21] = /* x */  r0; begin w1[10] >>= int'(h[28:28]) %  2; end end -3: begin casez (c) 5'd21, 2: begin w1 =  PU; w1 =  c ? b :  ~^ a; end 4'b0?11: begin w1 =  ~^ g; end 4'd3: begin w1[30] *= f[10] /* x */ ? (g[5] ^~ 
a) !=  a :  f !=  'h1b78fb29 >>  2; end default: begin w1[61:36] &= f[8]; end endcase begin w1 ^= ~| b >>  7; end end default: begin w1[18:2] =  f1(e >>>  2, 33'b10101001110011010111101000010); begin w1 <<= (e ===  k[38:38]	===  s3[2]) %  1; w1[d[1:0] +: 1] =  byte'(g ^ 
c /  // y + z
  3'sd2); w1 <<<= h[18] |  k; end end endcase begin case (c[1:0]) default: begin w1[18] =  a; w1 =  ({h, 11'(r0), PS} ~^  s3[1:1]) >>>  9; end 2'd3: begin w1[40:26] &= (b <<  /* x */ 2 ? e :  e) <  t5'(g); w1[37:25] ^= {r0}; end endcase end end endcase end
  always @(posedge clk) q1 <= w1;
  always @(posedge clk) begin : b2 automatic logic [0:0] t2_0 = (w1 >=  s3 !=  d) -  g; t2_0 =  g[14:8]
-  t2_0; casez (c) 4'b?1?1: begin begin if (c[c[1:0]] !=  a) begin t2_0 =  {k, PU}; t2_0 =   b; end end end 4'b1?11: begin t2_0 ^= {2'(c <= 	w1
      ? t2_0 :  e), 3'(r0 +  t2_0 -  d), s3}; begin if ({s3, 4'(r0), g}) begin t2_0 *= ^ k; end end end 4'b0???: begin t2_0 =  a; end 4'b?1?0: begin t2_0 >>= s3; end default: begin t2_0 *= & s3 <<  $signed('0) ? &	t2_0
      ? k ? w1[30:26] :  e[2:1] :  f :  t2_0 &&  h; casex (c[1:0]) 2'b?0: begin t2_0 <<= g; begin if ({PS, w1[69], k[28:17]} // y + z
  >>  12) begin t2_0 =  {h} |  a /  8; end end end 2'bx1: begin t2_0 =  b // y + z
  <<<  f |  $signed(b); t2_0 =  ~| // y + z
  c; end 2'b?x: begin casez (e[1:0] + 1)  0: begin t2_0 += t2_0 >  (e
~^  c[1]) >  (a
? g :  $unsigned(s3)); t2_0 =  ^ c; end 2: begin t2_0 =  e; t2_0 =
       ~& 4'd4; end 0: begin t2_0 =  a &&  h; end endcase t2_0 =  f0(r0 /* x */ == 
(h[29] ~^  g), b ||  g[12:8] >>  6); end endcase end endcase t2_0 &= 9'(g) ? g :
       a
      ? e :  f1(7, w1); case ({a, b}) 1: begin t2_0 =  d; t2_0 =   - (e ^  d |  h); end -3: begin begin if (2'd1>> 
9 ^ 	c) begin t2_0 &= (c[3:0] <=  e[c[2:0]] ? f &  b : /* x */  g[14:5] ||  6)%  16; t2_0 =  b &  (4'd9 ? 3'd1 :  b /  4); end else begin t2_0 |= | 32'd1774198074 %  1 /  16; end end begin if (((t2_0
      ? h :
       d)? 5'd8 :  a ^~  f[6:4]) <=  d[2]) begin t2_0 -= e >=  // y + z
  $unsigned(4'sh2); end end end default: begin case (s3) 3: begin begin if (4'(d) <<   0) begin t2_0 -= t2_0 >>>  (e && k
      >>  6); t2_0 &= a; end else begin t2_0 =  - a <<<  5; end end end default: begin t2_0 =  'h5461407d ? $signed(w1) -  g :  f <<<  'hb0; begin t2_0 =  (a >=  (c[3:1] !=  a)) /  1; t2_0 -= (c ? {PU, f, PU}  :
 s3[0] |  a) ? k !=  h ~^  c>>>  s3 :  e[c +: 2]; t2_0 ^= ~& $unsigned(t2_0) <  (g[a +: 1] || 	e); end end endcase end endcase q2 <= d ; end
  always @(posedge clk) begin : b3 automatic int t3_0 = (r0[s3 +: 1]  <<<  5) /  4 /  5; automatic logic signed [7:0] t3_1 = (d[7:4] >>  6) +  g
||  ('ha5 ? c[2:1] +  /* x */ c
:  r0 ? 9'd346 :  c[2:1]); casez (s3) default: begin t3_0 += 3; end -1: begin case (c) default: begin begin t3_0 |= k[20] // y + z
  <<< 	4 <<  $unsigned(a <<<  f); end begin t3_1 =  (s3 ~^  c) *  (g[c] & 
d); t3_0[c[1:0] +: 3] <<<= f0(t3_0[31:31]  ||  a ~^  f[0], e[a +: 3]); t3_0[15] =  4'sh4 &  {h, g} == t3_0[30:16] <<<  9; end end 1: begin begin if ((r0 ? w1[a +: 4] :  g) ? ~ e :	 ^ d ? d :  & t3_0) begin t3_0[19] =  e >  ~ (w1 ? c[3:3] :  h[d[4:0]]); t3_0 =  $signed(w1 >  e >  ('h1 && a)); end else begin t3_0 ^= e -  5 ==  {w1, b, 3'(e)}	>>> 
(a ? a // y + z
  :  1'b0); t3_1[7:4] -= | $unsigned(h); end end end endcase case (s3)  4'd7, 1: begin case ({a, b}) -2: begin t3_1 *= 3 &&  // y + z
  e[1:1] /* x */ >=  a; t3_0 =  e; end -3: begin t3_1[6] =  4 ==  $signed(PS); end endcase end 3: begin t3_0 =  - {w1, e, e}; t3_0[31:28] =  h[26:10]; end endcase end 3'b10?: begin case (d[7:5]) 4'd7, 3: begin t3_0[29:13] >>= (t3_0 ||  g)  *  (w1 *  9'sh4a) ? k ===  b :  $unsigned(d); end 3: begin begin t3_1 <<<= {e[4:2]}; t3_0[23:20] =  (s3 &&  t3_0[29:7] <<  13)	<<  e; end t3_0[7] =  (2'd2 ^~  b) /  4 <<<  8; end -2: begin begin if (e) begin t3_1 =  d ^~  b &  e	<=  /* x */ t3_0; t3_0[29] <<= | {PU} &  (e[5:4] ^   d) - 
(k ? t3_1
:  d); end end end default: begin begin if ({d, k}) begin t3_1 =  16 -  s3 ~^  f; t3_0 >>>= (h[19:18] // y + z
  ~^  s3) >=  /* x */ (d |  {PS, a, h}); end else begin t3_1 =  $signed(t3_0) -  (a -  4'sh5); t3_0 =  &
b; end end end endcase begin if (e |  b <<  2) begin t3_1[7:7] += ^ /* x */ (d >>>  k); end else begin casex (d[7:5]) 2: begin t3_1 >>>= (32'b1010111100111111110111010111100 ? t3_1 :  g) >=  (e <  g) >=  a>>>  3; end default: begin t3_1[5:1] >>= (c[3:2] <<<  2 &  9'd40) * 
h; t3_1[6:2] =  b ^  4'(32'b10101011100001111101000111011100); end endcase t3_1 =  $unsigned(- g) ? h[27:14] %  7 >=  -  f : /* x */  $signed(c); end end end 3'b1?1: begin begin if (g[11:4] ~^  (1'b1 <=  s3 &&  f0(h, 8'd243))) begin begin if ((b ? | e :  s3) *  k) begin t3_1 =  {4{PS}} ==  (h[g[4:0]] &  2); end else begin t3_1[6:6] ^= g[11:5]; end end begin t3_1 = /* x */  ~^ ((c  ? 16'd40134 :  c[1:0]) // y + z
  >>>  4); end end end end endcase t3_0 &= 4'd6 /* x */ ? c
      |  d ? a :  w1 :  b !=  g; t3_0 =  t3_0; q3 <= b
>>  2 ; end
endmodule
