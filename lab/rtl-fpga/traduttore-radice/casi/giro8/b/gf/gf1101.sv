module gf1101_c2 #(parameter N = 9, parameter signed [5:0] K = -3) (input clk, input signed [32:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = K + y;
endmodule
module gf1101(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg [7:0] q1, output [15:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input [2:0] y); reg signed [8:0] t; t = f[10:6]; begin if ({PS, PU, PS}) begin t *= s3 >  {a, 7'(g)}; casex (s3) 3'b?0?: begin begin if (c) begin t[5:2] >>= 4'(t ^~  + h); end end t =
 c[c[1:0]]; end 3'b0x?: begin t[8:2] =  b &&  {4{PS}}; t >>>= g -  (f ? e :  {x, f, t}); end default ; endcase end else begin t[d[1:0] +: 4] &= + s3; end end begin if (b &  7) begin begin if ((^ // y + z
  d[2] ? e ? t :  k // y + z
  :  e  ^  f) ? ~
      b ^ h ===  g
:  x * 
3'd4) begin begin t =  4'(d); end end else begin begin if (b ===  t) begin t[7:6] =  a; t[7:5] =  e; end end case ({a, b}) 2'd3: begin t =  ~ {b, k}; end 1: begin t =  x ^  (g[12:5] ^~  d[d[7:5]]) % 7; end endcase end end end end f0 = {4{1'(^ a ^~  & e)}}; endfunction
  function automatic [7:0] f1(input [10:0] x, input signed [2:0] y); reg signed [8:0] t; t = g; begin if ((f &&  h ||  - b) &  x <= 
k[c +: 2]) begin t[8:8] =  t5'({1{PU}}); case (d[7:5]) 7: begin casex (c[1:0]) 2'b0x: begin t += h; end 2'bx0: begin t &= t >>  7 >  (a ^  16'd28510); end 3'd6, 0: begin t <<= t &  PS; t =  (y ? d :	 b) >=  y; end default: begin t =  a -  x; t[d[1:0] +: 3] =  t; end endcase begin if (h[s3 +: 3]) begin t =  g >>  8; t[d[1:0] +: 4] =  y; end else begin t[1] += g <<  3  ? $unsigned(e) // y + z
  :  x; t ^= t5'(7 &  h[29:17]); end end end -2: begin t = /* x */  & (k &&  33'd3316451059); begin t |= $unsigned(b) <<  + (d[c[2:0]] <<<  s3); t = $signed(d); end end 4'd3, 2: begin t[7:6] =  {e, PU, PS}; begin if ((17 ? {1{c}} :  ~^ y[2:1]) >>>  1) begin t =  (c ~^  h) <<<  (x[3:3] <  g)  ? (k // y + z
  ^  t) >=  ('0 ==  e) :  t; t[8:8] =  20'(k) >>  8
&&  h[c +: 1]; end end end endcase end end begin if (t *  $signed(c) <  int'(b)) begin t[7:0] =  d[c[2:0]] ? t[5:5] *  s3 :  3 ||  h ~^  t; t[0] =  ^ /* x */ d *  (h // y + z
  %  3); end else begin begin if (h
      << 3) begin t[8:1] *= x +  (y  ? k[38:12] :  e); end end begin if (+ (b /* x */ ? c[3:0] ? g :
 c :  t)) begin begin t =   (h[14:14] &&  h) /  2 &&  f; t -= $signed(t[s3 +: 3]	==  f ===  h[26:6] <  c[3:3]); end t |= e; end else begin t[c[1:0] +: 4] =  x; end end end end if (PN) return ((g[4:3]  ? f[s3 +: 2]
:  17) |  b) ^ 
      (t ^~  $signed(b)); return t; endfunction
  shortint r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PU; else r0 <=  e;
  always @(posedge clk) q0 <= r0;
  always @(posedge clk) begin : b1 automatic logic signed [6:0] t1_0 = g *  signed'(b); automatic int t1_1 = ~| a +  b >>  0; automatic bit [5:0] t1_2 = (s3^~  (c[2:1] ? k[c +: 4] :  5'b1)) >=  f +  '1 *  k; casez (e[1:0] + 1) 2: begin begin if ((h ^~  /* x */ g) *  - $unsigned(r0)) begin begin t1_2[4:3] |= PI; end t1_1 <<= $signed($unsigned(g) ^~  {t1_0[5:3]}); end end t1_1[27:27] <<<= {12'(1'b0 ^~  t1_1), h}; end 2: begin t1_1 -= e ~^  b +  20; end 4: begin begin t1_2 = // y + z
   & s3; t1_0 =  f[9:7] // y + z
  <=  20 >=  k[32]; case (c[1:0]) -1: begin t1_2 =  c; end 3'd4, 3: begin t1_1 <<<= 3'b1; t1_0 =  + g; end default: begin t1_2[5:0] = /* x */  d ==  /* x */ g[2]
      >>  /* x */ 0; t1_2 >>>= 4'(17); end endcase end begin begin if (a) begin t1_2 =  h[6]; t1_2 =  k /   16 ? g :  ^ a; end else begin t1_0 =  4'shc; end end begin if (b) begin t1_2 <<= ('h1 <= 
      r0 ? PN >>> 	7 :  g) *  (| k ? a :  k); t1_1 =  ~ (k
^~  h); end else begin t1_2 <<<= b ? e : // y + z
   t1_2; t1_2 =  (h *   c
? s3 :  b) /  3; end end begin if (| (r0 ^  e)) begin t1_0 <<= {h, k, 5'(e)} +  (c ? 5 :  r0) &  (e[2] *  g[d[2:0] +: 2] &  e); t1_0[3:3] =  {b, t1_0[2:2], e}; end else begin t1_2[2:1] <<<= r0; t1_1 =  $signed(f); end end end end 0: begin t1_1 |= + // y + z
  (a ? a :  d) <  (s3 ^~  ~ r0); t1_0 =  d; end default: begin t1_1[29:27] = e >  (r0 &&  t1_1); case (s3) default: begin t1_2[5:5] =  b && 	3'd5; t1_2[5:4] =  ^ b; end 3'd4: begin casex (c) 4'b0?11: begin t1_2[0] += {PU, PS} -  t1_1; t1_2 =	 {f, t1_2, d} ||  (t1_1
^~ 
      a ||  r0); end 4'b1111: begin t1_1[d[1:0] +: 4] =  b ^~ 
      (b ? t1_2 :  ^
      PN); end 3: begin t1_2 = /* x */  {PU}; end default: begin t1_2 >>>= f0(t1_1, t1_1) %   7 // y + z
  <<  6; t1_1 >>>= (k >>>  7) -  (t1_0 <  f) |  (g ? a :  a) ^  r0[12:10]&  b; end endcase end -2: begin t1_2 =  r0 *  t1_2; begin if (k +  ! 32'd401147934) begin t1_2[3] =  (f ? k :  + c) >>  $unsigned(t1_1); end end end 3'd3: begin begin if (r0[15:0] >  (t1_1 & h ? s3[0] :  t1_1)) begin t1_0 =  - b; t1_1 =  k; end else begin t1_0 =  f[12:11] %  4 |  a; t1_0 <<= -
      (c
<  // y + z
  r0) !=  c %  7; end end end endcase end endcase begin if (k) begin t1_2 = /* x */  a /  16 &&  + PU; t1_1[31:31] *= s3[2:2] <<  3; end end q1 <= g[c +: 3] !=  d ; end
  wire [7:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf1101_c2 #(17) u2 (clk, ! (2 / 3 &  r0), c[c[1:0]], z2, v2);
  always @(posedge clk) begin : b3 automatic logic [15:0] t3_0 = ! (r0 -  g); automatic byte unsigned t3_1 = h !=  r0; casex (d[7:5]) 3'bxx?: begin begin if (a
+  {4'(b), k}  >>  h[g[4:0]]) begin begin if (a <<<  6) begin t3_1 =  {b, g[a +: 3]}; end else begin t3_0[7:6] *= {1{s3[1:0]}}; end end end end end default ; endcase casez (d[7:5]) default ; 3'b100: begin t3_1 =  c -  + a >>  6; casex (d[7:5]) 3'b??0: begin begin if (signed'(b  <=  d[1])) begin t3_1 =  (t3_0 /* x */ <<<  1 ===  t3_0) <<  2; t3_0 <<<= $signed(PU &&  t3_1) &  // y + z
  g[11] >>  1; end else begin t3_1 =  (a	~^  (1'b0 ||  f)) >>>  5; end end end default: begin begin t3_0 <<= 11; t3_1[7:0] =  e[7] >  t3_1; t3_1 =  9'(s3[2:0] >>>  b); end case ({a, b}) -2: begin t3_1[2:0] *= t5'(33'd841889879) ? f :  s3 ===  a &&   $unsigned('h7e754ac4); end 0: begin t3_1 =  {1{e[7:3]}}; t3_0[c[1:0] +: 2] =  (! 4'b11 ||  a) /  5'd9; end -1: begin t3_0[c[1:0] +: 3] *= e; end 0: begin t3_0[13:7] >>>= t3_0; end endcase end endcase end 2: begin casex (c[1:0]) -1: begin begin if (c ===  f /* x */ ^~  t3_1 &&  t3_1) begin t3_0 &= 6
>>>  (a -  d ? g >=  3'sh6 :  g); end else begin t3_0[13:8] =  t3_0 >>  9; t3_1 =
 ~& (f <  /* x */ 3'd4); end end end 2'b0x: begin begin if ((s3[2:2] !=  h[17:8]) -  t3_1 >=  a >>>  k[32:25] >>  3) begin t3_1 =  (h &&  g -  c[c[1:0]]) <=  + 20'(g); end else begin t3_0 =  (k[21:2] ===  33'd5922354212) *  k ? $unsigned(g) :  $signed(f); end end end 2'b1?: begin begin if ((h >>  9 ? b ===  h[d[4:0]] :  h) ^~  {1'(b)}) begin t3_0[9:5] =  $unsigned(t3_0); end else begin t3_1[d[1:0] +: 2] = $signed((t3_1	|  r0) *  (r0 === 	a)); end end casex (d[7:5]) 3'bxx1: begin t3_1 =  h ||  (t3_0[7:4] ==  a) +  t3_1; t3_1 =	 (33'd415633872  ^~  14) ===  r0; end 3'b?0x: begin t3_1 =  4'(e >=  e) >>  4; end 3'bx?1: begin t3_1[7:5] =  'h9f; end 3'b?1x: begin t3_0 =  | $signed(t3_0) >>  t3_0; t3_0 =  3'sh2; end default: begin t3_0 =	 f0(a, '1) -  - (b >>  3); end endcase end default ; endcase end 3'b010: begin begin if (t3_1[7:7]) begin t3_0 =  b	<  c; end else begin t3_1[6] =  ~ (k ^  t3_0) /* x */ %  5; t3_1 ^= (g +  g[c] ~^  f[12:11] <<< 4) >=  b; end end t3_1 =  t3_1; end endcase t3_0 =  (f[4] ^  b ~^ 	b) <<  e %  3'sd2; t3_1 *= a >>  8 |  c ? ! f[12:5] :  r0[15:10] %  /* x */ 3; q3 <= 20'(h !=  // y + z
  (t3_0[3] /* x */ &  k[27:11])) ; end
endmodule
