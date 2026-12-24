module gf1064(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [12:0] q1, output reg [7:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [7:0] x, input signed [7:0] y); reg signed [15:0] t; t = ~& y ? x ^  ~ c :  e ==  {t, 2'(t)}; t =  s3 == 
      b ==  // y + z
  x <  (a || 
t); if (& (f /  3'sd2) |  ^4) return y >>  1; return t; endfunction
  function automatic [3:0] f1(input signed [3:0] x, input signed [7:0] y); reg [4:0] t; t = {4{k[s3 +: 1]}}; t =  (18 ? x[2:2] :  x) ~^  (d[3] ? g :  k) >  (32'sh67e6f102 <=  c[3:0]); f1 = (f <  d /* x */ ||  s3[2:1]) <=  k; endfunction
  logic signed [30:0] w0; always @* begin w0 = {1{e}} ^  1'b1 -  e; w0 =	 {8'(k  ^  c  ? h[d[4:0]] &&  e :  e)}; end
  always @(posedge clk) q0 <= w0;
  logic signed [32:0] r1;
  always @(posedge clk) begin r1 <=  (k ^~  ~ e) &  {2{a}}; q1 <= r1 + 1; end
  always @(posedge clk) begin : b2 automatic logic signed [11:0] t2_0 = g[15:13]; automatic logic signed [47:0] t2_1 = ~^ {r1}; t2_0 =  a; begin if (t2_0[2:2] ? (11 >  c)
      <<<  8 :  $unsigned(a ? t2_0 :  d)) begin begin if ((a <  (k ? d :   e))  /  1) begin t2_0 += a // y + z
  +  9; t2_0 =  c +  - d[3:3] >>>  6; end end t2_1 =  h; end else begin begin begin if ({r1}) begin t2_1 -= e; end else begin t2_0 =  r1 >  (f /* x */ &  19)	<<  6; end end case (s3) 2: begin t2_1 =  t2_1 &&  + (r1 /  2); end 4'd4, 0: begin t2_1[41:36] =  | {s3, g[d[3:0]], k}; end default: begin t2_1 =  f[a +: 1] ^~  // y + z
  f[11:7]; end endcase begin if ((h &  d[6:3]) >>>  // y + z
  7 ? t5'(d ===  33'b100111010011110011010100100100010) :  h ==  /* x */ g[12:11] ~^  32'shd0932a2c) begin t2_1 =   k[37:23] ? (4'sh4 |  b) >=  (a &&  w0[a +: 3]) :  d /* x */ >  b >>   6; end else begin t2_1 -= PU < 
      & (b >=  t2_1); end end end t2_0 =  k[c +: 1] ? t2_1:  9'sh36 &&  g >  PN; end end t2_0[8:0] =  ^ $signed(1); casez (c) 4'b?11?: begin case (c[1:0])  -2: begin begin if ((r1 |  w0) -  (a <   (c <=  b))) begin t2_1 =  w0[c +: 1]; t2_1[25:15] =  $signed(h); end else begin t2_1 =  (e /* x */ <=  g) /* x */ >>>  4 <=  1'sh0; end end t2_0 =  e; end endcase end 4'b100?: begin t2_0[7:4] <<= f1(c[c[1:0]], 9'(b)); begin if ((h[d[2:0] +: 3] > 
h // y + z
  ~^  f[7:4] <=  g[a +: 1]) ===  16'b100111010101011) begin begin t2_1[c[1:0] +: 3] <<<= k[a +: 1]; end end else begin begin if (e /  16) begin t2_0 =  (k &  g
==  r1)
      %  8; end else begin t2_0 *= c; t2_1[32] =  a |  s3 /  2; end end end end end endcase q2 <= w0 +  8'd202 ; end
  always @(posedge clk) begin : b3 automatic logic [2:0] t3_0 = h <= (w0[25:23] >=  r1) !=  (b ^  (8'she2 ~^  g)); automatic logic signed [11:0] t3_1 = f; t3_1 -= (e[6:6]	^  h) & 
      f; t3_0 =   g +  ((h ^~  b) <<<  5); t3_0[2:0] =  r1; q3 <= c >  /* x */ (t3_0 != 	g) >>>  5 ; end
endmodule
