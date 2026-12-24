module gf1036(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg [3:0] q1, output reg signed [32:0] q2, output reg signed [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [3:0] x, input [7:0] y); reg [15:0] t; t = {4{k[3]}} >  e; casex (c) 4'b10??: begin begin if (g ===  x >>  8 <<  5) begin t[1] <<= ^ t[13] ^  '0 -  (d !=  x); end end end 4'b0xx1: begin begin casex (s3) 3'b?x?: begin t >>>= c &&  /* x */ a /* x */ /  1 &&  s3[2]; t[c[1:0] +: 1] *= (s3 <<  6)	/  4'sd5; end 3'b0x1: begin t = ~^ h; end default: begin t = // y + z
   $unsigned(f[s3 +: 1] >>  b ==  // y + z
  a); t <<<= 'h6dd8c8d7; end endcase t = !	(k ? f[11:0] :  a); begin if ($unsigned(9'b10101010 ||  d)) begin t[9:3] &= c ^~  y ~^  y <<<  c[3] <<  5; t = // y + z
   {PS, f[4], PS}; end else begin t =	 {f, t[5:4], e}; t =  h[31:19]; end end end end 4'b1x?0: begin t |= signed'($signed(h)); end 1: begin t =  $unsigned(s3); end default ; endcase begin if (g[15:11] <<<  e) begin t[11:10] =  t
*  + h; t[8] =  | /* x */ (a <=  e); end else begin t[13:8] |= a ==  + b - 
      (e !=  g); end end begin if (f[7:1] +  /* x */ ~| (13 *   PS)) begin begin case (e[1:0] + 1) 1: begin t[c[1:0] +: 1] =  t  >  (y ^  'hec); end 3: begin t =  (d ? 8'd119 :  s3) %  8 *  (f ~^  (h[c +: 2] ? b :  s3)); t[7] =  ~& c; end 4: begin t[14] =  e >  y && 	~| g	!=  k[23:20]; end 3: begin t =  ~ ((a
      >> 	6) %  7); t =	 ~ e[d[7:5]]; end default: begin t += ~| a; end endcase case (d[7:5]) 3'd3: begin t =
       g[10]; t[d[1:0] +: 4] =  g ==  {e, d}; end 4'd9, 0: begin t =
       $unsigned(g[9:0] * 	d) >>>  1; end 6: begin t =  ~^
