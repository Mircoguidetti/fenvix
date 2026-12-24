module gf1161(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [7:0] q1, output reg [0:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input [2:0] y); reg [15:0] t; t = {9'(d[5:4]), PS}; begin begin begin if (| (k <=  d) &  ^ (s3[1] >  c[2:0])) begin t =  {6'(s3)}; t[d[1:0] +: 4] -= x -  b >>  6; end else begin t[7] *= ^ s3; end end begin if (b +  k ===  - g) begin t[10:9] |= (k ^  y) -  (b -  h ? t[0] ? y :
       x :  x); end else begin t += (d  ===  (PN  ? f :  b)) >  a >>  6; t -= ! t; end end end end t =  e; begin t[6:5] <<<= $unsigned(s3); casex (c[1:0]) 2'b11: begin t =  {6'(k), f}; end 2'bx?: begin t =  - ($signed(s3)>>>  4); t =	 ~ (s3[1] // y + z
  &  s3) <<<  8; end -2: begin begin t =  x >>  4; t *= e^~  (k[c +: 1] ^  10 ? a :  a <<  t); end end 2'b1?: begin begin t =  (f ? x[d[7:5]] :  5'sh19) // y + z
  *  h[23:16] ? d >=  k ? x[4:0] +  h :  y ^  c :  11; t[d[1:0] +: 4] <<= e
      *  ((a &  y[0]) ==  e); end t[14:4] =  9'({PS, PS, g}); end default: begin begin if (t >=  f / 	4) begin t =  & t[14:11]; end else begin t *= 5; t[d[1:0] +: 1] -= ~|(~ 32'd3787943639 -   '0); end end end endcase end if ($unsigned(& x)) return d; return t; endfunction
  reg [15:0] m0 [0:7]; always @(posedge clk) begin m0[g[10:8]][7:0] <= ~ // y + z
  ('h1103fc27 <=   c[1]) >>  ((k[38] &  3'b0) !=  h); q0 <= m0[c[2:0]] * d; end
  reg [2:0] w1; always @(*) begin w1 = (e << 	3) -  (c[0] |  g[6:6]) /  5; case (d[7:5]) 7: begin begin if ((c &  a != 	a) %  3'sd2) begin begin if (h // y + z
  ~^  c) begin w1 =  $signed(b); w1[2:1] =  f <<  0 ==  /* x */ f; end end end else begin begin if (h ===  (- g ==  8'she0)) begin w1[0] =  {4{PU}}; w1 = ~& c; end else begin w1 ^= $signed(k[d[2:0] +: 4] >>>  (a>=  k)); w1 =  e[s3 +: 2]; end end end end begin if (((c ? s3 :  a) ? k[7] /  1 :  f0(c, 1'sh0)) <=  (f[s3 +: 2] ===  e[4])) begin w1[1] |= a <<<  2; end else begin w1 =  {2{a}}; casez ({a, b}) 3'd2, 3: begin w1 <<= | (f[s3 +: 2] ? 9  <<<  9 :  $signed(s3[0:0])); w1 =  h; end default ; endcase end end end -2: begin w1[0] =  {4{c}} >  'h6 &  g; end 4'd12, 0: begin begin if (h
*  ((k[10:3] <<  2) -  8)) begin w1[2:2] =  ~| d[7:3]; end end begin if (a) begin w1 >>>= PS; end end end default: begin case (c) default ; 4'd15: begin w1 *= f /* x */ %  4'sd5; w1 =  ('0 <<<  4 <  e) * 
(a  <= 
e ^~   a); end 5'd12, 3: begin begin w1 -= f0(f, g[8]) <=   18 !=  (PS |  b) %  8; w1[2:1] =  PN; end end 5'd26, 3: begin w1 -= d[7:3] %  7 ==  PI; end endcase begin if (c[2:1] ? h[31:8] :  k) begin w1[0] <<= $signed(g) <=  d[d[2:0] +: 4] <=  9'd320; begin if (k *  k &  2'b10 !=  c ==   s3) begin w1 *= $signed(PS /* x */ ? s3 :  b) *  {w1, 5'(a)}; w1 <<<= (PS <=  s3 &  8) >=  (s3 |  k) -  g; end else begin w1 =
       $signed(h)
      !=  (e /* x */ ~^  g[11:6]); w1[1] >>= f0(d +  w1, 13 +  c)  >= 
{2{PU}}; end end end end end endcase begin if (f0(e !=  k, 18	||  g[7:0]) ~^  k) begin w1 =  g >>>  7; end end end
  always @(posedge clk) q1 <= w1;
  reg signed [3:0] r2;
  always @(posedge clk) begin begin if (+ s3 <=  c) begin begin if ($signed(9'sh146) <  {b, d, PS}) begin r2 <=  {f}; end else begin begin if (d[c[2:0]] >= c) begin r2 <=  w1 <<<  2; end else begin r2[1:1] <=  b <  (f <= 	'h7d
      ^  d); r2[3:1] <=  16'd33800 == d | 
(4'sh6 &&  e &&   s3); end end end end casez (c) 5'd4, 0: begin begin r2 <=  4'(f[a +: 2])
      &  (b |  d); r2 <=  (e +  'h58527fc2) *  a	*  (16'd15301  ==  PS<=  'h5); r2 <=  2 <<  (2'd2 >>  f[11:11]) <  ((b  !=  c) <= 	c); end end 4'b01?1: begin begin if (k) begin r2 <=  (g ==  c) >  (f >  & c[c[1:0]]); end else begin r2[2:2] <=
       a ? b :  6 ^  ~| 'h3; end end end 4'b11??: begin r2 <=  $signed(13); begin if ((s3 &  h) /  3 ? d[3] >>  6
      :  4'b1110) begin r2 <=  f ? k[11] >  (c
      ===  'h91) :  w1[1:1]; end else begin r2[1:1] <=  b ~^ 
c[0:0]; r2 <=  ^16 %  4'sd5; end end end 4'b?011: begin begin r2 <=  $signed((d[2] // y + z
  ^~  s3)  >>>  0); r2 <=  ~ (12 >>>  2) ? d :  8'd77 -  'h3caf63ee; end end default: begin begin if ('h3f5852d3 ~^  4'd1 >>>  (w1 <=  33'shb073d1c9)) begin r2 <=  e[5] ~^ 	a >>>  2; r2[2:2] <=  (d <=  k ||  b) &  s3[2:1]; end else begin r2[3:2] <=  k[18]  >>>  8; end end end endcase end else begin r2[0] <=  a <  (d <=  $unsigned(d)); r2 <=  9 /* x */ ^~  (c ? e :  h); end end q2 <= r2 ^ d; end
  reg [15:0] m3 [0:7]; always @(posedge clk) begin m3[c[2:0]][7:0] <= unsigned'(a) ||  b ===  c; q3 <= m3[h[2:0]] ; end
endmodule
