module gf1019(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [31:0] q0, output reg [31:0] q1, output reg signed [31:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [7:0] x, input [2:0] y); reg signed [4:0] t; t = 'h758d2312; casez (d[7:5]) 3'b011: begin begin if (e ? 32'd149186632 :  PS) begin begin if (y ^  (PU ? t :  c[3:1]) ? ~| d[0] :  e[6:6]
      >  '0 <<<  b) begin t[3:3] =  | (s3[2:2] ===  y[0:0] <=  s3[2:1]); t[3:3] =  f[12]; end else begin t =  int'(e) <=  h[29:29] ? h :  ~ d[a +: 2]; end end end end begin if (k[38:37] &  d[7:4]) begin t =  byte'(5'b10010); begin if (~| y[0]) begin t[4:1] =  9'(~| g); t =  h; end else begin t = x
      <<<  (x ? b ^~  c :  e); t >>>= (f[a +: 4] -  x[7:7] ===  /* x */ k[23:14]) >  f[11:8] * (g >  g[11]); end end end else begin t |= c[2] >= 
20 &&  ~| x ? + (s3 &&  a) :  f <<<  3; begin if (^  ((a ? f :  k) &  (k[a +: 2] ? d[s3] : t))) begin t =   b; t[0] =  ~ k[c +: 2] // y + z
  >>  $signed(x ? t :  k); end end end end end 3'b000: begin begin if (k *  s3[1:0] %  3 ? f[7:6] <  33'b10000101111001111000100101001001 :	 y) begin t >>>= e -  (d ^~  c) && 
      (('h7 ? x :  'h594f5d75) &&  b *  c); end else begin case (e[1:0] + 1) 4: begin t |= h[26:26] ~^  k; t =  &
g[12:7] ? 33'd1012807449 :
 {c}; end 1: begin t =  ((t ? f // y + z
  :  t) ^~  a) +  d; end default ; endcase begin if (16
      ? 4'(+ d) :  - ('h3 /  3)) begin t =  c; end else begin t =	 {PS, g}; t =  t5'(a) // y + z
  <  x; end end end end begin if (11  <  (e? h:  s3) >=  f >>>  2) begin begin if (b) begin t =  3'b101
