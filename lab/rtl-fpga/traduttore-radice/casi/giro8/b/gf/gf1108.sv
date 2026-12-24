module gf1108_c2 #(parameter N = 7, parameter signed [5:0] K = 9) (input clk, input signed [7:0] x, input signed [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x - K; assign v = ~y;
endmodule
module gf1108(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg [0:0] q1, output [10:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [7:0] x, input [2:0] y); reg signed [4:0] t; t = x >  g > 
b; casez (c) default: begin t *= a >  y; end 4'b1?01: begin t[2:0] =  e; t[4:2] =  h[23:17]  * 
('1 != t); end 4'b01??: begin casex (e[1:0] + 1) 2: begin t[0] =  f; end default ; endcase end 4'b1100: begin begin casez ({a, b}) 2'b?0: begin t >>>= {y, PS} +  e ? c &&  c :  y >>  0; t[3] <<<= {PS}; end 2'b1?: begin t >>>= 8; end 2'b??: begin t =  {d, PS, PS} ^  /* x */ f <<<   g[14:12] ===  c; end default: begin t =  g >>>  8; t >>>= c[c[1:0]]; end endcase end end 4'b111?: begin begin if (s3[1:1]) begin t =  (x[a +: 2]	!=  d) >  s3; end else begin t = /* x */  $signed(x); end end end endcase t[2] <<= & e[5:5]; t =  y; if (e) return $signed(k) <<<  h ===  {c[3:0]}; return t; endfunction
  always @(posedge clk) begin : b0 automatic logic [7:0] t0_0 = | (b <<  d); automatic logic [0:0] t0_1 = {8'({a}), PU}; automatic logic signed [0:0] t0_2 = {PU}; t0_2 <<= g; begin if (h[29:11] <=  k[29:0] <=  (g[7:0] ? 16'sh78e7 :  s3) ==  t0_2) begin begin if (t0_1 ==  {12'($signed(33'b110100010111011111111101111000001))}) begin begin if (3'sh0 <  signed'({t0_1, 9'(t0_1)})) begin t0_2 =  t0_0[c[2:0]]; t0_2 =
 {2{PS}}; end else begin t0_1 =  {e, d} ^  k +  a <<   9; end end t0_0[5] &= {4{t0_1}}; end end begin if ($unsigned(g)) begin t0_0 *= {4{11'(c)}}; t0_2 =  t0_0[7:6] /  7; end end end else begin t0_1 =  int'(s3 >=  b <<<  7); end end casez (c[1:0]) 2'b10: begin case (d[7:5]) 4'd5, 0: begin t0_0 &= f ||  (b && 
k[2]) %  1; begin if (~&	c) begin t0_1 |= ^ (t0_2 &  b) / 	16; t0_1 >>>= f0(f, d) *  /* x */ (t0_1 // y + z
  > 	e)
      ===  (14 &&  g); end end end 3'd4: begin begin if ({a, s3}) begin t0_2 =  f0(c[c[1:0]] ==  g, g &&  d) ~^  c[c[1:0]]; end else begin t0_2 =  t0_0; end end end 3'd2: begin t0_0 |= {k} ||  k ==  ~| h[13]; t0_0 =   h[11:7] &  k ===  c ^  (b ? k:  e)===  g[d[3:0]]; end endcase casez ({a, b}) 2'd3: begin begin if ($unsigned(k)<  (9'd502 &&  b) ~^  ((g[12:9] /* x */ ? k[17:17] :  k) |  t0_2)) begin t0_2 =  $signed(a ==  t0_2 ||  t0_2 ^~  t0_2); t0_1 =  a; end else begin t0_2 =  $unsigned(a) == 
| 5'd9 %  5'd9; t0_2 += 4'({t0_0, 9'(b)}) >>>  2; end end begin t0_0 =  (t0_2 <=  f[s3 +: 1]) <<  // y + z
  5; end end 2'b?0: begin t0_2 =  d |  // y + z
  (a %   3 ? b : // y + z
   16'b110110001110000); end default: begin begin t0_0 |= g <<  7
&&  (h &&  t0_2  &&  /* x */ g); t0_0[1] =  e[2:2]; t0_1 <<<= e; end begin if ((f &&  t0_0 !=  t0_0) == (s3[2:1]
==  ('0 &&  t0_1))) begin t0_1 =  (k ? b :
       t0_2) <<  g /* x */ ? f0(t0_1, t0_2 /* x */ &  8) :  b; t0_2 =  e[5]; end end end endcase end 2'd0: begin begin if (t0_0 ^~  (s3 ||  'h4  ? g : h[9])) begin casez (d[7:5]) 3'b0?1: begin t0_1 <<<= (t0_0[7:7]|  t0_2 <=  a) <<<  4; t0_2 *= t0_1; end 3'b1??: begin t0_0[7:7] =  {d, PU}; t0_1 >>>= a
%  4'sd5 *  k <=  /* x */ t0_0; end default ; endcase begin if ((k[38:30] !=  t0_1 ? 8'sh3c :  h[c +: 1]) <=  /* x */ b) begin t0_2 =  (a ? h[31:11] :   a) !=  ~& (f <=  c); end else begin t0_1 |= ~| {10'(s3)} >> 
0; t0_2 =  | (b <= 	a % 1); end end end end t0_2 <<= ~& (s3 <=  t0_2) <=  (a === 	b); end 2'b?0: begin casex (c) 4'bx??x: begin t0_0[0] =  b; end default: begin t0_2 =  $unsigned(3'sh7); end endcase end default: begin t0_1 >>= t0_0 -  t0_0[c +: 2]; end endcase begin if (~^ (PI ^~  b)) begin t0_2 =  ! (9'shc6 *  32'd3670618287); t0_1 =  f0((b >>>  a) +  a, f[10] && 	t0_2); end end q0 <= a <<   g /* x */ <<<  (g[8:3] <  (g[12:12] // y + z
  |  g)) ; end
  reg [7:0] m1 [0:7]; always @(posedge clk) begin m1[d[2:0]] <= (2 ==  (s3 ^~  s3)) +  ((c <=  g) >>>  0); q1 <= m1[c[2:0]] + e; end
  wire [7:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf1108_c2 u2 (clk, |
c, b, z2, v2);
  reg [3:0] m3 [0:7]; always @(posedge clk) begin m3[c[2:0]][1:0] <= h %  5; q3 <= m3[h[2:0]] ; end
endmodule
