module gf1090(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [31:0] q1, output reg [7:0] q2, output reg signed [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [10:0] x, input [2:0] y); reg [8:0] t; t = d[1:0] &  b ? {d, e[7:7]} :  k +  k; t =  t; f0 = ^ y; endfunction
  function automatic signed [3:0] f1(input signed [3:0] x, input signed [7:0] y); reg signed [15:0] t; t = ((9'b100100110 ||   g) &  e[5:0]) ==  ((33'sh1546ca958 |  a) // y + z
  ^ 
      t <<< 
x[3:0]); t[5:4] =  ~^ (+
9'b101000000 + a); t[10:6] =  ~& $unsigned(e) >  e; f1 = d; endfunction
  always @(posedge clk) begin : b0 automatic logic signed [6:0] t0_0 = (g||  // y + z
  33'd7580187407 ==  g) >>>  ((2'd3 |  d) >  ! s3); automatic logic [15:0] t0_1 = $unsigned(a >>>  3); t0_0 =  (c ||  g ^  t0_0) * c; casex (e[1:0] + 1) 2: begin t0_1 <<<= ((g[4] ? f[10] :  t0_1) /* x */ &&  t0_0 /* x */ <<  h) & 
      (d // y + z
  ? s3 :  e) <<<  1; end 1: begin case (e[1:0] + 1) default: begin t0_0 =  d[d[7:5]] *  $unsigned(e +  a); end 3: begin begin if (a) begin t0_0 =  {4{9'(int'(f[9:9]))}} <  k; end end t0_1[12:11] =  + s3; end 1: begin begin if ({1{a}}) begin t0_0 =  s3[2:2] ^~  d; t0_1 >>= g; end else begin t0_1 =  c[3:2] ~^ 
      h ? s3[2:2] &  f &  e[7:5] >>  11 :  (k	+  s3) %  4; end end end 1: begin casex ({a, b}) default: begin t0_0 ^= g[15:6] >>>  6 ? $unsigned(s3[1:0]) :  f ? t0_1[10:7] :  b; end 2'b??: begin t0_1 >>= ~^ k[30:14] &  5'd23; t0_1 -= {e[7:5], f, d[s3]} >= 
t0_0; end 2'b00: begin t0_0 &= + h !=  s3; t0_1 =  'h7b51366d; end endcase t0_0 =  e ? d >>  /* x */ s3[1:0] :  ! f[4:1] >>>  // y + z
  (11 <<  8); end endcase t0_1[15:13] =  ($signed(9) &  '0) ==  t0_0 >=  $signed(f); end 1: begin begin if ((k[32:15] ? f :  c) ==  (k[c +: 1] ? b *  s3 :  g >>>  s3)) begin begin if (t0_0 !=  (e |  b ===  c)) begin t0_0[4:0] =  PS; t0_1 =  5'sh7 ^~  ~| d // y + z
  >  c; end else begin t0_1[15:15] *= d  ? {3{s3}} // y + z
  ^ 
d	:  16'sh8c97 ^  b *  g; t0_1[11] =  d[5:5] <<  5; end end t0_0 <<= ~^
      c[3:3]; end end t0_1 =  d ===  c !=  int'(a /  4'sd5); end 2: begin casex (c) 4'b1?11: begin begin if (c[2]) begin t0_1 =  g
      ? e :  f; t0_0 &= & (s3 ~^  e) -  {c, e}; end else begin t0_1[14:14] |= k !=  9'sh17f; end end end 4'b?x00: begin t0_0 =  '1; t0_1 =  {4{h}}; end 2: begin case ({a, b}) 2'd0: begin t0_0[4:3] =  h // y + z
  *  g[15:10]; end default ; endcase end 4'b00xx: begin begin if (15 ||  (PN !=  s3 ? s3 :  h)) begin t0_0[2] <<= (2  <<  8) %  4'sd5 %  4; end else begin t0_0 = /* x */  ~&  t0_1; t0_1 =  3 ? h <  t0_0[2:2] :  k ? k :  d[7]; end end begin if (9'sh63) begin t0_1 &= e === 
13 <=  (a ==  7); t0_0[0] =  b ==  d[c[2:0]] ? a >  h <=  {PS} :  s3 ? a
:  b; end end end default: begin begin t0_0 =  & // y + z
  b; t0_1 =  (t0_1[d[3:0]] !=  e) // y + z
  >>>  (h
      ^~  {3{c}}); end begin if ({1{10'(h)}} ^~  e >   d ==  (h  ? h
      :  h)) begin t0_1 += ! h; end end end endcase end default ; endcase begin if ({c, e}) begin begin if (! // y + z
  (~ b <  s3)) begin t0_1[0] =  h; end else begin begin t0_0 |= | (g ? h <<<  c[3] :  t0_0); t0_1 =  + (e <<<  0); t0_0 =  7 >>>  'h54f0405d >>>  ! t0_1; end end end begin if (e |  g[13:5]) begin begin t0_1 =  k[d[2:0] +: 1] ===  d /  1 >>  7; t0_0[4:4] =  f[c +: 3] %  8	-  t0_0; end t0_1 -= e; end else begin t0_1[d[1:0] +: 3] =
       c; t0_1 ^= a !=  20; end end end end t0_0 =  {h, k, c}; q0 <= t0_1 <<  5 ; end
  always @(negedge clk) q1 <= f ^~  {PU, g, c} !=  b;
  reg [31:0] m2 [0:7]; always @(posedge clk) begin m2[d[2:0]][15:0] <= s3 ^  e >>  8
<<  6; q2 <= m2[s3] >>> 1; end
  reg [11:0] r3;
  always @(posedge clk) begin r3 <=  s3[2:1]; q3 <= r3 ; end
endmodule
