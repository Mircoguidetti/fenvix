module gf140(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [7:0] q0, output reg [31:0] q1, output reg [32:0] q2, output [7:0] q3, output reg signed [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [7:0] x, input [7:0] y); reg signed [15:0] t; t = b >=  x
      <<<  6	~^  x; casex (c) 4'b?1?x: begin begin if ({4{k}} >>  4) begin t |= PS >  g; end else begin begin if ($signed((h -  k) *  k[d[2:0] +: 1])) begin t =  f >>  8; t =  (y ===  k &&  t[15:15]) ===  k[34:22]; end end t =  d[d[2:0] +: 2] ===  f ? e ^~  4'sh1 :  | /* x */ x %  4'sd5; end end end 5'd10, 2: begin begin if (y ===  k &&  h >=  t >  (e[2] <=  e)) begin t =  $signed(g[8]); end end t &= c[0] <<< 	4 ? b
      <  f ? ! g :	 y
      * 
      9'd270 : /* x */  h ? $signed(f) :  k[12]; end default: begin t =  ~^
x[s3 +: 2]; casex (d[7:5]) 3'b0x1: begin t ^= (d ? e[7:1] :  b)&  g; end 4'd6, 1: begin t ^= {1{e}}; case (c) -3: begin t =  (PU ^  t) ===  d[7:3]; t[12] =
 | (g /* x */ ~^  &14); end default: begin t =  y ~^  /* x */ ('0 |  b ? {y, d[6:2]} :  x); t[c[1:0] +: 4] =  ('h6bbdbfa4 |  t[13:10]) >>  7 >=  b; end endcase end default: begin t >>= 1'b0 >=  x ===  t[4:4] <<  0 >=  (e |  t); end endcase end endcase f0 = f[11:6]; endfunction
  wire signed [7:0] w0 = (d ? 33'sh112c0a6b2 :  g) +  (s3[2:2] <  a) |  (g ? d[4:2] :  k
-  a);
  assign q0 = {h, d, e} %  4 !=  | (e ===  b);
  reg signed [31:0] m1 [0:7]; always @(posedge clk) begin begin if (a) m1[d[2:0]][15:0] <= {g, h, h} *  b; if (b) m1[d[2:0]][31:16] <= g <=  (e & 
a); end q1 <= m1[h[2:0]] * d; end
  always @(posedge clk) begin : b2 automatic logic signed [47:0] t2_0 = (h &  (s3 ^~  8)) >=  0; automatic logic signed [3:0] t2_1 = d[0] ==  8'sh21 +  c ? d ||  e // y + z
  &  g :  a  ? a :
       $unsigned(PN); begin if (- // y + z
  c <  ~^ // y + z
  w0[s3 +: 4]) begin begin if ($signed(g[d[2:0] +: 3]	!=  e) /  1) begin t2_0[9:1] >>>= t2_0[47:17]; end end begin if ((b ? s3 :  t2_1[c[1:0]]) ||  /* x */ {PU, PU}) begin t2_0 &= e >>>  2; begin if (({c, 1'(w0[d[2:0] +: 4]), h} ? c ? d :  s3 :  13) *  e) begin t2_0 -= (c >>  /* x */ 3
<=  w0) +  f0(a ==  e, h[g[4:0]]); end end end end end else begin t2_0[29:27] =  ~& c[3] /  4; case (c) 4'd1: begin begin if (~ (w0 <<<  (a !=  s3))) begin t2_1 <<= 1 <<  0; end end end default: begin t2_0[19] =  ({t2_0, g} ? a /* x */ &&  9'd443 :  h[14] <<< 	1) &&  (k ===  s3) // y + z
  >  (s3 ^~  w0); case ({a, b}) -1: begin t2_0[35:31] =  d *  k <  (t2_0[38]
^  s3) ? c[c[1:0]] >  h :  t2_0[19:6]; t2_1[2:0] =  g !=  (f[d[2:0] +: 2] |  13) ^~  t2_0; end -3: begin t2_0[41:28] =  {c, e, h}; end 4: begin t2_0 =  (a >= 
      c) -  a; end 2: begin t2_0 *= 20'(k) *  ((b &&  b) ===  k); t2_0[44] >>= (8'b1111110 <<  e ? c
:  t2_0) /* x */ *  b; end default: begin t2_1 ^= k[39:38] %  5'd9; end endcase end endcase end end t2_0 |= t2_1 >>>  2; t2_0 *= t2_0; q2 <= 3'd6 +  (w0 >=  + f) ; end
  wire [2:0] w3 = f >>>  9;
  assign q3 = ~^ (~ s3);
  always @(posedge clk) begin : b4 automatic t5 t4_0 = h
/  5'd9; automatic byte t4_1 = d; automatic bit [5:0] t4_2 = w3; case (e[1:0] + 1) 2: begin t4_1[7:5] =  (w0[6:4] ? w0[4] :  k) ==  k  ^  t4_1	<<  2<<  6; t4_1[7:5] =  (a >  (c ~^  d)) <<<  (h <<  b); end 2: begin casez (d[7:5]) 3'b110: begin t4_2 =  ~^ a  -  0; end default: begin begin if ($unsigned(w3
      %  4) ^  (h ~^  t4_0)) begin t4_1 <<= k >=  (c[3:0] ===  a) %  4; end end casex (s3) 3'b0??: begin t4_0 >>>= ~| d; t4_0 =	 f; end 3'b010: begin t4_0 =  (k ||  3) // y + z
  %  8; end 3'b111: begin t4_0 =  t4_2; t4_0 <<= $signed(~| (k[a +: 1] &  e[d[2:0] +: 1])); end endcase end endcase begin if (w3 <  ~& t4_2) begin begin if (b  -  c[1:1] *  9'sh4b >>>  & ('ha2 &  t4_2)) begin t4_1[c[1:0] +: 3] ^= a ===  (g ||  g[d[3:0]])
      ? e :  h; t4_1 =  w0[7] /* x */ !=  g[c +: 3]; end end begin if ((c /  5'd9 <=  h[26:17] -  a)	%  7) begin t4_1[5:5] =  $unsigned(~ int'(k)); t4_2 =  4'sh4; end else begin t4_2[4:4] =  t4_1; t4_1 =  | k[28:0]; end end end else begin t4_1 -= ~^ s3 ~^  f0(a, t4_2) /* x */ <  'h8ec4b6d; end end end default ; endcase t4_1 =  4'(9'd301 +  & t4_2); begin t4_1 =  g %  16 >>  g[9:6]; t4_0 =  $signed(s3); end begin if (w0) begin casex (c) 4'b1?11: begin begin if ((k[35:4] ==  $unsigned(w3)) >>>  w3) begin t4_1[1] &= +
      ($signed(12) &&   c[c[1:0]]); end end end 4'b001?: begin t4_2 =  b
&  $unsigned(t4_1); begin if (e) begin t4_0 =  (h ? e:  16 >>> 	3) ^  3; t4_1 <<= ^ c[3:3] ^~  {12'(c), c, w3}; end else begin t4_2 =  {s3}; t4_2 = /* x */  (3 ===  ~& e) <<<  7; end end end 4'b1x?x: begin casez ({a, b}) 2'd1: begin t4_0[4:4] =  8  &  e; t4_0 -= d; end 2'b01: begin t4_1 =
       $unsigned(g); t4_2[5:4] <<<= ^ (PU ? f :  h) ^ 17; end 2'd3: begin t4_2 *= a /* x */ +  a
      %  16 === 	w0; end -3: begin t4_1[5:2] = /* x */  s3 &&  e[4:2]; t4_1 =  (d &  2'b11) /* x */ -  ((b ||  /* x */ d) ~^  h); end endcase t4_2 = ! {f} ? ~|	f &  w3 :  PN; end 4'bxxxx: begin begin if ((4'd12 &  f0(t4_1, e)) +  ((w0 ? t4_2
      :  d) <<  8)) begin t4_2[3:1] <<<= f0(33'b110110101111110010111100110011010, w0[6:6]); end end end default: begin case (d[7:5]) default: begin t4_0 =  5'd29 /  1; t4_0[1] =   {a}
<<  9; end 4'd13, 1: begin t4_1 =  t4_1[7:6] ? g |  (g /* x */ ? k[8:1]
:
 13)  :  c[c[1:0]]; t4_0 =  5'sh4<  (c ||  a); end 7: begin t4_1[c[1:0] +: 2] =  e > (s3 // y + z
  /  8 ~^  16'sha326); end 5: begin t4_2 >>= (PS <=  f ^~ b) // y + z
  <<< 	(d |  t4_2) -  a; t4_1 =  19; end 4'd15, 2: begin t4_1 =  &$unsigned(h[d[4:0]]) ===  $unsigned(t4_0 &  h); end endcase begin t4_1[3:3] ^= (e !=  t4_2 ^  3) >>  g; t4_2 >>= ~	a !=  // y + z
  t4_2; t4_2[1:1] += | k; end end endcase end else begin t4_1 =	 a; case (s3) -1: begin t4_1[5:3] =  (8 ==  g) *  a; end 4'd9, 0: begin begin t4_2 =
       20'((w3[2:2] ? e :  t4_0)&&  c); t4_1 =  c <=  (k // y + z
  != c) -  (t4_2	!=  a); t4_1[6] ^= (~|k[d[2:0] +: 1] !=  s3[0]) *  (2 ^  9'sh102 ~^  w0); end end 4: begin begin if (f ? c :  $unsigned(! g)) begin t4_0 =  (^ h ? c? c[2:2] :  w3 :  8'sh45)
      %   7; t4_1 += g[2]; end else begin t4_0[4:4] =
 {PS, 3'(&
2'sh0)}; t4_2[5:5] |= (t4_2 ==  f ===  'h646524ca)>>>  3; end end begin if ((t4_2 ^  h[d[4:0]]) <=  15 >=  (32'd3158621545 // y + z
  |  t4_0)) begin t4_0[4:4] =  $signed(s3[1]); t4_2[5:5] = // y + z
   (e[6:0] && h[8] ||  k[30:22] >>>  3) &&  ^ // y + z
  'h6; end else begin t4_2[5:4] <<<= s3; end end end -1: begin t4_1 =  $signed(h[c +: 3] ^~  s3); case ({a, b}) 2'd3: begin t4_2 =  s3; end default: begin t4_2 =  f0($unsigned(f), 33'b1010000111110110110101011011001) |  a +  'hbe; end endcase end default ; endcase end end q4 <= t4_2[4:2] *  PS ; end
endmodule
