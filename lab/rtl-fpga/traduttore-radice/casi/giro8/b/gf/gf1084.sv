module gf1084(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg signed [12:0] q1, output [12:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [3:0] x, input [2:0] y); reg signed [4:0] t; t = ~& (+
e ^~  s3); casex (s3) -1: begin casex (c) 4'bx0xx: begin begin t =  {e[7:7], e, s3} >>  8 ^  e[c[2:0]]; t[4:3] =  5; end t[3:3] =  g[c +: 1] >  f /  3 ? f :  k %  5'd9 <=  x; end 4'd5: begin t <<<= x; t[4:1] =  h[29:29] ||  t <  /* x */ t -  /* x */ x[3:3]; end 4'd6: begin t =  (s3 >>>  ('0 <  a)) +  (d +  f	||  s3 !=  k[s3 +: 1]); begin if ((t
? b :  f) ||  9'sh1a4 +  a ? 16'sh36bd // y + z
  ~^  h[g[4:0]] :	 h ===  y ^  (d
^  f)) begin t = // y + z
   (b  ||  k[a +: 1]) /* x */ >=  b >>>  2; t =
 e %  5; end else begin t[1] <<= t>>>  &
      f[10:1]; t =  b; end end end default: begin case (c[1:0]) 1: begin t =  ~| ((a ? a :  a) ? c :  {1{5'(h[d[2:0] +: 1])}}); end -1: begin t >>>= (x -  e ^  e
      <  s3) +  f[12]; t -= ~& t; end endcase end endcase t = (s3 >>>  c ? {f} :  y[2:2] // y + z
  ||  /* x */ a)
      %  2; end 3'd1: begin case (c[1:0]) 3'd0, 2: begin begin if ((s3 !=  c /  3) <<<  0) begin t[2:2] = d *  g <  (14 +  s3[1:0] >  & c); end else begin t[2:1] =  (f >>>  1>>  9) -  (h !=  s3); end end begin t[1:1] |= (a	<= 
h) <<<  3 ==  x >>>  2; t =  (c >  b)	<<<  2; t[1:1] >>>= 20'(3 -  c) /  3; end end -2: begin t =  s3[1] >  f; begin if ((0 // y + z
  &&  c) -  ($unsigned(f[d[2:0] +: 3]) ? c ? 9 :  9'd139 : /* x */  x <  f)) begin t =  e /  5 <<  b; t >>= s3 <=  d &  // y + z
  | d; end else begin t =  4'(x[3:3]); end end end 3'd0, 2: begin t =
       k[25:24]; t >>= t[4] +  (k < x  &&  g % 
1); end default ; endcase begin casez (s3) 3'b??0: begin t =  h <  // y + z
  ($signed(f[5:5]) <=  (b
      <=   b)); t[0] =  ~&	b ^~  (a ? a : /* x */  {5'(f[d[2:0] +: 2]), f[5:5], PU}); end endcase begin if (x <<  // y + z
  3 ^~  {12'(s3), t}) begin t |= (d
      >>>  9) *  t; t[4:3] =
 (t >>>  9) /  2; end end end end 3'bx??: begin t =  $unsigned(b) <<  8; begin if (6) begin t >>= h ? x[3:1] &  g >  /* x */ a : // y + z
   k; t[4:0] =  g[c] %  4 ===  d; end else begin begin if (g[c] /* x */ -  h >>> 4'd11) begin t[0] <<<= b |  ~& g[13:8]; end else begin t[0] =  g
      >>>  7; t &= y ^~  5'sh9 ||  t5'($unsigned(y)); end end end end end 3'b?x1: begin begin casez (d[7:5]) default: begin t =  {2{d}}; end 3'b011: begin t[2:2] =  {3{3'(2'b10)}} ? g[12] >>>  3
:  x; t =  t; end 3'b?00: begin t *= t; t[2] =  33'd4809035886; end 4'd5, 3: begin t <<<= s3 ^  ~& e ==  (b !=  s3); t[4:1] =  & d[1] ||  /* x */ b ? c[2:2] :  ! f; end endcase begin t =  ~ (~ f); t =  (c !=  g[8] |  f[9:4]) !=  b <=  5'd20; t -= g[10]; end end end endcase case (d[7:5]) default: begin t =  c <<  7; end 3'd5: begin case (s3) -3: begin t <<<= a; end 0: begin t =  ($signed(g) ||  t) // y + z
  |  {PU, 8'(y)}; end endcase end 4'd14, 3: begin begin if (16) begin casex (s3) 3'b01x: begin t =  12 ~^  (k ? t[2] :  10 |  f[8:7]); t <<= $signed(4'd4 -  7); end 3'b?11: begin t =  $signed($signed(c[1:0])); t[3:0] =  {4{10'(^ 4'd4)}} ? s3 ~^  f ~^  t[2:1] : /* x */  (x[3:3] ? h :  a)
      >>  /* x */ 2; end 3'bx?0: begin t[3:3] *= int'(0); t =  a /* x */ <<  3 <<  x[3:1] >>>  3; end 3'bx1x: begin t <<<= (s3 >  b)+  e[7:7] &&  $signed(e); t <<<= {h[8:3], PU, 3'(f)}; end endcase end end end 4'd1, 2: begin t =  {d[7], h}; t[1:0] <<= a>>>  h %  4'sd5  %   16; end 4'd12, 3: begin t =  10 <=  (1'd1 ===  g <  4'd7); t =  f; end endcase f0 = h /* x */ >>>  k <<< 
      7; endfunction
  always @(negedge clk) q0 <= f >= 
      + (d -  /* x */ f[a +: 4]);
  always @(negedge clk) q1 <= c >=  3'b110 <=  (s3 <   b) === 
(e <=  e) >>  4;
  wire [35:0] w2 = 4'b1111 %  1;
  assign q2 = $unsigned(16'd27322);
  always @(posedge clk) begin : b3 automatic logic [32:0] t3_0 = ~^PI *  (e && 	a) ===  (e |  f); t3_0[20] += (f[12:9] >  b	>=  f0(f, k[36:28])) <<  9; case (s3) 4'd0, 0: begin t3_0[29] = /* x */  - f; end -3: begin begin if ((t3_0 >= h	===  w2) -  e) begin t3_0 =  int'(2'd2 <=  s3) ? 5'd21 :	 ~ // y + z
  (h[31:17]
? d :  c[3:2]); t3_0[32] =  b ==  {w2, e, g}; end end begin if ((c <<<  1) -  {4'(h)} <=  e[c +: 1]) begin casez (c[1:0]) -2: begin t3_0 -= 9'b110101 |  s3 ^~  (g[a +: 3] ? f :   5); end 2'd3: begin t3_0[15] =
       1'sh0; end endcase end end end default: begin t3_0[d[1:0] +: 3] =  h; t3_0 =  ~ (- '1 <<<  5); end endcase t3_0 -= ~& (~^ (a +  c)); q3 <= f ; end
endmodule
