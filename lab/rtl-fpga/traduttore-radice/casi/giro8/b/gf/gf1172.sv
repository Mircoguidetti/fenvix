module gf1172(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output signed [31:0] q1, output reg [12:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [10:0] x, input signed [7:0] y); reg [4:0] t; t = (y ^  (e
      ||  b))
==  (s3 <<  7 ? 'h25 :  s3[1:1]); t =   (b ===  (f == x)) <=  ^
      (k /  16); begin if ((5'b1101 ? $unsigned(f) :  a) ===  ((h[c +: 3] ? f :  f) &  15)) begin t =  b; begin if ({b, 2'(1'sh1), g}) begin t =  s3 ~^  $unsigned(& x); end else begin t[4:3] =
 t >>>  9 >  y	<<  1'd0; end end end end begin begin if (c /* x */ !=  (x[10:10] %  5'd9  ? e :  b)) begin t =  g; begin t[3:0] =  (x[d[2:0] +: 4] === 
a) /  7; t =  ! k[13:5]; end end end t =  $signed(10) -  k * (g[s3 +: 4] <=  x); begin t =  (f[11:11] ? ~^ 2'sh2
      :
       33'sh1fe2ebc73) ? (e ^~  d[s3]) <=  2'sh0
:
       k[38:36] <=  (b &  PU); end end f0 = g[8:1] *  a; endfunction
  function automatic [7:0] f1(input [10:0] x, input [2:0] y); reg [8:0] t; t = s3; t[2] = /* x */  ~& (s3 /  5); begin if (- h ^ 
f >>>  7) begin t =  + (k[38:19] ~^  {9'(k), k, s3}); t |= (k	|  b) >  (f
|  (c ? h : x)); end else begin begin begin t =	 (1 ^  d) /* x */ >>>  3; t[7:2] =	 ('1 ? e[a +: 1] :  d[7:4]) /  8 ? 1 :  h[24]; end t[5:4] =  $unsigned(t) <<  1; t >>>= (g >  g) /  // y + z
  2; end end end t[2] =  t; f1 = ~ b; endfunction
  always @(posedge clk) begin : b0 automatic logic signed [69:0] t0_0 = 17; automatic int unsigned t0_1 = h !=  8'shc9; automatic bit signed [9:0] t0_2 = ~^ (d ^  d) ^  $signed(h %  3'sd2); begin if ((k ? f :  e) >>>  k |  a >  h[g[4:0]] ==  b) begin begin if ((t0_0[s3 +: 4] ? s3	:	 k[s3 +: 1]) -  (b >=  // y + z
  k[28:4]) >>>  h[d[4:0]]) begin begin if (~& ((f <=  t0_0) /  5)) begin t0_2[c[1:0] +: 3] =  k[32:8] - $signed(d) ? t0_1 :
 g[13:10] ===  8'd83
|  s3; t0_2 =  (d[5:4] ~^  $signed(1'b1)) -  (t0_0 ^  g); end end end end casex ({a, b}) 2'b0?: begin casez (c[1:0]) 2'd0: begin t0_0 =  unsigned'(b ? {t0_1, k, d} :  t0_2[3:0]); end default: begin t0_0 =
       t0_2[1:0] ? (t0_0[22:6] &  t0_1) /* x */ <= 	t0_2 :  t0_0; end endcase end 2'bx0: begin begin if (f1(& PI, $signed(6)) ^  | 'he6) begin t0_2 =  (b
!=  d ~^  (f ~^  f))
      <<<  8; end else begin t0_0[47] =  (t0_0[66:66] == 	c[c[1:0]] ? b ^~  a :  t0_2[9:9]) &  s3[1] << 	7; end end end default: begin begin if ((e[3:1] ===  k) <  (e // y + z
  ~^  t0_2)) begin t0_2 =  byte'(f ? d :  k); t0_1[22:0] <<= c ===  t0_0; end else begin t0_0[8] =  + {3{a}}; end end t0_0[53:45] =  (b >>  // y + z
  8 |   13) %  5; end endcase end else begin casez (d[7:5]) 3'b010: begin t0_0[9:9] += g; end 3'b011: begin casex (e[1:0] + 1) default: begin t0_0 =
 ! 20'(f) <<  5; t0_1 =  t0_2 <<  (t0_1[d[2:0] +: 3] ? h ? a	:  a :  c[c[1:0]]); end 2: begin t0_2[c[1:0] +: 3] |= 14 ===  k[39:21]; end 1: begin t0_2 =  {PU, t0_0, d}; end endcase t0_1 =  (t0_2 ? t0_1 <  '0 :  f)
      >>>   {s3[2:1], PU, g}; end 3'b00?: begin t0_2[0] = /* x */  s3; begin if (b) begin t0_0[56:7] =  ~| (t0_1[6] -  c) %  4'sd5; end else begin t0_2 =  'h67; end end end endcase end end begin begin if ((t0_0[s3 +: 1] >>  4) -  (h <  k)) begin case (c[1:0]) 2'd2: begin t0_2[9] =  e  -  s3; end 3'd4, 2: begin t0_2 <<<= (d ? s3
      <<  2 :  t0_1 ||   t0_0) ? a %  4 :  f; end 7: begin t0_1[27] =  e <=  // y + z
  {2{PS}}; end 7: begin t0_0[47] =  (h[31:28] <=  t0_1) <<  9 &&  h; t0_1 >>= d /* x */ ? f // y + z
  <=  s3 ==  '1 :  t0_1[10:2]; end default: begin t0_0[68:6] =  $unsigned(g); end endcase t0_2 =  ~^ b; end else begin case ({a, b}) -3: begin t0_2 ^= $unsigned(b /* x */ >  (f <=  32'sh692363c)); end 2: begin t0_2[c[1:0] +: 3] =  t0_0 <<<  1; end -1: begin t0_0[36:16] =  t0_0
<=  e[a +: 4]; t0_2 =   - $unsigned(s3); end -3: begin t0_0[42] =  g %  1 ==  // y + z
  3'b100; end endcase end end t0_2 <<= ($unsigned(e[1:1]) ^ 
      k[d[2:0] +: 2] <   t0_1) /  3; end t0_0[41:40] =  (t0_1 > 
c) -  (h ? h[a +: 2]
|  0
:  'h2fec9d91); case (c[1:0]) -1: begin begin if ((b !=  (s3 ^  a)) * 
      (|  d >>  9)) begin begin t0_2 -= k[s3 +: 4] <<<  2; end begin t0_1[2] ^= 13 &&  k[5]; t0_0 =  e; t0_2 -= t0_2; end end end begin if ({t0_1[31:31], 7'(s3), 1'(a)}) begin t0_1 <<= (k <<<  1) /  5; end else begin t0_0 |= 9; end end end default: begin casez (e[1:0] + 1) default: begin t0_2 =  f1(3	|  t0_0, 32'b10100110101110111100110101100100); end 1: begin begin if (a) begin t0_1[28:27] =  $signed(t0_0) ? ~| t0_1[d[4:0]] :  ^ t0_0 >=  8'b1000101; end end end endcase end endcase q0 <= h ===  a ; end
  wire signed [2:0] w1 = 20'(g *  c) |  ! (k ? h[3:2] :  '1);
  assign q1 = k;
  byte r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 0; else r2 <=	 c;
  always @(posedge clk) q2 <= r2;
  always @(posedge clk) begin : b3 automatic logic [0:0] t3_0 = (s3[2] ? 3'sh5 :  f) -  (a // y + z
  <  g[10:9]) <=  ~ e[s3]; t3_0 >>>= $signed(c); casex ({a, b}) default ; 3'd0, 0: begin case (e[1:0] + 1) 3: begin t3_0 =  ~ (f1(1'sh1, g) ? k :  e[7]); casez (c[1:0]) 0: begin t3_0 =  w1 <<<  (d[d[7:5]] <<  3); end 2'b?1: begin t3_0 >>>= (t3_0	<<  3) - 	f /   5'd9  >>>  3 *  (k[16:6] +  b); t3_0 >>>= b; end 2'b01: begin t3_0 =  PI; t3_0 =  t3_0; end 2'b10: begin t3_0 =  (h[10] >=  'h5e >>  1) -  ((a /* x */ ~^  d[3:0]) >>>  & f); t3_0 =  PN; end default ; endcase end 2: begin t3_0 =  r2 <<  1 !=  f; t3_0 = /* x */  b ? d[7:3] ? h :  w1 ||  e :  a <<  t3_0 ^~  a ===  t3_0; end default: begin begin if ((a ||  f) <  k[37:22]) begin t3_0 &= b; t3_0 =  g; end else begin t3_0 =  ~| (d[a +: 4] %  5) %  5'd9; t3_0 =  g[15:2] *  (h <   c[2:0]) <<  3; end end casez (c[1:0]) 2'b11: begin t3_0 =  f0(k[39:39], d) ^~  | a; t3_0 =   d[7:7] >  d << 	5; end 2: begin t3_0 = // y + z
   ^ ((32'd3692841225 ^~  'h6) // y + z
  <=  e[2:2]); t3_0 =  {4{g}} +  k[38:34]; end 2'b11: begin t3_0 |= 0 >  w1[2:1]; end endcase end endcase end 2'bxx: begin t3_0 ^= {t3_0} ^~ 	$signed(c[3:2]); end 2'b01: begin begin if ({a, 11'(h[d[4:0]] ^  f[7]? c ~^  20 : /* x */  g), g}) begin t3_0 <<= s3; begin if ((g[c +: 4] |  d[7:0]) <  (t3_0 ===   12) &&  (e &&  t3_0) <=  w1) begin t3_0 =  $unsigned('0); t3_0 |= 3'd6 -  (w1[1:1] >>>  2 >  s3[1:1]); end end end else begin t3_0 =  | b ? $signed(c[2:2]) :  r2; end end end endcase q3 <= ^ k -  e[3:3] ? s3 :  g /  4 ; end
endmodule
