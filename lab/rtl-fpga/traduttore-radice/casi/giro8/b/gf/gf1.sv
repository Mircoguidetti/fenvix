module gf1_c0 #(parameter N = 2, parameter signed [5:0] K = 17) (input clk, input [7:0] x, input signed [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y - x;
endmodule
module gf1(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [23:0] q0, output reg signed [7:0] q1, output reg [63:0] q2, output reg signed [3:0] q3, output reg signed [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [10:0] x, input [2:0] y); reg [8:0] t; t = (g ? x
:
       $signed(y)) -  ~| x[a +: 4]; t *= h *  (s3 +  k) &&  d[2:1] ||  x; if ({6'(y), d}) return (x ? x ? f :  y[2] :  a) /  7; return t; endfunction
  gf1_c0 #(20) u0 (.clk(clk), .x(! $unsigned('h50 <<<  g)), .y('1 ? k :  f[c +: 2] *  g), .v(q0[7:0]), .z(q0[23:8]));
  t5 w1; always @* begin w1 = a; casex (c) 7: begin w1 = /* x */  h[22:19]>=  a; end 4'd10: begin begin if (f0(~^ h >=  ((g &&  b) !=  'h2e6e67da), g
      +  $signed(k)
&&   h[18:0])) begin case (c[1:0]) 1: begin w1 =  w1 *  c ? (c[c[1:0]] ^~  (s3 // y + z
  ? g // y + z
  :  c[1])) // y + z
  /  3 :  byte'(d ? g :  ^
      a); end 2'd2: begin w1 *= f; w1[4:4] >>>= e -  f -  'h9a; end 0: begin w1 = /* x */  h[17:6] &  (a ^~  -
h<  /* x */ t5'(g)); end 5: begin w1 =	 f
^  (e /* x */ ? g >>  8 :  w1 <<  w1) ==  g; w1 =  ~^ ((s3 ||  4'she) ^~  c ^  b); end default ; endcase case (c[1:0]) 3'd2, 0: begin w1 =  g; w1[4:4] -= {h}; end 2'd1: begin w1[2:0] =  w1 ? a:  & h; w1 >>>= e[5] inside {9, [0:23]}; end 2'd1: begin w1[4] =  f[9:6] ^~  k; w1 += k; end 6: begin w1 >>>= c[0] /* x */ *  (k !=  a < a &  k); w1 |= ($signed(h) ^~  k)
      +  (g <=  b ~^  /* x */ d[7]) ===  s3; end default: begin w1 =  (signed'(b) ~^  'hba) >>>  4 ||  b; w1[1] =  s3[0]; end endcase end else begin begin w1[4:3] >>>= b +  a ~^  (s3 +  e[7:5]
      ^~  w1) -   (c /* x */ &  9'd453); w1 =  {f}; end w1 =  g[s3 +: 1]; end end casez (c[1:0]) 2'd3: begin w1 =
 f0(~^ w1, e); end 2'b01: begin w1 += ! a ? byte'(d inside {0, [3:21]})
      >  4'(PI) :  $unsigned(c) <<<  4 <=  a; begin if ((k +  ((5'd18 ? b :  a) - 
      (16'd32875
      !=  33'b111111111001010111011010000000101))) %  3) begin w1[2:2] =  f; w1 =  $signed(d) ? w1[4:4] :  (a	? d :  a)
!=  b; end else begin w1 =  b // y + z
  ? 1'd1 ? h[14:4] !=  $unsigned(d) :  h[31:30] :  & f; w1[3:0] &= $signed(a ===  b) <<<  0 ? d <  /* x */ e :  a *  8; end end end 2'b00: begin begin w1[4:3] -= g[c] %  2 /  /* x */ (^ a -  33'd615385586 ? (h &  a) ==  (e ||  /* x */ g) :  g); end w1 >>= ! (a ? h :
 d[d[2:0] +: 3]) <<<  5; end 2'b??: begin w1 <<= h <=  (k ==  d[3]) |  e[3:0] |  '0; w1 =  (h[25:14] <=  ('h0  <=  - s3)) <<< ~&
(k[24:18] *  k ^  3'b1); end default: begin begin if ({PS, PS}) begin w1[4:3] <<<= f[a +: 1] /  1 ? k inside {8, [5:80]} :  h >  a %  1; w1[0] =  $signed(s3); end else begin w1 =  k[d[2:0] +: 2] ===  (w1  <<  1 !=  d ==  /* x */ '1); w1 =  k ==  $unsigned({PS, k[s3 +: 2], d}); end end case (e[1:0] + 1) 3: begin w1 =   ! d ^  (s3 *  (b ||  k) ~^  c <<  g[15:8]); w1 |= signed'(b); end 4: begin w1[3:0] =  w1; w1[3] =  a >>>  f  >>  9; end 2: begin w1[2] =  (a ? & s3[2:2] :  h >=  k >=  1'd1) >>   3; w1 =  h; end 2: begin w1 =  (g ^~  {s3} ? b // y + z
  :  (h &  s3)<  c *  f) &  ('0 &  ~& (f[11:11]
<<<  2)); w1 =  d ~^  (byte'(h) ^~  {k, c, PS}) *  (e <  ~& k); end default: begin w1 |= c; end endcase end endcase end default: begin begin if (d ? b ||   a ? a ===  (a~^ 	a) /* x */ :  k !=  e
:	 unsigned'((d !=  w1) <  {d})) begin w1 >>>= h ? {10'(k >=  e)} <<<  9  :  10 >>>  7 <<<  0 ? a ===  e :  a; begin if (^ ((w1[2] <= 
      e) -  4'b1010)) begin w1 ^= h; end else begin w1 =  $signed(b) %  a; end end end else begin w1 |= + 16'd29375; begin if (- (a >  b ^~  d %  a ^  a)) begin w1 =  f *  (15 -  f0(5'sh4, PS) -   $unsigned(h)); end end end end begin if ($unsigned(c) * 
      b /  5) begin begin if (((14 -  s3[2:2]) %  4 |  a) >  ~& s3[2:2]) begin w1[4:1] =  d[s3 +: 3]; end end begin if (& (5 /  b +  g)) begin w1[3:3] *= a; end else begin w1 =  ~& s3[1:1]; w1 =  f0((b /* x */ <=  /* x */ b) >> 9, ~ e[0]
      <=  (f &  g) ~^  f !=  a +  d); end end end else begin casez ({a, b}) 2'd0: begin w1 =  b; w1 =  $unsigned({g} |  c>>  g); end endcase w1 =  ((a !=  (2'd0 ? 19	:  5'sh19)) >  20 *  d[6]) *  s3[0]; end end end endcase end
  always @(posedge clk) q1 <= w1;
  always @(posedge clk) begin : b2 automatic logic [2:0] t2_0 = (s3[1] >= 	g) +  (a <<<  b) >>  0; t2_0 ^= {g[s3 +: 1]} >>  9 ^~ 
      unsigned'(s3[1] ===  g[7:0]) &  ((e[s3] |  s3)&  b <<  4); begin if (c ==  {8'({PU}), t2_0, 1'(f)}) begin begin if (- int'(c)) begin t2_0[2:1] =  $unsigned(3); t2_0 =  (a ||  a) +  (e inside {2, [5:89]} |  b >=  (b ? a	:  w1)); end end end end casez (e[1:0] + 1) 4: begin t2_0 |= f0(w1 &&  & c[3:3] |  g, t2_0  >  f); end 1: begin begin begin if (g === (d ? a :  c *  c) ^  c  +  c[c[1:0]]) begin t2_0 =  + (w1 <<  5); end end end end 4: begin t2_0[1:0] =  a; begin begin if (f0(f0(! 16 <  s3, 18), k[39:39])) begin t2_0 *= g; end else begin t2_0 |= - k[a +: 3] |  a; end end t2_0 += {d}; t2_0[1:0] =  16'd17264; end end default: begin t2_0 =  {12'('h98254fc), b} - 
t2_0[0] ==  f0(e, s3 ? h :  s3[1:0])
      <<  1; end endcase begin if (f0(w1 >>  5, c >>  9) >  ((+ a &&  d) ^~  (PN |  f))) begin t2_0 =  s3 * 
      (5'd23 <=  d ? | (s3 ||  // y + z
  t2_0) :  h[d[4:0]] +  a); t2_0 =  f0(a, b ~^   k[33:22] + 
e) &&  t2_0 |  k[a +: 1] +  h[27:25]; end else begin casez (c)  4'b10??: begin case (s3) 4'd2, 1: begin t2_0 =  d[1:0] inside {2, [5:56]}; end default ; endcase begin t2_0[1] =  e[s3] ^  & ($unsigned(13) -  (h ~^  k)); t2_0[2:2] <<= s3; t2_0 =  $signed(t2_0 %  /* x */ t2_0 >  e); end end 4'b?010: begin t2_0 =  ((g ? + a :  + f) ~^  a) ===  ~& e[d[7:5]]; casex (d[7:5]) 3'b1x0: begin t2_0 *= ~& d; t2_0 <<= (s3[2:2] |  t2_0) ~^  a ? w1[4]:  s3[2] ||  h &  4'sh2 <=  e; end 3'bx?x: begin t2_0 =  b; end 3'b?01: begin t2_0[2] = /* x */  {w1, a, PS}; end 3'bx1x: begin t2_0[2:2] += (g !=  2'sh2) // y + z
  >=  d; t2_0 <<= ! (h[18:2] ^  (w1 &  e[a +: 3]) > 	k[34:13]); end default: begin t2_0 = /* x */  signed'(b ==  ($unsigned(k) // y + z
  &  s3  ==  PU)); end endcase end 4'b1101: begin t2_0 =  + ({f} |  d) ? a
/  g %  (e[0] ^~  b)  ||  f :  4'((0 >  '0) <<  33'd2857251292); end 4'b?0?0: begin begin if (~| t2_0 |  9'b110100111) begin t2_0[1] =
 h; end else begin t2_0[0:0] =  ~& (20'(f[11:10]) !=  e); t2_0[0:0] =  int'(| (h===  16'shd755 |  c)); end end t2_0 >>>= h || ($signed(h) ||  e >  (c !=  b)); end endcase end end q2 <= d[7:7] &&  d ; end
  reg signed [15:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 3; else r3 <=  a <<  6 ||  // y + z
  f >>>  0;
  always @(posedge clk) q3 <= r3;
  always @(posedge clk) begin : b4 automatic logic signed [15:0] t4_0 = $signed(k) /* x */ <=  byte'(g +  e) <=  f; automatic logic [7:0] t4_1 = $signed(13) &  g >>  7; begin if ({8'(b), t4_1} ^~  - 3'd0) begin t4_0 =  s3; casez (c[1:0]) -2: begin case ({a, b}) 2'd1: begin t4_0 >>>= ^ // y + z
  {4'(r3), 2'(s3)}; t4_1 *= s3 <  (a <=  /* x */ 1); end 2'd2: begin t4_1 =  (PI ? e :  1	>  (b <=  'h9e))	^  ~ (b ? | b :  t5'(d)); end endcase end 2'b00: begin t4_1 =  ! (- // y + z
  (32'shc9ce8dbd /* x */ - f)) !=  '1; t4_1[7:1] =  int'(g + 
      f0(t4_0[12:2], t4_0))
      ? 'h2 /* x */ :  - ('0 <  e) | h >>  4 != 
      t4_1; end default: begin begin t4_0 =  (a <<  1)
      - 
int'(f) /  4; end t4_1 =  ^ 2; end endcase end end t4_0[0] >>= c  >>>  4'shf
%  5 &  ^ a; t4_0[d[1:0] +: 3] >>= (b ~^  w1[3:2]) ==  b|  {t4_0}; begin if (t4_0 ===  e) begin t4_1 >>= t4_1[5:1]; casez (e[1:0] + 1) 4: begin t4_0[11:8] += + ((r3 /* x */ &  g) !=  g ? ^ t4_0 :  s3); t4_1 |= 8 ^ 
a // y + z
  &&  (t4_0 >=  k
      |  t4_1 ? c[1]  :  t4_0); end 0: begin begin if (t5'(3) ? {PS, s3} >  t5'(a) +  // y + z
  (a <<  4) :  a) begin t4_0 *= ~| ((c !=  s3[2:0]) >>>  8); end end t4_1 =  f %  // y + z
  16; end 4: begin t4_0 =  {d[c[2:0]], a}; end default: begin t4_1[6] =  (d <  t4_0[s3 +: 2] ^  f >=  g) <  t5'(e); t4_0 -= ~ (s3 /  (e[1] % 
      7)); end endcase end else begin t4_1 -= (8'b10 ? k[39:34] :   d) >  - e ==  s3 <<  4 <<  // y + z
  3 >>>  13; begin if (t4_1  |  |	17  ? (k~^ b) %  16 :  $signed(s3)) begin t4_0[10:9] <<= a /* x */ ||  (s3 ||  9'(b)); end else begin case (s3) 4'd6, 3: begin t4_1[6] =  e // y + z
  *  (k <<  7) &&  | (f[a +: 3] *  e); t4_0[15:14] =  h[5] -  signed'(h[17:16]); end default: begin t4_0[d[1:0] +: 2] <<<= $unsigned(d) &&  ~
{h, PU, h}; t4_0[8] ^= (&	k <<<  9 ? a /  g :  {g[7:5], 3'(f), PU}) &  (t4_0 ? s3[1:1]
      : /* x */  t4_0 ? a ~^ 
g :  9); end endcase end end end end q4 <= $signed(~ g) ; end
endmodule
