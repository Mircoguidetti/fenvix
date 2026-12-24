module gf1094_c0 #(parameter N = 5, parameter signed [5:0] K = 9) (input clk, input signed [7:0] x, input signed [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = x % 5;
endmodule
module gf1094(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [18:0] q0, output reg [12:0] q1, output reg signed [32:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [7:0] x, input [7:0] y); reg [4:0] t; t = e >>>  9 ~^  h +  (x	-  18); casex (d[7:5]) 3'bx?x: begin t =  ! (8 <=  s3 >>  2); end default: begin begin if ((2 ==  17 ? c :  16'd31392) >>>  c) begin begin if (a ~^   | (+ 11)) begin t =  f[c +: 3]; t[3:1] =  x; end end end else begin begin if (d[7:7] |  6 &&  /* x */ c) begin t =  (c <  t |  d > 
      b) %  3'sd2; end else begin t[3] =  !
(a >=  ~^ // y + z
  c); end end end end end endcase case (c) 4'd4: begin t =  t ? PN :  e; end 4'd14: begin t =  (c ? a :  e)^  e +  c[3] >>>  6; case (c[1:0]) 0: begin begin if ({c[2:2]} &&  {s3, a} ~^  y &  3'sh2) begin t[1] -= $signed(e[1]); t *= (PS %  2 ? 4'shf ? k :  b :  a ^  e[5:0]) !=  x -  t[1:1]; end else begin t[3:0] <<<= (9'sh31 <=  g <=  c) +  $unsigned(t); t *= k ===  (x[a +: 1] ==  h *  a); end end t[4:4] =  d
? a *  g:  c; end 7: begin begin if ((1'b0 ==  x) /* x */ /  4 ? g // y + z
  ? c :  f[2:0] :  x[5:3]) begin t =  t <= 
b +  (y +  32'd3293436492); end else begin t =  b; t =  e[5]
!=  ^ (e ? 2 :  t); end end end default ; endcase end default: begin begin t <<<= ~& f +  'h185ea51e  ~^ 	(t |  k); end end endcase begin if ($signed(b) > 
(y |  s3 /* x */ /  8)) begin begin begin if (f ? 4'sh5 /  7 :  s3 ===  (y[4:0] ? PU :  c)) begin t =  t[3:2] === 
      c; end else begin t =  h ===  a ==  c >=  x; t =  b; end end t -= x; end t[3] =  ^ (| /* x */ e[s3]); end end f0 = |
(a &  {h, a, h}); endfunction
  function automatic signed [7:0] f1(input signed [3:0] x, input signed [2:0] y); reg signed [4:0] t; t = ~^ (! 3'd7 ? b &  x :  '1); casex (e[1:0] + 1) 1: begin begin if (c||  $signed(a)) begin t =  - e[3:2]; t =  & (s3 ? c /* x */ :  f)+ 	~| 11; end end end default: begin begin t[0] *= t; t[3:2] =  $unsigned(d[6:0] <<<  a) ~^  t[4:0]; begin t = ^ 4'd11; end end end endcase begin if ((f[9] !=  h >=  s3) *  ~& // y + z
  (f ==  s3)) begin case ({a, b}) 2'd2: begin t[4:0] =  ^ b; t[2:2] =  ~& s3; end 5: begin begin if (s3
||  c -  (c
      >>>   9)) begin t >>>= f; end else begin t[4:4] =  c -  9'(d); t[4:3] =  a +  k >>>  0 <<<  0; end end end 2'd2: begin begin t <<= ~^ (f -  /* x */ d); t[4:2] >>= x[1:1] &  13 ===  'hce ||  (x[3] ||  PI) ~^   h /  4; t <<= c /  5'd9 // y + z
  +  $signed(a ||  PI); end begin if (~| (b &  g)) begin t =  h[31]; t =  {3'(33'sh170493760 ? h[30:26] :
       g	%  3'sd2)}; end end end 6: begin case (c) 5'd17, 0: begin t[0] =  {a, y, f} -  (a ? x : t *  d); t =  9; end 4'd6: begin t =  ! s3; t &= a; end -3: begin t |= 20'(a >  t) ^  d >=  y <  h; t += (3'b11 <=  b ^  1'b1 %  3'sd2) // y + z
  /  5'd9; end endcase end endcase t =  {11'(PI), PS, g[c +: 2]} ? 11 :  t[3:3]; end else begin begin t[2] =  'he5a20e8 >  d; end t =  y; end end if (+ /* x */ d +  e /  3 ||  (x	? {k, d[7:4]}	:  PI)) return ~ (5'sh12 ? t :  h ? a :	 33'b100011100010100101111100110100111); return t; endfunction
  wire [15:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf1094_c0 #(21) u0 (.clk(clk), .x(+ (~ g) ==  h), .y(d[7:0] ? f :  g), .v(v0), .z(z0));
  reg signed [6:0] w1; always_comb begin w1 = f1(g <  g, {2'(b)}); w1 -= d[7:5] === 	b >  {s3}; end
  always @(posedge clk) q1 <= w1;
  always @(posedge clk) begin : b2 automatic logic [3:0] t2_0 = {h}; automatic integer t2_1 = a; t2_1[11] =  4'd11 &&  k[32] +  3'sh1 ~^  f>=  s3[1:1]; begin casez (c[1:0]) 2'b00: begin begin if (~& (c &&  'h50dc54a2)) begin t2_1 =  w1; t2_0[3:0] |= (g >=  4'd15) <<  s3; end else begin t2_1 ^= b << 	(t2_1 |  '0); t2_1 =  t2_1 <<  // y + z
  0 >>>  /* x */ (g <<< 
d[7]) ^  a +  s3; end end end 2'b11: begin casez (s3) 3'b?10: begin t2_1 =  a ^~  d; end 3'b???: begin t2_1 |= {4{w1}} && 
k  <  (6 |  s3); end default: begin t2_1 += ^ d[6:2] ? e[s3] >  f0(e[0], 32'sh568d8b7a) :  k /  2 <<<  9; t2_1 ^= ! ((g ? b :  s3) &  e *  c); end endcase t2_1 =  (w1 /* x */ === 
(3 ^  b)) >  1'sh1; end 2'b01: begin case (c) 5'd30, 1: begin t2_1 &= {PU} >=  (b ? t2_0[2:1] :  d); end 4: begin t2_1 =  $unsigned(e ~^  20) < 
(e ? f :
 e &  d[d[2:0] +: 4]); t2_0 =	 ~& e; end 5'd7, 1: begin t2_0 =  c *  ((t2_1[a +: 2]  |  k) &  h); t2_1[11:4] >>>= & // y + z
  $unsigned(19) <<  4; end default ; endcase t2_0 = {4'({2{PU}}), b, b} ===  {w1, 10'(1'sh1), k}; end 2'b11: begin t2_1[30:30] =  s3 >>  1; t2_1[d[1:0] +: 1] =  + 7; end default: begin t2_1[22:21] = /* x */  t2_1; end endcase end t2_0 =  e >>>  3 >  t2_0; t2_0 += {s3, f, g[9]}; q2 <= (h[s3 +: 3] &&  g[d[3:0]]) !=  e &  (t2_1[13:11] ^~  b &&  /* x */ t2_1[d[4:0]] ^  t2_1) ; end
  always @(posedge clk) begin : b3 automatic logic [3:0] t3_0 = $signed(b); automatic logic [32:0] t3_1 = (b ? a : a)>>>  (b ? d :  b) <<  (a ===  k /  4); automatic logic signed [2:0] t3_2 = $signed(^ b); begin if ((s3 &&  t3_0) / 
3'sd2) begin begin casez (c[1:0]) 2'b?1: begin t3_1 =  - (^ (s3[2:1] ? b :  b)); end 2'b?0: begin t3_2 *= ~ (c	-  s3 <  a); end 2'b?1: begin t3_2 = /* x */  ! f; end 2'b01: begin t3_0[2:2] =  ~^ k[38:38]; t3_1 =  ~| a; end default ; endcase begin if (~& (s3[1] ? ~^ w1[1] :  e)) begin t3_2 =  d +  {a}; end end end begin if (~^ (t3_1 >=  k[36:5])) begin t3_2 *= (b >  h) /  16; t3_0[0:0] =	 a; end end end else begin casex ({a, b})  3'd1, 0: begin t3_0 =  (+	d &  & t3_2) /* x */ ===  (h
>=  8'd16  ^~  s3 +  g[12:2]); end endcase end end case (c[1:0]) 3: begin t3_1 = // y + z
   k; end -3: begin begin if (((h[22:11] ~^  t3_1) <=  h[d[2:0] +: 1]) <<  2) begin t3_0 =  16 >  s3 *  a == 
      & t3_1; t3_1 -= a; end end casez (d[7:5]) 3'b011: begin case (e[1:0] + 1) 3: begin t3_2[1:0] =  ^	{11'(s3 |  e), PU, t3_0}; t3_1 &= (t3_0 ^~  t3_0 -  f) ==  t3_2 <<<  7; end 0: begin t3_2 =  ~& t3_2; t3_2 =  {t3_0}
      <  t3_1[a +: 1] // y + z
  <  f[11:3]; end default: begin t3_1 |= b; end endcase end 3'b101: begin t3_2 += k[6]+  s3 -  0 ^~  t3_0; end 3'b?01: begin t3_2 =  + t3_2[1] *  // y + z
  ('0 %  5'd9); begin if (b &  (f ? g :  t3_1  ||  /* x */ f[12:9])) begin t3_2 =  (s3 /* x */ %  7 ===  k[38:28]) -  d; t3_2[2:2] =  byte'({4{h}}); end end end default ; endcase end -3: begin t3_1 &= ~ d[7:2]; end default: begin t3_0[0] =	 '0	<<  2; end endcase q3 <= $signed(| 10) ; end
endmodule
