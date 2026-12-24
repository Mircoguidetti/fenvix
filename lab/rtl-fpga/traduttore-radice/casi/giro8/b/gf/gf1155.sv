module gf1155(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg signed [32:0] q1, output reg signed [7:0] q2, output reg signed [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input signed [7:0] x, input signed [2:0] y); reg signed [8:0] t; t = byte'(a)
~^ 
b; begin if (| g[14] ==  y -  b >=  16'd15967) begin t >>>= k +  4'sh3; end end f0 = h <<<  7; endfunction
  function automatic [9:0] f1(input [7:0] x, input [2:0] y); reg signed [8:0] t; t = ! (b << 
      32'd4019723363); begin if ('0 %  2 <<<  7) begin casez (d[7:5]) 3'b?00: begin begin if (k[22:6] <<  e +  5) begin t ^= | a; t >>>= d[4:2] +  (16'd3350 <  (t ? b :	 a)); end end t =  (3 ? b <<<  f :  PI) ? (d ~^  h) /  2 :  f; end 3'b?10: begin t[7] =  e &&  {y[0]}; end 3'b1?1: begin t =
       int'({2{PU}}); end default: begin t =  ^ ((e[d[2:0] +: 1] ? g[3] :  8) ==  8'b10100); end endcase end else begin casez (s3) 5: begin t[d[1:0] +: 4] =  (c ? 9'sh19b :  33'b101001010010010010101101000110001) /* x */ >=  s3	+  t <<<  t; end 5: begin begin t += t; t >>= {k, g, t[c +: 3]}; t =  b >=  (a >=  g[13:10]) <=  int'({3'(f[s3 +: 1]), PU, g[7:3]}); end end 3'b111: begin t[3] =  h; begin if (t) begin t ^= d ? e ^~  /* x */ c  ==  k :  h; t =  d ===  (x &&  a); end else begin t =  b !=  (t
      |  y); t <<= (a ? 1'sh0 /  16 :  5'sh0 >=  x) *  16'b1000010010111001; end end end default ; endcase end end begin if (f[5] ? d  :  g) begin casex ({a, b}) 2'b10: begin begin if ($signed(f  &&  b *  x[5])) begin t =	 b *  (| t	~^  4); t =  (k <  f) %  5'd9 ? c : /* x */  {d, t} &  e; end end t[7:7] -= - c[3:3]; end 3'd6, 1: begin begin t[d[1:0] +: 3] = /* x */  t <<<  g[c]  >  // y + z
  (d ~^  d) &  a; t =  e *  f <=  y; t =  d ? e[d[2:0] +: 2] <  'h39645367 :  $signed(x); end casez (e[1:0] + 1) 0: begin t[7] >>= (b ? h :  f) <<  3 &  $signed(f ~^  g[d[2:0] +: 2]); t[8:6] -= f /  5'd9 <=  f /* x */ /  4; end 3: begin t = // y + z
   ('h1 ^~ 	g)
      &  (e[3:2] |  s3) ~^  f[9:1]; end default: begin t =  $unsigned(e) ||  k-  {e}; end endcase end 2'bxx: begin t[2] =  {x, 9'(~^ h)} <<  1; case ({a, b}) default: begin t[6:1] &= '0 >>> 