y <  c; t[2:2] =  x[3:3]; end default: begin t =  $signed((h ==  3'd6) /* x */ %  3'sd2); end endcase end begin if (g[10:9]) begin casez (s3) 3'b?01: begin t |= 9'(f !=  {PS, 6'(y[s3 +: 2]), k}); t -= b *  t[8:8] >  y ||  16'b100111001000100 !=  x; end -1: begin t += k	||  s3[2:1] <  {t, d[5:4], s3}; end 3'b??1: begin t -= 1 // y + z
  /  3 <= byte'(e) ||  // y + z
  $signed(y[s3]); t[13] <<<= 7; end 3'b1?0: begin t[15:12] =  (b ? ~^ a :  k[39:13] <=  y) == 
g; t >>= ~| $unsigned(b); end default: begin t[4:4] =  - (t ? 16'd29309 :  1'd0)  <<  3; end endcase end else begin t[0] =  + y; end end end end f0 = d |  {x, c} <<<  2; endfunction
  function automatic [7:0] f1(input signed [3:0] x, input signed [7:0] y); reg [8:0] t; t = d >>  9; case (c[1:0]) 3'd2, 0: begin casex (d[7:5]) 3'bxxx: begin t =  (x >  s3)	/  /* x */ 1; casex ({a, b}) default: begin t[7:4] =  ((c ? b :  5'd19) ? d :  d[7:7]
<=  a) ^  (b >  d |  (d ||  d[s3])); t <<<= + PU; end 2'd3: begin t =  k >  (a +  h ~^  (b  ^~  s3)); t =  g ? a <<  1 :  $signed(~& h); end endcase end 3'b?10: begin casez (d[7:5]) 3'b?10: begin t =  x &  s3 >>>  (h ==  s3); end 3'b000: begin t =  ((a ? x :
       s3) >= 	(f ^~  PI)) *  ((d ? a :   b) >  d); t[8] |= t; end 3'b100: begin t[c[1:0] +: 1] =  x; t =  b; end 3'd4: begin t =  ~ (g /  4 &&  b); end default ; endcase t =  ($unsigned(PI) ===  x)	%  4; end 3'b0xx: begin t =  f[11:1] ^  ~| (b ? 19 :  y); end endcase end 7: begin case (s3) 2: begin t >>>= t >>> 
t[5:3] <<<  x[2:1] <<<  9; case (d[7:5]) 3'd1: begin t[c[1:0] +: 1] =  e !=  f >  a; end -2: begin t =  f[s3 +: 2]; end default ; endcase end default: begin begin if ({y[7], k, y}) begin t =  & ((k ? s3 :
 h) ===  a); end else begin t[5:3] =  20 ^~  e[5:2] == 
d; t =  PI ~^  (s3[2:1] <  s3 // y + z
  ? e :  d -  x); end end begin if (h) begin t[3] =  {3{f[d[2:0] +: 2]}}; t =  d; end end end endcase end 7: begin t =  e |  4'b1000 >  (k ==  /* x */ 9'shea); end 3'd3, 3: begin begin if (~| 3 -  c[3:3] ===  d) begin t >>>= 3'sh7 ^~   t[d[2:0] +: 2] >  b &  e; begin if ({g}) begin t = /* x */  g <<<  0; t =  {3{PS}} *  ($signed(b) /* x */ &  (b ? e : /* x */  6)); end else begin t >>= (g ? h :  a) >>  3'd5; end end end else begin begin t[6] -= - c <  (d[a +: 1] &&  y); t *= e; t[5:5] =  s3 <<< 2; end begin if (~& d) begin t =  c ^~  16'd46831 |  s3; end end end end t[4] =  g[14:10] <=  {9'(g), c[2:0]}; end endcase f1 = &f; endfunction
  always @(posedge clk) begin : b0 automatic logic [47:0] t0_0 = e[c[2:0]]; automatic logic [11:0] t0_1 = f0(s3, a  !=  // y + z
  c) ===  ~ g; automatic logic [32:0] t0_2 = f <  $unsigned(f); t0_2 =  s3[1:1]; begin if (g /  5'd9 <=  (0	!=  e)) begin begin if (h >>  3) begin begin t0_0 =  f <<  6 >>  2 ? signed'(s3) || 
      g[11:2] :  f[10:0]; t0_2[31:15] ^= g !=  {b, 4'(t0_2 <= g[9:9]), s3}; t0_2[30] =  t0_0 >>>  ~& 17 +  t0_2; end begin if (signed'(k)) begin t0_2[d[1:0] +: 3] += ~& g // y + z
  ||  d[4] -  f +  s3; end end end else begin t0_2[14:9] <<= | (g /* x */ <<< 
      0 ? c |   a :  b); t0_2 &= t0_0[42:26] |  t0_0[38:35]; end end t0_1 = /* x */  3'd7 &&  (g ? g :  f[11:10]) &&  (t0_2 ===  d ? a
      :  32'b1000110111100001100110110001110); end else begin begin begin t0_0 *= 'h2 *  a; t0_0[4] =  c ? t0_2[31:24] ^~ (f ? b :  d[d[2:0] +: 4]) :  $unsigned(9'b111111101) // y + z
  ? 16 :  b >=  t0_2; end end end end begin if (a ^~  (~| g ~^  t0_0 >>>  /* x */ 5)) begin t0_0 =  {PU, 8'($signed(k) >>>  9)}; end end q0 <= (c[3:0] >=  t0_1 ^  k) >>  8 ; end
  always @(negedge clk) q1 <= - (b ? h[22:16] :  b);
  reg [3:0] m2 [0:7]; always @(posedge clk) begin if ('h55f1deb2 <<<   (PU &  (s3  |  k[37:34]))) m2[d[2:0]] <= int'(11 ==  d[7:6]); q2 <= m2[s3] + e; end
  logic [0:0] r3;
  always @(posedge clk) begin begin if (f0(d[a +: 1], e[s3])) begin r3 <=  & b; r3 <=  $unsigned(d
      ===  d) >=  1'd0; end else begin casez (c[1:0])  2'b11: begin r3 <=  (k ^~  a) -  e <<<  1; begin if (- h) begin r3 <=  ((h ? c :   h) ? s3 :  b) >=  (32'd173438919 <= 
g /  16); r3 <=  8'd132 /  3'sd2; end else begin r3 <=  &c[2:2]; r3 <=  (a ? 8'b11001
      :  a ||  h[20:15]) !=  | (s3 ^~  c); end end end endcase begin r3 <=  h; end end end q3 <= r3 ; end
endmodule
