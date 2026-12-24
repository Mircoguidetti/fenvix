module gf2002_c1 #(parameter N = 2, parameter signed [5:0] K = -10) (input clk, input signed [7:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x - K; assign v = y >>> 1;
endmodule
module gf2002(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [32:0] q0, output [35:0] q1, output reg [3:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [10:0] x, input signed [7:0] y); reg signed [4:0] t; t = a /* x */ !=  e |  e >=  $signed(g); t =  (c ~^  s3) >>>  (18 >>>  g)
      %  16; casex (c) -3: begin t =  c[0:0] ^~  (c ~^  y); case (e[1:0] + 1) 4: begin begin if ({y}==   - // y + z
  (k[34:26] ~^  y)) begin t =  (8 ? a :
 x) &  b; end end begin if (((g /* x */ ? d :  b) ? PU ? s3 :  f[9:1] :  e[c +: 2] &  d)  >  (g ? ~ a :  a &  x[8:5])) begin t &= 1'sh0 ~^  ~& 1'sh0 *  s3; t =  signed'(a) // y + z
  <=  /* x */ b; end else begin t =  ~ (-	(k[6] +  f[5])); end end end 2: begin t <<<= ! s3 !=  c ? d :  (a /* x */ &  a) * 
      f; begin if (4'd0 >> 
((e ? t :  y[4:2]) ? f :  {1{PU}})) begin t[1:1] >>>= 4'd3 <=  x; t =  s3 <  | b <<  f; end else begin t[4:3] <<= $unsigned(k[26:18]); end end end endcase end 4'b1x11: begin t =   - (h -  d[s3])	!=  {g, c}; begin begin if (d
~^  t) begin t[3:2] =  g; end end end end 4'bx?01: begin begin if (e) begin t[4:4] &= ~| c; end end begin if (& {g[0], PU, g}) begin t >>= 'h60 ~^  (y ? e :  x); end else begin t =  (y |   b) <<<  ((k ==  b) >>>  /* x */ f); casez (s3) 3'b110: begin t =  {f, PS}; end 3'b?01: begin t[4] >>>= {g, b, t}; end default: begin t |= b; t =  5'd22; end endcase end end end 4'b1?x?: begin begin if (h -  h) begin t =  $signed(g) &  a |  b <<<  8; t =  y; end else begin t += b <<<  1; casez (c[1:0]) 2'b01: begin t[2] <<<= g &  g; end endcase end end casez (s3) 3'b011: begin begin if ({e}) begin t =  $signed(s3[0:0]) ~^  h[g[4:0]]; t =  ~| ((4'sh9
      ||  9'd316) <<<  6); end else begin t =  a; t ^= e; end end t =
       s3; end 3'b?00: begin t ^= t; t =  h===  c; end endcase end default: begin begin if (~ k |  $unsigned(3)) begin begin if ({a, t}) begin t =  k <<  9; t[0:0] >>= 4'd13; end end end end begin if ({k[27:15]}) begin begin if (h[c +: 1]) begin t[3:1] <<= c <<<  h[15:0] >>  1^~  d[1:1]; t += (a >=  g)  <<<  7; end else begin t <<<= a; end end t =  c; end end end endcase f0 = y +  4'(e[0]); endfunction
  function automatic signed [7:0] f1(input [3:0] x, input [7:0] y); reg [8:0] t; t = g[10:2] !=  (a ? s3 :	 y) ? a :  {1{c}} <=  (c &&  /* x */ f); begin if (c[3:3] %  5'd9 >>  // y + z
  5'd7) begin casez (e[1:0] + 1) default: begin t[8:8] >>>= ({4'(h)} ? 8'd26 // y + z
  ||  b	:  h >  // y + z
  y) && 
(x	^  t) >>  9; end 4: begin begin if ((3'd7  ^~  s3 ? t[1] : // y + z
   PN %  4'sd5) >>>  2) begin t[4:4] = {PS} >>  2 ? x ? e[5:2] <  a // y + z
  :  s3 ^~  x[2:1] :  e; t[d[1:0] +: 4] =  k[30] ^~  $signed(g); end end end 1: begin case (d[7:5]) default: begin t = // y + z
   y[6:0] |  $signed(c >>  t); end 4'd3, 0: begin t &= x; t[7:0] -= $signed(a); end 4'd6, 2: begin t[d[1:0] +: 4] =  a + 
11; t =  'h60491f49
^~  g[8:8]; end 3: begin t =  (f ^  h) +  ~| (4'b10  <  e); t =  g[d[3:0]] <  -	d; end endcase end 3: begin casex ({a, b}) default: begin t += $unsigned(k) ^~  s3%  4'sd5; t = // y + z
   (a >>  // y + z
  2) *  (2'b0 <<  t[8:1]); end 2'bx1: begin t <<<= 20'(c[0:0]); end 3: begin t[d[1:0] +: 4] |= $unsigned(f[s3 +: 2] ? d :  h); t =  (e &  g) // y + z
  <<<  3 ? a :  h[24:5] -  k <=  s3; end 2'bx?: begin t[c[1:0] +: 4] ^= s3[2:1] >>  7; t[d[1:0] +: 1] ^= t ^ 	b >= 
      (x !=  y); end endcase end endcase end else begin t[7:4] =  k[31]; t[2] =  {d, k}; end end begin if ((g	? d :   s3) >  (k[a +: 3] <  k ? y :  t5'(t[a +: 3]))) begin begin if (s3) begin t += f[11:8] %  7 /  4'sd5; end end end end t[8:5] =  e[c[2:0]] >  d; if ((g >  'h52977172
      ? b :  {PU, 6'(s3)}) &  h[30:17]) return a; return t; endfunction
  wire [19:0] w0 = h;
  assign q0 = 20'(d);
  wire [15:0] z1; wire [19:0] v1; assign q1 = {z1, v1};
  gf2002_c1 u1 (.clk(clk), .x(c[3:2] ? e :  h), .y(((a ? a :  b) ? h // y + z
  |  3'd6 :  a) // y + z
  == 	c >>  1), .v(v1), .z(z1));
  logic [11:0] w2; always @(*) begin w2 = d[5:4] -  c; w2[d[1:0] +: 2] =  (d  ? c[0] :  w0) ===  {2'(8'shff)} ~^  s3; end
  always @(posedge clk) q2 <= w2;
  bit signed [9:0] r3;
  always @(posedge clk) begin case ({a, b}) default: begin begin if (k) begin r3[8:2] <=   g; end else begin r3 <=  (a &&  k) <<  2; end end r3 <=  h[1]  &  $unsigned(0); end 2'd0: begin begin if (((1'd0 ^~  e) <  a) <<<  4) begin begin if (d >>  5) begin r3[6:3] <=  f >>>  1; r3 <=  (f ||  a ? $unsigned(f) : /* x */  b /  // y + z
  5'd9) % 
      1; end end end else begin r3 <=  f0(k ^~  w2[s3 +: 4], s3) <=  (f /  7 <   (s3 <  w2)); r3[5:5] <=  $signed(d[7:7]	<<<  7); end end r3[9] <=  w2 <=  $signed(w0)
      >  & (g -  e); end 2'd3: begin r3[1:0] <=  +  t5'(e[c +: 1]); end 1: begin begin if ({PU, PS, a}) begin casez (c) default: begin r3 <= (4'sh5 <  16'she121) +  ((h[22] ? h :  k) ^  e[4:0]); r3 <=  k
-  (s3 <=  e); end 4'b00??: begin r3 <=
 ((32'sh43624ebf && 
w2)
===  e <<<  9)  >=  & (d[s3 +: 4] /* x */ &  w0); end -1: begin r3[9] <=
       (a &&  - e) ~^  (33'sh9400d8ca ? f[d[2:0] +: 1]
:  w0); end 4'b11?1: begin r3[c[1:0] +: 2] <=  (c ==   (k ||  b)) -  (g -  g); r3 <=  d |  (w0 <<  a ? 15
      :  $signed(e)); end 4'b0010: begin r3[9:2] <=  (9'sh1cf ||  w0 |  2'b11) !=  a; end endcase r3 <=  $signed(19 >>>  c) <<  c; end else begin casex (c) 4'b0x??: begin r3 <=  (s3 ^  s3%  3'sd2) /  4; end 4: begin r3 <=  int'(b) ==  s3 ^~  k; r3[7:6] <=  e <  int'(e[6:6]); end 4'b0?1?: begin r3 <=  {PU, g[11:10], w0}? $signed(f0(k[23:5], g)) : // y + z
   b; end default ; endcase casex (e[1:0] + 1) default: begin r3 <=  w0 &&  b; end 0: begin r3 <=  (g ==  d == 
      w0[14] *  3'sh7) <=  b; r3 <=  33'd4361739692 !=  h[27] /  5
*  g; end 0: begin r3[9:4] <=  $unsigned(d); r3[8:2] <=  (signed'(h) <<<  (s3
==  e)) -  (a <<  8 ||  $signed(4'b0)); end 1: begin r3[d[1:0] +: 1] <=  ((a |  w2) ~^  d[2:0]) &  + 10; end endcase end end r3 <=	 $unsigned(g); end -2: begin r3 <=  g; end endcase q3 <= r3 ^ d; end
endmodule