g[13:6]; t[3] =  $signed({6'(d), 3'(d)})	? (y ==  // y + z
  b) <<<  8 :  h; end 3'd1, 1: begin t =  +	(~|
      y) >>  1; t =  unsigned'(~& g); end endcase end default ; endcase end end f1 = ~^ e; endfunction
  always @(posedge clk) begin : b0 automatic logic [31:0] t0_0 = ! ((b ? g	:	 d[7:7]) >>>  8); t0_0 =  (g >>  // y + z
  1)
      +  // y + z
  (a -  /* x */ (f &  f)); t0_0[c[1:0] +: 2] =  & (b -  k[a +: 2]) !=  g[15:14]; casez (s3) 3'b?10: begin t0_0[31:18] &= ~& d[2:1] >>  7; casez (c) 5'd18, 1: begin begin t0_0[29] |= & k; t0_0[28:28] >>>= (h // y + z
  /  7 <<<  t0_0) %  // y + z
  2; t0_0[29:19] =  4'(~^ (d[7:7] &&  b)); end end 4'b?10?: begin begin t0_0 <<<= (g+  f) *  ({b} /  16); t0_0[23] ^= {12'({8'(t0_0), k})}; t0_0 =  g[5:5]; end t0_0[17:9] += g[c +: 4] /  5 &  h ||  g; end 4'b0?0?: begin t0_0[31:26] -= s3 ^  (d ^~  a) <<  /* x */ 1; end 4'b101?: begin begin if (& e &&  (h[22] |  33'b110000011100100011111101100011) >=  - a) begin t0_0 =  9'(4'd0) >= 
'h4b7d04e8; end end t0_0 =  | s3 <=  f; end default: begin t0_0[30:11] =  'h3098b348	!=  (f
? k
      :  s3); end endcase end 4'd12, 0: begin case (s3) -2: begin begin t0_0[25:12] =  f *  e[2:0]; end t0_0 =  d // y + z
  <  t0_0[18:8] <<<  4; end default: begin t0_0 += f; end endcase t0_0 >>= h; end 3'b001: begin begin if (b <<  8) begin begin if (~| (f1(15, s3) ~^  f ===  t0_0)) begin t0_0 -= 20'(a ? g :  4'sh6); end else begin t0_0 =	 s3; end end t0_0 =  {7'(h)}; end else begin t0_0 =  c &&  c / 	1 <<<  h[d[4:0]]; t0_0[28:25] =  $signed(s3) -  (t0_0 ? s3 ? a:  b :  h); end end end 3'b1?1: begin casez (d[7:5]) 3'b?0?: begin begin t0_0 += d /* x */ >=   (~^ h /* x */ !=  b); t0_0[c[1:0] +: 4] =  f; end end default: begin case (s3) 1: begin t0_0 =  $unsigned((f >=  a) %  3); t0_0[25] =  $unsigned(k ^  k); end 1: begin t0_0 =  s3 >>>  9; end 4'd4, 3: begin t0_0 =  {g, g, t0_0[29:6]}; t0_0 =  int'(s3); end 6: begin t0_0[23] *= $signed(b) %  3; t0_0 |= {f, 12'(g[14:0]), PU} <<<   6; end default: begin t0_0 <<<= e
      >  ~|
c; t0_0 =  - e <<<  5; end endcase begin t0_0[d[1:0] +: 4] =  ((g ||  s3[1:1]) ===  int'(19)) % 	2; t0_0 <<<= ! 4'd14; end end endcase t0_0[27:21] =  $signed(~ {t0_0}); end default: begin casex (d[7:5]) 3'b110: begin t0_0 =  (d ^~  c[2:0]) <<<  // y + z
  (d ~^  b) ? k[38:26] :  e[6]; begin if (- (e &  h)) begin t0_0 = // y + z
   ! (b ===  f <<  s3); t0_0 =  a; end else begin t0_0 =
       k <<<  3; end end end 3'b1x0: begin begin if (4'd12 <  (d
      &&  g) ==  unsigned'(s3)) begin t0_0[30:29] =  b >>>  ((14 // y + z
  ===  16'sh6dd7) >=  a); end else begin t0_0 =  (f ? d: /* x */  b ===  c) |  b; end end casez (s3) -2: begin t0_0 =  d; t0_0[13:13] =  {h}; end 3'b0??: begin t0_0[31:22] = f[a +: 2]; t0_0 =  a /* x */ ||  d[5:2] +  t0_0
-  (b >>  8); end endcase end 3'b11x: begin t0_0 <<<= c; t0_0[23:20] =  b  >>  3 &&  t0_0 <<<  3; end default: begin t0_0[16:10] >>= d; end endcase t0_0[c[1:0] +: 2] =  (k[37:15] >  t0_0 &   e) >=  f; end endcase q0 <= signed'(k) *  g ; end
  reg [2:0] r1 = 1;
  always @(posedge clk) begin casez (d[7:5]) 3'b0?1: begin begin if (~& (8'b1100 %  4'sd5)) begin r1 <=
       9'sh173 &  (^ 4'sh7  ? a ? a	:  4 :  k *  f); casez (c[1:0]) 3'd4, 3: begin r1 <=  $unsigned(b); r1 <=  ^  b -  f[9:0]; end 2'b00: begin r1 <=  g[a +: 3] ===  s3; end endcase end end casex (c[1:0]) 2'b11: begin begin if (d) begin r1 <=  e[6:6] ~^  (g ? h :  3'sh3)  >  g; r1 <=  {10'(k ===  b), 9'(b), PS} !=  ('h40645f07 -  d ? e : /* x */  $unsigned(c)); end else begin r1 <=  k >>>  5 >>>  7; end end casez (e[1:0] + 1) 0: begin r1 <=  byte'('0) &  f -  // y + z
  h; r1 <=  unsigned'(~^ d); end default: begin r1 <=  e; r1 <=  f % 	1 +  (d <  g !=  h); end endcase end 2'bxx: begin r1 <=  k[36:35] >  h; r1[1:0] <=  c  -  (h ~^  g[8:5]); end -3: begin r1 <=  PN - 
      ((c <<  9)
      -  b); end 2'bxx: begin begin r1 <=  g; r1 <=  {1{PS}}; r1 <=  - d ^ 
      e; end end default: begin r1[2:2] <=  f[7:6]; begin if ($unsigned({g} >  4'b1000 /  4'sd5)) begin r1 <=  a ? + /* x */ 9 :  b; r1 <=
       (a ? d :  5'sh1a) /  // y + z
  3'sd2 ||  a ^  f <=  9'sh84; end end end endcase end 3'b01?: begin r1[1:1] <=  {h, 6'(f0(g[11:5], d /* x */ ~^  s3))}; begin if ($unsigned(s3) <=  (g & 
g)) begin begin r1 <=  b; r1[2] <=  byte'(unsigned'(h) ~^  h <  h); end begin if (g ? {h[a +: 2], a, k} :  signed'(c[2:2]) ~^  s3) begin r1 <=  g ^~  1'd1; end end end else begin r1[2:2] <=  k ==  (e ~^  /* x */ b *  f); begin if (e <  ($signed(d) ==  unsigned'(b))) begin r1[2] <=  f ? a	%  4 :  d -  g[10:10]; end else begin r1[1:1] <=  f0(g, & 'h1) <<  4; end end end end end default ; endcase q1 <= r1 ^ d; end
  logic [3:0] w2; always_comb begin w2 = 4'd13; w2[3:2] &= a ||   g[7:5]; case (d[7:5]) default: begin w2 += 2 &  (s3 ^~  (h &&   a)); end 3'd1: begin w2[3:3] =  32'd3550379760 <  a>=  $unsigned(e); end endcase end
  always @(posedge clk) q2 <= w2;
  bit [5:0] r3;
  always @(posedge clk) begin r3[5:5] <=  33'd798208797; q3 <= r3 ; end
endmodule
