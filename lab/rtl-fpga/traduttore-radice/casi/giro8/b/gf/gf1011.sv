module gf1011(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [0:0] q1, output reg [3:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [10:0] x, input signed [7:0] y); reg signed [4:0] t; t = h[18] ~^  e; casez (d[7:5]) 3'd7: begin t =  'h2 ? PI :  x ===  (e |  d); t[4:1] <<<= $unsigned(g[d[3:0]]) ? ^ c :  s3; end 3'b0?0: begin begin t = /* x */  (^ x |  x) -  (4'(19)  <<<  4); end end 3'b00?: begin t[2] |= &
      d	? 20 :
 {10'(a)}; begin if (~^ (c /  4'sd5 ==  'h5)) begin casex (d[7:5]) 3'bx?0: begin t[1:1] =  s3; t ^= + (g[12:0] &&  s3) |  10
      +  d; end 3'b0?1: begin t >>>= ~|
      (x <<<  8 >>  8); end 0: begin t =  | (d !=  h); end 3'b01?: begin t =  ~ (x >  e /* x */ &&  f); end endcase end else begin begin if (x <  g) begin t =  $unsigned(k) ^  $signed(a ^~  s3); t >>= $signed(a ? f[11:4] :   t ==  t[4:4]); end else begin t[4:1] =  (e[s3 +: 2] >>  5) % 
5; end end end end end 3'b00?: begin case (c) 2: begin t[4] =  (a >  18 ? h :
       'hd ? y[s3 +: 4] :  '1) +  // y + z
  $signed(d); begin if (int'(12 <=  a) +  {a}) begin t =  {PU, 11'(t[4:4])}	&&  ((g	? t :
 1'b1) ? k[s3 +: 2] :  t[3:3]); t >>= ! ((k ? b :  e) // y + z
  |  e); end else begin t <<= (g ^  a) >=  f +  {k, x}; t =  $unsigned(d %  // y + z
  5) ~^  c[1:0]; end end end 4'd15: begin casez ({a, b}) 4: begin t =
       ((x ? x :  t) ? t ^~  f :  a) !=  + t; end 2'b10: begin t =  $signed(t) ? g <=  f /* x */ :  f[c +: 2]; end 2'b00: begin t =  x & 	{PU}; end 3'd2, 0: begin t &= y; end endcase casez (s3) 3'b??0: begin t =   x[a +: 1] &  ~^ // y + z
  d; end 3'b000: begin t =  18 &&  (e // y + z
  &&  t &  f); t |= 8'b1110110 *  32'sh850f6fa4; end default: begin t =  byte'(c[3:3]) ^  int'($unsigned(c)); end endcase end 5'd16, 3: begin t =  1'd0; end default: begin t <<= $unsigned(4) +  (PS +  c >=  x[d[2:0] +: 4]); end endcase t >>>= | unsigned'(14) +  t; end default: begin begin if (k) begin t *= (g[15:12]	|  e) >  9; end end end endcase begin begin if ((d &&  y[2:1]
? 9'd388 &&  s3 :  a) ^~  - (t ===  y)) begin t <<= c[3:2]; end else begin case (c[1:0]) 3'd4, 0: begin t =  unsigned'(x >>>  // y + z
  7) ? 9'(x[9:3]	||  h[31:19]) :  x; t =  c /  7 <<  4'b1010 ~^  h[9]; end 7: begin t = /* x */  f; t ^= a; end 2'd0: begin t &= PI; end default ; endcase t =  a <= 	(x ? c :  c) &&  (s3 != 
      b) <=  (g[13:7] |  d); end end case (e[1:0] + 1) 4: begin t[2:0] =  b ^  h &  /* x */ (e ? c :  k); t >>>= int'(d); end 0: begin begin if (19 *  t) begin t[1:0] =  c *  s3; t[4:3] =  & (y ||  g) ===  f; end end end 1: begin begin if ({t}) begin t[1:1] =  c[c[1:0]] >>>  0 ||  x[10:9]; t[0] =  e[3]; end else begin t += 4'd2 >>  8 ? t[4:1] :  g[3] <=  /* x */ b; t =  x; end end end 1: begin begin if (a +  (a  < b) ? 4'('h2) /  4 :  g) begin t += e[5:4] ===  b; t[3:2] += {f[12:9], a, 8'($unsigned(3'd6) <  k[a +: 4])}; end else begin t -= d; t =  (h[30:27] >>>  5 !=  b) *  {12'(d)}; end end end default: begin begin if (($unsigned(s3) !=  c <<  a)	>  (e[6:4] ^~  h /* x */ <  /* x */ f)) begin t =  b <<  (t
? e[7:2] :  b -  b); t =  (f ? x :  d) &  y *  k // y + z
  >=  PI; end end casex (c) default: begin t[3:3] =   {k, e, c}; t[2] >>>= c; end 4'bx?x0: begin t =  ~^ (PS ^~  9'(t[3:1])); end 4'd15: begin t *= $signed(f) %  1; t =  '0 *  d; end -1: begin t =  |
