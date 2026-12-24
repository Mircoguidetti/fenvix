module gf10_c3 #(parameter N = 9, parameter signed [5:0] K = -5) (input clk, input [7:0] x, input [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x - K; assign v = y >>> 1;
endmodule
module gf10(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [0:0] q1, output reg signed [63:0] q2, output [10:0] q3, output reg signed [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input [7:0] y); reg signed [15:0] t; t = d	%  8 <<  (+ b ||  g /  ('0 &  x)); begin if (e[5:1]<  ~& ((k ==  c) > 	a >>  k[26])) begin t[12] += {2{5'(g *  (c[2]>>>  6) ? d :  h)}}; end end f0 = y; endfunction
  function automatic signed [7:0] f1(input [7:0] x, input signed [2:0] y); reg signed [4:0] t; t = ((f >>>  b) *  (c[c[1:0]] inside {8, [3:66]}) -  a) /  1; begin begin if ({4'(x[4:4] >  d ^  h &  // y + z
  d[7]), PU}) begin t =
 {3'(d ? c	:  x &&  t[2:2]), d, PU} >  (c[3:2] >  t // y + z
  == d inside {7, [5:28]}); begin t =  t >=  ! ((g inside {8, [2:54]}) %  5); end end else begin t =  (5 ||  ~& b ||  c >>>  (2 ^  c[1:0])) /* x */ <<  9'b100110101; end end t[2:0] <<= h[c +: 2] *  {2{3'(a	^~  y)}} // y + z
  <<  8; end begin if (f &&  g +  g[c] ===  c ? PS :  unsigned'(8'b10000010)) begin t >>>= 17; end end begin if (g inside {3, [4:13]} // y + z
  ? s3 // y + z
  ? $unsigned('h9a) *  // y + z
  (s3 *  d[1]) :  6 :  h[31:26] &&  t ? a inside {3, [0:46]} :  y inside {5, [2:81]}) begin case (e[1:0] + 1) 3: begin case (c[1:0]) 3'd0, 3: begin t =  (s3 <<<  8 ? 3'd6	:  g) ^~  PI >  ~& b; t =  (~^ 9'sh29 >  (b >  s3[1:1])	|  e[6:5]) <<<  8; end 3'd6, 2: begin t =  (8'b11010	^~ ^
b) ===  k; end default: begin t[0:0] =  ~^ c <  byte'(h) ? a :  (f ? h >>> 
b :  ^ 18) ? e[6:0] ? ^ 3 :  g ? 2'd1 :  x	:  y; end endcase end 0: begin t &= {PS}; t[2] *= x
>  x; end 3: begin t[4:4] ^= ^ (~^ c[3:1]); t += (f ~^  f ===  h[g[4:0]]) >=  (d &  c[1:0]) -  a ? ! h *  (c *  h) ? g[2:1]:  e ^  g[10:5] : /* x */  t[3:3] <<< 
      2 >>>  ($unsigned(d[4:2]) ? e :	 x[2]); end default: begin t =  (y !=  (g[s3 +: 2] !=  h)) >>>  1; begin if ($unsigned(unsigned'({c, c, d}))) begin t =  b ^  k; end else begin t =  ~& 5'd25; end end end endcase end else begin case (e[1:0] + 1) 3: begin begin if ($signed(a)) begin t =
 (d ===  t) %  1; t >>= 1'd0; end else begin t =  x ^ 
      {PS, f[a +: 2]}; end end end 1: begin case (s3) -3: begin t[2:0] -= ~| $signed(s3[2:2] +  d); t =  ('1 ||  d) >>  s3; end default: begin t =  ! 8'd61; t &= e[c +: 4] <<<  1; end endcase case (d[7:5]) 4'd12, 2: begin t =  k <  k[29:9] -  ~ 'h1 <<<  3; end 2: begin t[3:3] <<<= ^
      (1'sh0 ? y :  s3); t[3] += ~ b; end default: begin t |= b &&  a <<   9 >=  {PU, PS}; t[2:1] =  ~^ /* x */ (3'd6 &&  t[4:4] ||  {11'(b), y, h} |  10); end endcase end default ; endcase begin if (int'(g)  ? $unsigned(d | 
$signed(s3))	:  g) begin begin t <<<= x ^  (b &&  b /  // y + z
  5); t[4:3] |= $signed({11'(- k ===  // y + z
  d *  b), s3[1]}); end casex (c) 4'b??x1: begin t |= + $signed(~| (a	&  f)); end 4'bx11?: begin t =  g inside {6, [4:62]}; t =  ! (~^ h) >>  0; end 4'b0?x1: begin t >>= (f	||  d[c +: 3]) ===  t %  ((s3[1:1] <  c[2:0]) *  (4'd14	>>  9)); end 4'b10x0: begin t >>= (h != 
      16'd23880)/  t; t[4:4] =  (c[0] inside {3, [1:86]}) >>>  3; end default: begin t *= 9'b1111 /  b	^  {11'(y[0] >   a), s3} // y + z
  >>>  8; end endcase end else begin t =  ~ (c	<  (d <  a)); end end end end f1 = e[7:7] inside {8, [2:55]}; endfunction
  always @(posedge clk) begin : b0 automatic logic [2:0] t0_0 = (a inside {5, [3:83]}) >>> 	(f[c +: 1] ~^  (b ||  $signed(11))); begin if (f[s3 +: 4] /* x */ - 
      (2'sh2 ? e:  k) <=  (s3 ^  t0_0[2:2])) begin t0_0 =  ! d; t0_0[0:0] ^= c[3:1] ? g ? ! // y + z
  c[0:0] :  b
:  3'd4 %  1; end else begin t0_0 <<= $signed(s3 &&  t0_0) && 
      {t0_0, PS}; t0_0 |= s3 ^  (~^ (a %  4) // y + z
  ^~  f[5]); end end begin case (e[1:0] + 1) 2: begin t0_0 =
 (f <=  d ~^  ! unsigned'(33'd400620818)) /* x */ >=  /* x */ $signed(e[5:1]); begin if (3'd7) begin t0_0 =  g[15:15] <<<  1; t0_0 =  s3 ~^  (b >  // y + z
  2 // y + z
  ? h ? s3 :  h[21:12] :  b) |  b &  t0_0[2:1]; end end end 2: begin begin if (e >>  {t0_0, e} <<<  1) begin t0_0 =  f[d[2:0] +: 2]	<  s3 ? k[39:33] +  ~& b &  unsigned'(s3) :  (e[7:7] ? f :  c[0]) // y + z
  *  /* x */ t0_0 /* x */ +  (k ? 16'd22948 :  9'd235); t0_0[1:1] =  d[s3] inside {5, [1:23]} !=  h ==  (g ? h[a +: 4] :  {PU, 6'(32'shd05eb474)}); end else begin t0_0 =  a; end end begin if (e >>  5 !=  3'sh1) begin t0_0 -= ~& s3[2:1]%  b
      &  (h ? b /* x */ :  f); end end end 2: begin begin t0_0 =  b  >>  /* x */ 5; t0_0[1:1] = /* x */  + (f[a +: 3] === 
(e &  d)) *  2'sh3; end begin if (g<  h  === 
d
~^  a) begin t0_0 ^= (b ~^  (k ? e :  f[c +: 3])) &  b ===  k; end else begin t0_0 += t0_0[0:0] >  s3 ||  'h7e; end end end default ; endcase begin if (& (e /  t0_0)) begin casez (e[1:0] + 1) 2: begin t0_0 =  (f ^~  3'd2 *  4'b110) <<  (t0_0^~  $signed(h)) >  (s3[2:1]	===  b +  e); end 0: begin t0_0[2:0] -= d >>>  2 >=  // y + z
  (c  ^  /* x */ 8'd14  ==  a) %  5; t0_0 <<<= (t0_0 ? s3 ==  e :  b)
      <<  1; end 2: begin t0_0 <<= (d >>>  8 ? a // y + z
  :  k ? g[8:6] :  g)? ~^ (| /* x */ (t0_0  &&  e)) // y + z
  :  b; t0_0 >>>= ((c[c[1:0]] ? e[7:6] :  h[g[4:0]] ? a :  c[3:1]) ? (f ==  g[13]) /  16 /* x */ :  e) -  // y + z
  (s3 <  {6'(d), 5'(t0_0)}); end default: begin t0_0 -= ! (3'sh7 ||  (d[7:6] ~^  b) +   (11 <=  s3)); end endcase begin if (e &  ({b, t0_0[1:0]} ? k
      <  e &&  g[12:9] :  c[1:1])) begin t0_0 =  f; end else begin t0_0 =  s3; t0_0 =
 g^~  (PN // y + z
  ===  (h // y + z
  ^  s3) ? b :  c); end end end else begin begin if (a ~^  f0((h[9:5] ^~  s3[1:0]) <<<  8, f[0])) begin t0_0 >>>= g[15:3]; t0_0 =  {2{k}}  ^  (d[7:7] !=  h)	/ 
1 &&  (c? 2'sh3 ~^  g :  {c, PU}); end else begin t0_0 += k[24:17] ||  f0(g, a) +  h /  5 >  t0_0; t0_0[0:0] =  h[21:13]
      <=  ((t0_0 % 3 ? a <  s3 :  a	/  8) ? h[s3 +: 2] :  b); end end t0_0[0:0] =  + (c <<<  2); end end begin if ({a}) begin begin t0_0 =  ! e[c[2:0]]; t0_0[2] =  (e |  b) /* x */ ^~  k ? (g[15:10] ? k : $unsigned(c))  ? f :  t0_0 ? 8'sh47 ==  h :  e :  ~ (h <=  t0_0); end end else begin t0_0[2:2] &= (e ? | c :  c[3:2]) *  (c ||  c)	~^  $unsigned((h[5]  ||  d[d[2:0] +: 4]) !=  e[6:3]); end end end begin if ((h[17:10] &&  a ^~  d[0:0]) <  $signed(k *  h[5:4])-  t0_0) begin t0_0 += {g, f}; end else begin t0_0 >>= 6 <<  (PI ^~  f[a +: 4] || 
{k}) ~^  a; t0_0 =  {s3, PU, 11'(signed'(e))} ^  ('h7 ^  b); end end q0 <= 'h1 ; end
  always @(posedge clk) begin : b1 automatic logic [30:0] t1_0 = a inside {0, [1:35]}; automatic logic [6:0] t1_1 = 'h7c44d1d6; t1_1 =  |
d %  (e <<<  2); t1_1 <<= 4'sh6 >=  (~|  e[7:2] ===  32'd2687109419 ||  ~| f0(d[0], f)); {t1_1, t1_0} =  (t1_0[28:24] &  32'd2378967684) >=  ((17 ? b :  ~ t1_1) ||  e !=  g[15:4]=== g +  t1_0); begin if (+ (~| 'h7 >>  (f ||  t1_0) === 
d)) begin {t1_1, t1_0} =  (t1_1[5:3] >=  s3 ^ 
t1_0 ? 'h2 *  ^ f :  ! a) ^  ! (h <  9  ? {3{7'(h)}} :	 33'sh5a9d2d02); end else begin begin if ((f ? c :  t1_1[3:3]) * 	(h |  d[3:2])) begin begin if ((~^ a
>>>  g) /  {t1_1, PU} >>>  f) begin t1_1 =  c; end end t1_1[3:3] = // y + z
   4'(b); end else begin case ({a, b}) -1: begin t1_0[30:16] =  {t1_1, k} ? s3 :  ~| (h &  f[10:9] *  'h7); end default ; endcase end end end end q1 <= f ||  f[2:1] ; end
  always @(posedge clk) begin : b2 automatic integer t2_0 = (h ? k :  a) *  10 <  (33'd2285639236 +  c > 
a ^  & k[d[2:0] +: 4] &  a
<<<   2); t2_0 <<<= b
      <  s3 <  20; t2_0 =  PI >=  (k[39] <= (b ~^  d[5])) ? !  (5'd17 >  a) >>>  9 :  (b  ==  k) %  4; t2_0[30:18] =  b; begin begin if (a) begin t2_0[25] >>>= ^ (d[4:4] ^  b)  ==  (k ? e ||  a >=  g :  $signed(k ? d // y + z
  :  a)); begin if (k /  8 |  ((d[0:0] <=  h) <<<  h |  k[27:7])) begin t2_0[d[1:0] +: 1] |= e[7:7] | 
      f1(d %  4, h[28:17]); t2_0 =  signed'(b); end else begin t2_0 =  {k}; end end end else begin t2_0 =  {s3}; t2_0 =  a &&  f >=  s3 <<<  6; end end begin if (8'd179 +  (d[7:6] <= h) <  $signed(t2_0[17:6]) ^  h) begin begin if (c[3:3] <   PN) begin t2_0[10] =  ! f; t2_0[28:5] =  s3; end else begin t2_0 =  20'(d); t2_0 =  $signed(e <=  e >>>  (d <<  h)); end end end else begin begin t2_0 <<= t2_0[29:12]; t2_0 =  c >> 	2 >=  {t2_0[30:26], s3}; end end end begin if (~& {4'(b), h}) begin case (c[1:0]) default: begin t2_0[29:28] =  (g + 
      f[a +: 2]) %  7 & f; end 3'd2, 2: begin t2_0 =  {h[13], t2_0, h}; end 3'd5, 0: begin t2_0[4:1] &= $signed(g); end endcase begin if (h) begin t2_0 =  d <<  (g /* x */ +  a >>  PU) ? ! (~^ c) ^~  // y + z
  ! a :  ~&  (& k[33:22]); t2_0 =  g[15:9]; end end end else begin casez (d[7:5]) 4'd10, 3: begin t2_0 >>>= (g || 
e[1] *  (b <  4'shf)) <=  b; end 3'b110: begin t2_0 =  $unsigned((t2_0 ^  d &&  s3) /* x */ >>>  8); end 3'b100: begin t2_0 >>>= f /* x */ >>  (e &&  s3); t2_0[2] =  ~| (1 -  d[6:4]) <<  b; end endcase end end end q2 <= k[4] ^~  e ; end
  gf10_c3 u3 (.clk(clk), .x(| (16'd3883 ? e :  b)), .y(g
? k[15:14] >  (b >=  a) ^  (~	g ? e>=  h :  e):  f[s3 +: 4]), .v(q3[2:0]), .z(q3[10:3]));
  reg [7:0] w4; always @* begin w4 = b ||  (d // y + z
  ^~  f |  d[7:4]) ^~ 	+ c[3:0]; w4[5:3] =  f /* x */ &  (g >>  9? 15 :  ~| e) ? ! g ^~  c :  s3 <=  (h // y + z
  &  g[12:4] <  f); w4 >>= {2{f}}; end
  always @(posedge clk) q4 <= w4;
endmodule
