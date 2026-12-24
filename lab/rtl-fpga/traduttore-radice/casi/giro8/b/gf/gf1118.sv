module gf1118_c0 #(parameter N = 6, parameter signed [5:0] K = -15) (input clk, input [3:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y - x;
endmodule
module gf1118(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [15:0] q0, output reg signed [12:0] q1, output reg signed [3:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input [2:0] y); reg [4:0] t; t = f <<<  33'd2571911741 ~^  ~ /* x */ b; t[2:0] =  a ==  20'(1
      >  b); if (g ^~  s3 <=   t >  (h ? a :  e)) return 9'd105 <<  9; return t; endfunction
  wire [7:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf1118_c0 #(.N(6), .K(-4)) u0 (.clk(clk), .x({3{PU}} <  g ===  f0(33'b111111010001100001001000100101001, f)), .y(+ (! (d >>>  g))), .v(v0), .z(z0));
  reg signed [3:0] m1 [0:7]; always @(posedge clk) begin m1[c[2:0]] <= a | 
b ? f :  s3; q1 <= m1[h[2:0]] ; end
  always @(posedge clk) begin : b2 automatic int t2_0 = c[3:1]; begin if (c /* x */ ==  f |  f ^~  d) begin t2_0 =  d /  2; end end t2_0 >>= a &&  f; begin if ((b &&  & g) >>> 	4) begin t2_0 =  a &&  h ? g :	 (t2_0 &  12) == 
{d[7:4], 8'(h)}; begin if (3 *  (~ k[c +: 4] &&  unsigned'(f))) begin begin if (~| (h ==  s3[1:0]) ? c ? c+ 
      b :
 d :  PS <=  e) begin t2_0 =  b <<<  5	>>  4; t2_0[29:15] =  e ^  b - 	c[3:0] ? ~^ h  :  s3 ~^  g <=  b; end end case (d[7:5]) -3: begin t2_0 >>= (k ^  t2_0[23]) -  4'(s3); t2_0[22:13] -= {s3, s3, k} ~^  g[d[2:0] +: 2]; end 3'd7: begin t2_0[2] ^= t2_0; t2_0 =  ~
      s3; end 3'd2: begin t2_0[31:7] <<= s3[2:2]  ^~  2; end 4'd3, 0: begin t2_0 ^= d >  c[3] <=  ($signed(s3) <=  b); end default ; endcase end else begin case ({a, b}) 3'd0, 3: begin t2_0[16:8] =  a ==  ~ (b |  b); t2_0 =  (b &  'h93 ^  b >>  c) *  (h &  k <<  5); end default: begin t2_0[30] =  (f[7:5] ===  k)
      >  t2_0[31:9]; t2_0[3] ^= b |  f0(e !=  f[6:4], f <<<  6); end endcase t2_0[26:2] = // y + z
   d ? t2_0 :  c; end end end else begin casex (d[7:5]) 3'b?1x: begin t2_0 =  (1'sh1 %  2
&&  a)
      >  f; begin if (8'shad ^  g[15:15] &&  k &  a |  e
      -  k) begin t2_0[17] =  (b + 
      s3 ? c :  $unsigned(a)) %  2; end else begin t2_0[24:20] >>>= k <<< 
9 !=  c; end end end 3'b0?1: begin t2_0 =  (3'd1
>=  // y + z
  b // y + z
  ~^ 	d >  6) ==  c; t2_0[3] =  ((a ? f :  g) ? a /* x */ <=  b :  g) !=   t2_0 -  e[6:5]; end 3'bx0?: begin t2_0[10:9] =  ((e |  k[34:20]) &  (d[c[2:0]] ? g[c] :  c[2:1])) ==  f[11:10]; end default: begin case ({a, b}) 2: begin t2_0 -= 2'd1; t2_0 |= a? t2_0 :  f&  s3[2]
<<  e; end default: begin t2_0 =  a
%  2%  5 /* x */ >=  11; end endcase end endcase end end q2 <= {t2_0, f, PS} ; end
  reg signed [47:0] r3;
  always @(posedge clk) begin begin if ((~ c
>=  $unsigned(s3))  *  (1'sh1 == h)) begin begin if (f0(+ f ^~  a <<  h, d ^~  (g ? a :  f[12:2]))) begin begin if (~| (~|
a) &&  (k <  1'd0 ? g :  + c)) begin r3 <=  d ~^  ~ s3 >=  c; r3[c[1:0] +: 2] <=  (e &&  c) <  (4'b11 &  a); end else begin r3 <=  ({1{11'(b)}} ? b :  e[5:1] > 
      d[s3 +: 2])^~  9'(b); r3 <=  (h >  f || (a ? s3 :  s3)) /* x */ ^  {d[7:7], 11'(f)} +  g; end end begin if (!
(a < 
      {f, PS, h[d[2:0] +: 2]})) begin r3[40:36] <=  int'(s3); end else begin r3[31:25] <=  d >=  h &  13; end end end else begin r3[c[1:0] +: 1] <=  $signed(c) %  4'sd5 ||  a >>>  3; r3 <=  k[a +: 4] <<<  /* x */ 3; end end r3 <=  $signed(a); end end q3 <= r3 ; end
endmodule