>= (b %  8	? int'(d[5]) :  33'd5585925676); t =  b >  // y + z
  (f[c +: 1]
      <  - c); end else begin t =  y >=  // y + z
  (17 ? a :  y) &  {PU, x} ===  g[a +: 3]; t[1] *= (b ? b : /* x */  k[36:22]) %  3; end end t >>>= PU >  t &&  f; end else begin begin t =  (33'sh11609713c << 2) /  3 >>  6; t[0] =  (d >=  h |  4) >>  h; end casex (s3) 3'b1xx: begin t += {6'(k[c +: 3] ^  // y + z
  e[3]^~  h[31] !=  h), s3, d}; end default: begin t[2:0] &= {9'($unsigned(4 ===  s3))}; end endcase end end end 3'b111: begin t =  $unsigned(t) |  ! d[c[2:0]]; t =  c ==  ((b  ? 20 :  f) ||  c); end 3'b011: begin case (e[1:0] + 1) 0: begin t =  (k[6]	&  g[13:13]) >  ((e[7:5] ? h :  d) <  (e &  f[c +: 2])); t[1:1] =
       ~| (g ? ! e[2:0]  :   s3[1:1] ==  // y + z
  d); end 1: begin t =  d[7:3] <<  7; end default: begin begin if ((k[a +: 2] <<<  (s3[2] >>  c[2:0])) * 
      (x[s3] >  k ? b :  b)) begin t &= d; t[2:0] =  a ==  t; end else begin t[3:1] += s3; end end end endcase begin if (b +  k[d[2:0] +: 1]) begin t =  g[c] ? g :  t; end else begin t[3:3] =  f ||  e; t =
       3'b100 ^  (a <<  8
? $signed(d[7:0]) :  b); end end end default ; endcase casez (c[1:0]) -1: begin t =  $unsigned(e) ===  signed'(b); begin if ((k[d[2:0] +: 2] ? a :  s3) ? t[4:4] <<<  t :  c) begin t <<<= ((k |  k) <  x[s3 +: 2]) // y + z
  >>  | (e & 14); end else begin t <<= (t >>   ~ d) /  4; begin if (unsigned'(c &  f) >  (d ||  x ==  x)) begin t <<= $unsigned(a |  h); end end end end end default: begin t =  1'sh1; end endcase t = // y + z
   ^ (a
      >=  y) &  {2{12'(s3)}} %  3; f0 = f && 	g[c +: 1] *  a !=  b /* x */ %  16; endfunction
  function automatic [7:0] f1(input [10:0] x, input signed [2:0] y); reg signed [15:0] t; t = d
      >>  2; case (s3) 3'd7: begin begin t =  $unsigned(c ? c :  x); begin if (s3) begin t =  |
      d; t =  a ~^  f; end else begin t += ~| 2'd1 >=  (g &&  (b ? s3:  3'd6)); t[15:15] =  (s3 <<  a %  5) %  5; end end casez (c[1:0]) -3: begin t[15] ^= (h[26:21] ==  d &   e << 	3) <=  c[2]; end default: begin t =
       4'b1011; t =  ~& (PU &&  (s3 &&  x)); end endcase end casez (d[7:5])  3'b??0: begin t[d[1:0] +: 4] ^= g
      >>  $signed(b	? f :	 c); end -3: begin t[11] =  s3 +  x; begin if (f >  20'(t[10:9])) begin t[13] =  int'(x) <<  2; t[c[1:0] +: 1] =  $signed(d); end end end 3: begin casez (c) 6: begin t[5] =  d /  4'sd5; t[13:3] &= b; end 4'b0?00: begin t =  (d[d[2:0] +: 1] !=  4 &&  h) *  (x[a +: 4] ~^  h); end 4'b1110: begin t[c[1:0] +: 4] =  ~ (b &  g); end 4: begin t &= (e ? b /* x */ :  d) %  3'sd2 ? x ? s3 /  4'sd5 : h[26:20] /* x */ :  5'b10; t[13:12] =  f %  3 +  f; end default: begin t[3] =
       d[c +: 3] &  f; end endcase end endcase end 4'd5, 3: begin begin if ({6'(s3), 8'(c), PS}) begin begin if (y[0:0]) begin t =  y ==  t |  | (0 >=  c); end else begin t =  k *  'h0; end end end else begin casez (c[1:0]) 2'b00: begin t =  {3{6'(s3)}} *  (g ~^  ~^ f); end 2'd0: begin t =  $signed((b ? t :  c) ? k :  a ===  g); end 2'b?0: begin t =  s3; t =  ~& x // y + z
  <=  ((d ? s3 // y + z
  :  k) &&  k <=  b); end 2'b01: begin t =  (k[30:18]
||  x[c +: 2]) <<<  1 |  1'b1; t =  $unsigned(e[5:2] >>  /* x */ 7 &&  d); end default: begin t -= a; t *= $signed(s3) // y + z
  ? - b :  a &&  d /* x */ ? 'h5fc874bc :   e; end endcase end end end 4: begin t =  h
