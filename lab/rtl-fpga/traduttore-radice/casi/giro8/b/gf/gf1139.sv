module gf1139(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [32:0] q1, output reg [31:0] q2, output [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input [2:0] y); reg signed [4:0] t; t = a; begin if (a  |  t
      %  2) begin begin if ({2{f}} ? ('0 ==  t[4:4]) <<  17 :
       (g >=  a) >> 1) begin begin if (g[15:14]) begin t =  c >>>  4; t += {4{e[2]}}; end else begin t >>= 20'(1'd0 / 
      4); t[0:0] <<<= ~& f[d[2:0] +: 2] ==  d <<  7; end end end else begin t[1:1] =  h // y + z
  ==  d >>  2; end end t =  g <=  k -  k >  ^ (a +  g); end else begin begin if (e[2:1] %  5) begin t =  $signed(e); t ^= 'h4 ^~  g >>  3; end end end end f0 = a &  (g !=  s3) >  (e ~^  d); endfunction
  function automatic [3:0] f1(input signed [10:0] x, input [2:0] y); reg signed [4:0] t; t = x ? g :  a; t =  y; t >>>= c[3:1] %  7
      > 	s3; f1 = b >>>  3 <<<  s3; endfunction
  always @(posedge clk) begin : b0 automatic logic [47:0] t0_0 = e ? e[1:0] :
 3'd3; automatic logic [3:0] t0_1 = ~^ (d[4] >=  (e <  a)); automatic logic [3:0] t0_2 = h %  5'd9 ? | a :  {2{h}}; casex ({a, b}) default: begin begin if (! (k ? c :  g ^~  t0_2)) begin t0_1 *= t0_0 *  (g
~^  // y + z
  s3[1:1]) <  f1(g	>>>  6, d); t0_0 =  signed'(4'd1 // y + z
  >>  5); end end t0_1 =  $unsigned(b >> 
      8); end 2'b1?: begin casex (e[1:0] + 1) default: begin casez (c[1:0]) 2'b11: begin t0_1 ^= a <<<  1; t0_1 =  f0(d >>  (h[g[4:0]] ==  f), (c ? f :  e) >>  0); end -1: begin t0_1 =  8; end 2'b11: begin t0_0[47:34] =  ((k |  f) ^ 	t0_0[34:26]) <  (d ? t0_1 |  s3[1:1] :  a >=  b); t0_1 &= 1'sh1 &&  // y + z
  g; end 3'd5, 3: begin t0_0[13:4] -= 9'(a); end endcase end 3: begin begin if (h) begin t0_0[28] =  $signed(! /* x */ e); end end t0_2[3:2] =  $unsigned(a); end endcase end 2'b11: begin t0_2 =  - d ^~  (k  ? {e, PU, e} :  t0_1); end 2'b?x: begin begin if (- (t0_1[1] *  /* x */ k)) begin t0_1[2:1] ^= {2'(t0_1)}; end else begin t0_0[38] =
 c *  (b	+  h[2]) ^~  h[6] <<  d; casex (s3) 3'b?x?: begin t0_0 =  ~^ (a <<<  4); t0_0 =  t0_2; end 3: begin t0_0[27:15] =  c[1]; t0_2 =  h; end 3'd1: begin t0_0 =  $signed(t0_1); end default ; endcase end end end endcase begin if (d *  d ||  $signed(c)) begin begin if ((f[11] ~^  {t0_0, d}) &  a) begin t0_0[18:16] = /* x */  (~| a ^  4'b1100) <<  d; t0_2[2:2] -= ~| t0_0 ==  k; end else begin case (e[1:0] + 1) 2: begin t0_2 =  t0_1 ^~ 
      t0_2[1]; t0_0 <<<= s3 >>  6 !=  t0_2; end 4: begin t0_1[2] =  {4{PU}}; end default: begin t0_0 |= {PU, t0_1} ===  k[c +: 3]; end endcase end end end end q0 <= 32'sh33113d2c ; end
  reg [69:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 0; else begin r1 <= // y + z
   {k} &  (b ? h[23:15] :  b
      ~^ e[3:1]); r1 <=  PU; r1 <=  a -  (g ^  a); end
  always @(posedge clk) q1 <= r1;
  always @(posedge clk) begin : b2 automatic logic signed [69:0] t2_0 = r1 <=  r1[66:63]; automatic logic [69:0] t2_1 = r1 <  b >=  r1[50]; begin if ((g ? f[5:1] :  d) ? {3{a}} +  a :  b) begin begin if ((h[1] /* x */ ||  k) <<<  5) begin t2_0 =  {8'(1'sh0), r1[s3 +: 2]} <  (c ? k :  c[3:3]) && 
      e &  /* x */ r1; begin t2_1 =  f1(10, s3); t2_1 |= {2{f}} &  b
>= 
      (b ==  d); end end end t2_1 =  g & 
(a !=  g[d[2:0] +: 3]
^~  s3); end else begin t2_1 =  (2'd3 >  t2_1 ||  a) &  $unsigned(r1[66:18]); end end casez (c) default ; 4'b11??: begin begin if ((e <=  {b, PS, PU}) >>>  1) begin begin if ({r1, d}) begin t2_0 <<= ^ t2_1 ^ ^ (k >>   8); t2_0 ^= | (d !=   f); end end t2_0 =  s3; end end t2_1 -= $signed(11); end 4'b01?1: begin case (d[7:5]) 4'd7, 3: begin t2_0[48:41] += ((r1[a +: 1] ~^ d) !=  e) *  t2_1; begin if ({b}) begin t2_0 =  9 !=  f; t2_0[30] = /* x */  {2{d}} ^~  (t2_0[57:34] <<<  t2_0[23:15] |  e[6:5]); end else begin t2_0 =  {a}; end end end -2: begin t2_0 =  '1 ~^  (h ? f[s3 +: 1] :  d) / 	4'sd5; t2_1[69:62] ^= t2_0; end default: begin begin if (t2_0[18] -  {t2_0, PU, 11'(PU)}) begin t2_0 =	 (g <<<  1 ==  'h3) >>  6; end end end endcase end endcase t2_1 =  20'(f[9:8]) // y + z
  +  s3 ? {r1[14]} ==  k :  r1 %  3 ==  /* x */ e[6:3]; begin if (f0(~| (c[0:0] <<  5), (5 ? f[9]
      :  r1[62:27])	<<<  9)) begin begin if ((t2_0 ===  e[d[2:0] +: 1]) >>  (17? r1 :  k[c +: 1])) begin case (s3) 3'd5: begin t2_0[c[1:0] +: 2] =  ~| (b <=  g ^~  /* x */ 33'd674596305); end 7: begin t2_0 &= t2_0 %  4 ^ r1; end 3'd0: begin t2_1[63:62] <<<= 15; end default ; endcase begin if (b ==  r1[51:1] ^~  t2_0 // y + z
  ^  b) begin t2_0[51:34] =  (b >  $signed(e[3])) >>>  3; end else begin t2_1 =  !	f1(1'sh1, e*  r1); t2_1 =  8'shce; end end end else begin casez (d[7:5]) 3'b1?0: begin t2_0 =  $unsigned(g[d[3:0]]); t2_0 =  t2_1[s3 +: 1] /  5'd9 <=  (b & 	h) ? c <<<  6 :  $unsigned(k[15:15]); end default ; endcase end end case ({a, b})  -2: begin t2_1 =  s3; begin if (signed'(c >  (a &&  d[5]))) begin t2_0 >>= f[c +: 1] // y + z
  &  $signed(g); end end end endcase end else begin case (c) default: begin t2_1 =  ((c ? b :  r1) !=  ! b)
+ 
(f ^~  b ^~  e); t2_1 =  b >>>  5; end 4'd11: begin casez (s3) 3'b01?: begin t2_0 =  ~^ (1'd0 <  signed'(g)); end 7: begin t2_1 =  $signed(s3) // y + z
  ||  (f[10:9] ? t2_0:  d)
      >=  e; end 3'b?11: begin t2_1 =  t2_0 >  {f}; t2_0 -= (t2_0 ==  s3)	>>>  6 ? g[10:3] ? {g} :  s3 :  a ? b ^  // y + z
  r1 :  t2_1[35:2]; end endcase end -2: begin begin if (c[3:3] ==  (4 ~^  t2_1)) begin t2_1 <<<= g; t2_0 =  {a, PS, k}; end else begin t2_0 =  33'sh9df11fc5; t2_1 =  (f ^~  // y + z
  c) <<<  unsigned'(k[c +: 4]) +  (4'shc ||  4'd10); end end t2_1 =  f ==  k[a +: 3] ? b : /* x */  t2_1 <  17 >  2'd0; end endcase t2_1 =
 f[0:0] -  d; end end q2 <= f1(b <=   b, f1({d, t2_0, PU}, s3 ? a :   f[s3 +: 2])) ; end
  wire [7:0] w3 = f1(h[31:3] ? s3 ==  g  :
       {f[12:12], d, PS}, g);
  assign q3 = s3 /  3 >=  b;
endmodule
