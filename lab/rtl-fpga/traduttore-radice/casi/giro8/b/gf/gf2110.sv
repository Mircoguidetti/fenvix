module gf2110_c3 #(parameter N = 4, parameter signed [5:0] K = -13) (input clk, input [8:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf2110(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [3:0] q1, output [63:0] q2, output [35:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg signed [15:0] m0 [0:7]; always @(posedge clk) begin begin if (a) m0[g[10:8]][7:0] <= (d
      ==  s3) /  4'sd5; if (b) m0[g[10:8]][15:8] <= | (d[6] &&  c) ^~  c; end q0 <= m0[s3] >>> 1; end
  always @(posedge clk) begin : b1 automatic logic [30:0] t1_0 = (s3 ===  k) // y + z
  %  4'sd5	* 
      (6
/  8); automatic logic signed [47:0] t1_1 = k >>> 
g ==  (~& // y + z
  b  ===  k[37:17] // y + z
  << 	2); automatic logic signed [2:0] t1_2 = (d[2:1] ^  b)
<<  5; begin if (e) begin t1_0[10:9] =  {d} ~^  17; begin if (e ? s3 >>  (5 &  /* x */ 4'd4) :  t1_1 *  t1_1[38]) begin begin if (e +  ~| g[c]) begin t1_2 =  b>=  d; end else begin t1_1 += (g[8:2] !=  & s3[0]) /  5'd9; end end begin if (t1_1) begin t1_0 =	 k[s3 +: 3] <=  a ? t1_0[27:6] ? t1_1
:  a <<<   b // y + z
  :  c & 	s3; t1_2[0] >>>= b -  9 !=  unsigned'(c) *  (c <<<  0); end else begin t1_0 =  {s3[2:2]}; t1_0 = // y + z
   t1_0; end end end else begin begin if (^ (a +  c[0:0])) begin t1_0 <<<= t1_0 ? 15 >  {g[15:15]} :  g &&  s3; t1_0[d[1:0] +: 3] =  t1_0[30:2] // y + z
  ^  20'(a) == 	(c ^  t1_1); end end end end end else begin t1_1 &= a; begin begin if (t1_2[2] -  t1_2 ^~  (t1_2 ? h
      :  g)) begin t1_2 =  (f <  b ? $unsigned(h[s3 +: 3]) :  2'sh1 ~^ 	'h353be6d1) || 
      $unsigned(h) +  (k[11:11] ^  c[3:0]); end else begin t1_0 >>= ^ t1_0; end end end end end casez ({a, b}) 2'b0?: begin t1_0[1] =  signed'(h); begin t1_0 =  {g, t1_1, s3} <=  t1_0[28:14] &  // y + z
  t1_0; end end 2'b?1: begin t1_0 =  t1_0[23] *  ((h ? h :  g) ===  s3[0] >  k); begin if (t1_1[c +: 4] // y + z
  |  d ~^  f[10:3]) begin t1_0[d[1:0] +: 4] =  (11 >>  3 ? a :  d) ? ~| 32'd1348998175 :  k[0]
< 	t1_0; end else begin casex (e[1:0] + 1) 2: begin t1_0 <<<= ~ a
      <<  1 <<  0; t1_2 >>>= d	? k[38:31] // y + z
  :	 ~& (t1_2 ? f :  'h73); end 3: begin t1_1 =  h; end 1: begin t1_1 <<<= (t1_2 &  t1_1) -  33'd7279768449 <<  9; t1_2[2] =  c; end 2: begin t1_1 += - a; t1_1 =  (b ||  t1_2) *  18; end default: begin t1_2[0] =  k; t1_1 =  b; end endcase t1_2 =  k[c +: 3]; end end end 2'b1?: begin begin if ($signed(a) >=  (h[d[4:0]] &  g)) begin casez (e[1:0] + 1) default ; 2: begin t1_2 <<= e; t1_0 |= {11'(t1_0[d[2:0] +: 4] ^~  'h3), h[d[4:0]], c[2:2]}; end 0: begin t1_0 =  4'(d); end 2: begin t1_1[28:16] = /* x */  t1_2
      % 	1
==  e ~^  (8'd187 ? 13 :  t1_2) <  int'(c[3:3]); t1_2 =  ! ('1 +  t1_0); end endcase t1_0[c[1:0] +: 2] =  b ||  /* x */ g[d[3:0]]; end else begin begin if (s3) begin t1_1 =  c; t1_1[46:32] -= a !=  g; end end end end begin if ({t1_2}) begin begin if (d +  c -  20'(f)) begin t1_0[27:24] =  33'sh17b30486f
      -  t1_2 +  ~^ '0 < 
(c	==  d); t1_0 ^= a; end end t1_2 =  d; end else begin t1_2 =  (15 ===  a ? b :  s3) <=  19>>>  a; t1_0 =  (b ? t1_1 :  PS) // y + z
  <<  8; end end end 2'b0?: begin t1_2 = /* x */  a &  e >>  8; end endcase t1_2 =  (c %  8 |   s3) >  g; begin if ((d // y + z
  <  1 /  7) +  (+ t1_1
      >>  0)) begin begin if (s3) begin begin if (g |  (4'd1 |  a)) begin t1_1 =  b /* x */ /  4; t1_2[1] |= k[s3 +: 4]; end else begin t1_2 = a ^  (f ^~  g[c]); t1_1 = t1_2[2:1]; end end end else begin t1_0[28:24] <<<= k; case (c[1:0]) 1: begin t1_2[2:2] =  (PS -  h <=  (e[5:1] |  t1_1[29:0])) <<<  3; end default: begin t1_0 =   c; end endcase end end begin if ({t1_0} *  t1_0) begin begin if ($unsigned({t1_1})) begin t1_2 *= ~& $unsigned(b); end else begin t1_1 += f[1]; end end t1_2 *= (b ^  h) !=  a ? 9'b111111010 >  t1_2[2:2] !=  /* x */ f :  t1_2 &  {12'(e[s3]), PU, 3'(e)}; end end end else begin t1_0[17:12] =  e *  h	>=  e; end end q1 <= c
      %  2 ; end
  wire signed [2:0] w2 = | (c  ||  d) <<  7;
  assign q2 = (c ===  16'd64984) <<<  5 ^~ 
d;
  wire [15:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf2110_c3 #(.K(18)) u3 (clk, f, e !=   (f ^  (g ^~  c[3:3])), z3, v3);
endmodule