<=  a %  3; end default ; endcase f1 = e & d[7:3]; endfunction
  reg signed [47:0] w0; always_comb begin w0 = d[6:1] ||  f0(f &&  s3, d); w0 =  {d[s3]}; case (c[1:0]) 2: begin begin if (e[5:4]) begin casez (c[1:0]) 2'b0?: begin w0[37:25] |= h >>  9; w0[d[1:0] +: 3] =  b; end 2'b00: begin w0[47] -= {PS}; end 2'b?1: begin w0 -= k ? a /* x */ :  a; w0[4] *= {b, k, 6'(w0)}; end default ; endcase begin w0 =  $unsigned(d -  w0 >=  b); w0 =  e /  8 |  5'd22	*  16'shbfc; w0[24:8] =  (s3[0:0] ? k :   4'b1) |  s3; end end else begin begin if (d >>> 
3) begin w0 =  d; end else begin w0 =  $unsigned(g *  k[a +: 2]) <  c[2]; w0 >>= ~^ ((17 ? 32'd885898143
      :  f) ==  h); end end begin w0[28] =  h ^~  $signed($unsigned(3'sh4)); w0 =  $signed(w0); w0 =  33'b101101001000010111100111010011; end end end end -2: begin w0 =	 a; begin begin w0[34:14] =  g <<<  3; w0[c[1:0] +: 4] <<<= d[1:0] ~^  {4{PU}}; w0 =  (e[7:3] +  d[d[7:5]] ? a :  c[c[1:0]]) <=  b; end w0[35:21] =  PS ? (15 /* x */ !=  k) -  e :  f; w0 >>= a; end end -1: begin begin begin if (d) begin w0 =  d; end else begin w0[47:17] =  4'b110 *  (a >  a); w0 =  8'sh1d &&  h; end end casex (d[7:5]) default: begin w0 =  (16'sh3f77 ||  h[d[2:0] +: 1]) <=  k; w0[c[1:0] +: 1] =  8'b111010 ==  ~| (c[3] &  c); end 3'b100: begin w0 >>= | 20'(b ? s3 /* x */ :  a); end endcase w0[d[1:0] +: 3] =  (2 &  a) <  (f==  (h ? 0 :  e)); end case (c) default: begin w0 |= f0(a !=  PU <<<  0, ~^ (e[5:3] |  h)); end 7: begin case (s3) 4'd4, 0: begin w0[22:20] =
       {f, w0, d[4]} -  ^ h ^~  (4'(c) ? g <=  e :  s3 === a); end -1: begin w0[6:1] =
 4'(w0 // y + z
  >=  (f >  a)); end default: begin w0 <<<= $signed(c[0]); end endcase begin w0 =  (b ? k :  a >>  5) +  $signed(| 15); w0 =  w0 -  ('h4 >=  b); w0[20] = // y + z
   b; end end 5'd17, 1: begin w0 =  d <=  e !=  (c ~^  1'sh1 ^  b); begin w0[46:9] <<<= w0 %  16+ 	(14 >  a) /  4; w0 =  b; end end 7: begin w0 = /* x */  (a ===  b) +  (c === 
      b) <  (a ? a:  c); begin if (f0((d[7:6] ? h :  b) >>>  a, ~& s3)) begin w0 =  h ? ~& h |  d <=  5'd18 :  {2{b}}; end end end endcase end default: begin begin if (f >=  (c <=  /* x */ e) ^  &  1'd0) begin begin if (9'(d[d[7:5]]) >>>  0) begin w0[34] -= $unsigned(f[3]) <<< 	7; w0[8] =   h[g[4:0]] ? d  :  3'b11; end end end else begin w0 = /* x */  {10'((s3
      != 	d[3:3]) %  4'sd5), PS, k}; w0 =  (e ? w0[a +: 4] ==  w0 :  s3[2:0] %  4) >  b; end end case (e[1:0] + 1) 2: begin w0 = /* x */  k * 
a -  6; begin if (k <=  d[3]
>=  f /* x */ ? f0(a, e) -  e[5:0] :  - w0[9]) begin w0[8] =  {c, 10'({2'(g[d[2:0] +: 4]), h}), f} |  {PS, PU} <  a; w0[39:32] &= (g ^  a) !=  w0[45:42] ^~  d; end end end 1: begin w0[9] |= c[1]; end endcase end endcase end
  always @(posedge clk) q0 <= w0;
  reg [15:0] r1;
  always @(posedge clk) begin case (c[1:0]) -3: begin begin if ((~^ /* x */ g
&  2'b1 %  5'd9) >>>  6) begin r1[12] <=
 w0[d[2:0] +: 4]
      ===  (s3^~  a *  w0); end else begin r1[15:1] <=  ~| // y + z
  (d /* x */ ==  e	? e :  k); end end begin if (({6'(b), PS, e}
^  (32'b11100011010010111010011010100111 |  // y + z
  s3[0])) ==  a) begin r1[15] <=  {e, PS, PU} ? {4{w0}}
      :  |  (d[d[7:5]] <<  5); r1 <=  9'(f +  b // y + z
  |  'h1 %  7); end else begin case ({a, b}) 2'd1: begin r1 <=  (a !=   e ^~  3'd7) /* x */ &  - d; r1[c[1:0] +: 3] <=  (h ==  PN) <  | (k >>  // y + z
  2); end 6: begin r1[8:3] <=  ~^ $signed(16'sh28dd) >  g; r1[8:5] <=  a; end default: begin r1 <=  {6'(20'(e))}; end endcase end end end 4: begin r1 <=  c; r1 <=  (h <<  2 &  9'sh99) ==  11 +  g[12:7]; end default: begin begin if ($signed(e)) begin r1 <=  | (+ f); end else begin casex (e[1:0] + 1) 3: begin r1[15:6] <=  g <<  d <<<  k; r1 <=  (f &&  s3[1:0] ? ~^ 1'd0 :  a	? k :  f[11:10]) // y + z
  ^  + d >  ^ h; end 4: begin r1[7:3] <=  ^('h3  ===  g[d[3:0]] /* x */ >>  3); r1 <=  g
<<<  b +  (b	==  '0); end default: begin r1 <=  +(signed'(16'd17784) ===  (c[2] /* x */ ~^  a)); end endcase r1 <=  (g[d[3:0]] ===  PN)	* 
      | d ? s3 :
 c ? s3 /* x */ :  h[a +: 2]; end end end endcase q1 <= r1 ; end
  always @(negedge clk) q2 <= | g ? h[g[4:0]] ? f |   e[s3 +: 3] :  '1 :  s3;
  byte w3; always_comb begin w3 = ~& b <=  g[c] << k; casex (e[1:0] + 1) 2: begin begin if (3'sh6 <  s3) begin begin if ({1{2'(3'b110 ? f :  10)}} <= 
~| a) begin w3 =  !  (r1[14:11] >>  5); end end end else begin w3[6:6] =  c ~^  ~| (a ? e
      :  s3); end end end 2: begin casez (d[7:5]) 3'b0?1: begin w3[3] =  $signed(3) ==  ~ w0[42] ===  // y + z
  (c[c[1:0]] ===  e); w3 ^= +
2; end default ; endcase end 2: begin w3[c[1:0] +: 4] =  w0 <<<  6; case (c[1:0]) 4: begin w3 *= a  <<  9; end 3'd0, 0: begin w3 =  ~& w3 &&  (e ? r1 :  ~ PS); end 6: begin case ({a, b}) 6: begin w3 =  5 *  $unsigned(f) >>>  // y + z
  6; w3 =  {s3}; end 3'd5, 1: begin w3[6] =  w3 &  ((e[4:2] ? 2 :   a) ^  $signed(h)); w3 =  (- g[9:3] ~^  e) /  3; end 1: begin w3 *= 33'sh1e8ba0f62 * 
      s3[0:0] >>>  0; w3[7] =  b +  8'sh0; end 2'd1: begin w3 |= c >>>  // y + z
  8; w3 =  $signed(a ? c:	 f); end default: begin w3[3] =  h &  c; end endcase w3 &= {PS}; end -2: begin casex (s3) 3'bx1?: begin w3 =  {1{g}}
||  {e, 7'(d[6:0])}; end 3'b100: begin w3 =  (g  %  5'd9 ^~  b) !=  18; w3 <<<= d /  16 ===  w0; end 3'b0?1: begin w3 =  f0(h, PS ? s3 >  a :  a ===  g[d[3:0]]); w3 =  {c}; end 3'b110: begin w3 >>= w0; w3[3:3] =  - w0  <=  g; end default: begin w3[0] =
       ~^ 32'd1812265747; w3[1:0] -= r1 >>>  (f >  w0); end endcase end endcase end 1: begin w3[7:0] =  e <  w0 <=  r1 // y + z
  /  2 +  | s3; end default: begin w3[1] += {PS}; w3 =
       {f, d, b}; end endcase end
  always @(posedge clk) q3 <= w3;
endmodule