a
      <=  (b !=  d); end endcase end endcase t[0] =  b &  (1'b0 ? c
      * a :  $unsigned(9)); end if (~| ({c, PU} /* x */ >>>  2)) return {1'(y[7:0])}; return t; endfunction
  function automatic [7:0] f1(input [7:0] x, input signed [7:0] y); reg [4:0] t; t = $unsigned({s3}); t =  g; casex (s3) -1: begin begin if (d[5:4]) begin begin if (4'd13 % 	8) begin t |= x[4:2]; t[2] += b; end else begin t =  & (b <<< 	b); end end end else begin t =  x[s3 +: 1]
~^  {10'($signed(c)), c, d}; t =
 {2'((y ? h :  h[21:8]) <=  y)}; end end t[4:3] >>= k[21:14]; end endcase begin t += s3; end f1 = b ^~  {s3, a}; endfunction
  reg signed [2:0] r0;
  always @(posedge clk) begin r0 <=  {7'(d >  h)}; q0 <= r0 ^ d; end
  bit signed [9:0] r1;
  always @(posedge clk) begin casex (c) default ; 4'b1?xx: begin r1 <=  (b ~^  s3) !=  '0 &&  (d /* x */ ? ~| 'h0 :  h <<  2); begin if (d) begin case ({a, b}) 3'd3, 3: begin r1[8:1] <=   h; end default ; endcase begin if (signed'(e[d[2:0] +: 2] &   b <  c[2:2])) begin r1 <=  (s3 >=  /* x */ k ? c *  3'd0 :  r0)
? {g, a, e[6:2]} /* x */ :  d[5:1] >>>  (d >>   h); end end end end end 4'd5: begin r1 <=
 c; end endcase q1 <= r1 + 1; end
  bit [5:0] r2 = 0;
  always @(posedge clk) begin case (s3) -1: begin begin if (b) begin begin r2 <=  14 >>>  5 <<<  a ===  k >>>  5; r2 <=  {a, PU, b} -  ~ (r0[2:2] /  16); r2 <=  | int'(~&	a); end end else begin begin if (~| (b &&  r0 ? 4'(h[27:3])  :  e[7:7])) begin r2 <=  (s3 ? s3 :  h) &&  k[d[2:0] +: 3]; end end end end end endcase q2 <= r2 ; end
  always @(posedge clk) begin : b3 automatic logic signed [31:0] t3_0 = ^ (h >  r0); automatic logic signed [15:0] t3_1 = h // y + z
  -  r1; automatic logic [69:0] t3_2 = k[30:7] +  (5'b1100 -  h[27:27] <  1'd0); begin if ((g <<<  7 ? ~& h :
 s3[0:0] /  3) |  // y + z
  (17 ||  f)) begin begin if (h[a +: 2] ||  b ===  k) begin t3_0[1] =  ~ (r2[0] >=  ~ r2); t3_1 =  (1'd1 ? r2 ^  f :  t3_2) ^~  d[7:4] /  3'sd2 /  3; end else begin t3_2 =  {PS, PS, PS} *  d[7:6]; begin if (g? 'h22 :  h) begin t3_0[21:19] =  ({9'(s3), e} |  (12 /* x */ ||  12)) %  3'sd2; end end end end begin if (c == 
      c ? 9'shaf *  // y + z
  t3_2 & 
t3_0 :  d[1:1] %  4'sd5) begin casex (s3) 7: begin t3_2[31] =  {11'(f ^  a)} // y + z
  -  f1(f -  r0[2:2], e[7:5] ? h[23] :  s3); end 3'b??1: begin t3_1[14:14] =  ~| /* x */ (t3_2[66:59] // y + z
  +  f[10:8]); end 3'bxxx: begin t3_1[4] <<= ~| f0(c, k[12:4]/  5'd9); t3_1[14] =  $signed(b); end 4'd14, 3: begin t3_2 <<= c; t3_2 <<= t3_1[6:0] >>> 2; end default: begin t3_1[c[1:0] +: 3] =  f1(32'sh570b4d7, + t3_2[23]) ==  /* x */ (h >>  6
& 
      5); t3_0[21:8] =  f[d[2:0] +: 4] <  (f
      >  9'd499 ^~ 
e); end endcase end else begin t3_2[33] =  t3_1[7:7] ^~  c <<<  8; begin if (e^  ('0 |  $unsigned(t3_2[56:12]))) begin t3_1 =  9'({2{s3}}); t3_1 >>= (r1[9:0] >>>  8 ? t3_0 :  b ===  c) >>>  ({PU, PS, PU} <  a); end else begin t3_2 = /* x */  unsigned'(& t3_2); t3_2 =
 t3_1 ^  ~& {PU, PS, e}; end end end end end else begin t3_2 |= k; t3_2[40:3] =  r0[2]
===  h; end end t3_0 =  | {PS, b}; begin t3_2 =  (17 |  e) *  (c[c[1:0]] &&  d[3:1] &&  // y + z
  {r1, r2}); end q3 <= r0 |  ~ 20 >>  (4
      ^  PS) ; end
endmodule
