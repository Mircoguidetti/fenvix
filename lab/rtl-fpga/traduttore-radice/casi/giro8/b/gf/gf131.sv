module gf131_c0 #(parameter N = 7, parameter signed [5:0] K = -8) (input clk, input signed [32:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x + y; assign v = x % 5;
endmodule
module gf131_c3 #(parameter N = 6, parameter signed [5:0] K = -13) (input clk, input [8:0] x, input [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = ~y;
endmodule
module gf131(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [35:0] q0, output reg [7:0] q1, output reg signed [31:0] q2, output [11:0] q3, output reg [63:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [7:0] x, input signed [7:0] y); reg signed [4:0] t; t = {b, x, 2'(4'd6 ? {8'(s3)}	:  6)}; t[3:2] =  $signed(b <<  5) *  (e
      <<<  1); begin case (s3) 4: begin t[4:4] =  f; t[0:0] =
       g <=  k[d[2:0] +: 2] &&  t >=  (y[0:0] ^  d); end 5: begin t =   k >=  2'sh3; case (c) -2: begin t += b >=  signed'(5'd6); end default ; endcase end -2: begin t =  1'sh0; begin if (x[7:7]) begin t =  d
>>>  0; end end end 4: begin case (c) 4'd12: begin t =  c &&  ~^ k; t[1:0] =  a ? e >=  g :  y; end 4: begin t =  y[7]
      <  ~& c; end default ; endcase end default: begin t =	 f ? (y[c +: 3] ||  h) <<<  ~|	16'd5128 :  e[c[2:0]]; end endcase t[4:1] = /* x */  ~^ (c  <  y[1] <<<  4); end begin if (b %  7 +  (t[1:1] &&  g ==  s3)) begin begin t =  & b~^  f[d[2:0] +: 3] ==  /* x */ a; t += f[9:8] |  3'd7; end t =  x[7:7] <=  k
      ===  (h ^~  $signed(33'sh55e289b0)); end else begin t ^= {PS, PS, k[5]} ? + d[2:2] :  {3{3'(4'sh7)}} &&  c; case (c[1:0]) 3'd2, 3: begin begin t[2:1] =  {2{7'(y)}}; end t =  ~ 19 -  /* x */ h -  (x[7:5] ==   8'sh32 %  3'sd2); end 3'd5, 2: begin begin if (e) begin t =  g[c +: 3] ? y[7] // y + z
  :  d; t &= g *  (k[27:26] ? k >>>  h :  h[10]); end else begin t *= x %  1 + 	(32'sh50e52b3d ||  /* x */ d) ? t[3:3] :  (h[4:3] ||  k) >=  t; end end end 2: begin t =
       (f /* x */ >=  x[7:5] ===  e[5]) >>>  1; end default ; endcase end end f0 = e; endfunction
  function automatic [3:0] f1(input [3:0] x, input [2:0] y); reg signed [8:0] t; t = f /  5; t[d[1:0] +: 1] =  - d; begin begin if (g[12:1]) begin t *= f ==  byte'(f[a +: 4]); t =  (h -  2'b0 ~^  b) <=  a; end else begin t =  | (y ||  $signed(y[1:0])); end end t =  t; t <<= (e ||  // y + z
  ! d)
      ~^   a; end case (c) -2: begin t =  x ||  ('hac ~^  h[g[4:0]]) %  3'sd2; case (e[1:0] + 1) 0: begin t &= ~& (x[0:0] < 	k |   b >=  d); end 1: begin casex ({a, b}) 2'b00: begin t[7:3] =  k
<<  4 !=  (3'b11 ===  b	? f[d[2:0] +: 1] :  a); t[7] =  $unsigned(b ^  h); end 2'b01: begin t ^= (3'd4 |  a)>  f; end 2'b0?: begin t =  f
<  e >>>  6; end 2'bx?: begin t =  ({d} ===  PU) >>  ($signed(h) ? y
      :  {PU, x, 10'(d[7:0])}); t >>>= c; end default: begin t |= (k | 20 |  h[30:26] /* x */ <=  /* x */ c) <   (e // y + z
  !=  k); end endcase t <<<= & b ===  a >>  6; end 1: begin t -= f <<  (x ==  y[2:0] + 	9'd288); end 0: begin casez (e[1:0] + 1) 2: begin t =  b; end 0: begin t =  h; end default: begin t[2] >>>= 19
      ~^ 
      h; t ^= ~& c; end endcase t[6:4] =  {g, h[g[4:0]]}; end default: begin t =  t[6] >>>  3; end endcase end 5'd8, 2: begin t[3] =  (d ? f :
       c) *  'hb5 ^  f /  8; end 4'd12: begin casez (d[7:5]) 3'd1: begin begin t[7:3] |= 8'sh77 %  4; t =  s3[2:1] ? e[7:4] :  c[1:1]	<  a; end end 3'b01?: begin t =  (b ==  a
      >>>  8) /  2; begin if (e <<<  $unsigned(d) *  $unsigned(x)) begin t[6:2] =  {a, 2'('1), y} -  $unsigned(k); t <<= (a <=  // y + z
  | 3'b0)  >> 
5; end end end 3'b0?0: begin begin if (e ^  $signed(g) ||  t ===  k[37:36]) begin t[6:2] =  a &&  a >=  (c <  e); end else begin t[7:2] =  f[a +: 4]; end end t >>= 32'd1259933186 |  t; end 3'b100: begin t[6:1] <<<= ~ k[32:28]	? '0 &&  f :
       f %  5'd9; end default: begin t[8:8] =  ^ b ^  - c[2:2]; t -= k[33:31]; end endcase end default: begin t[8:8] >>= h; end endcase f1 = b /  2; endfunction
  wire [15:0] z0; wire [19:0] v0; assign q0 = {z0, v0};
  gf131_c0 u0 (clk, $unsigned(e ^  3'd2) <<  4, a, z0, v0);
  logic signed [30:0] r1;
  always @(posedge clk) begin begin if ((s3 ? f :  k) <=  {PS} &  {c, a}) begin casez (s3) 3'b0??: begin r1[18] <=  e /* x */ != 
(signed'(b)
? $unsigned(c[2:2]) :  s3); end -3: begin r1 <=  d >  g // y + z
  &&  (g[7:7] ==  d) - (g & 
g[s3 +: 4]); r1 <=  b
>=  $unsigned(~& k); end default: begin begin if ($unsigned((f[11:7] ? b :  k) ~^  s3)) begin r1[29:24] <=
 k[38:23]
      <<<  8; r1[20] <=  e !=  b; end else begin r1[18:13] <=  ~&
(f /* x */ & 
PU); r1 <=  f &&  t5'(k) <  /* x */ $unsigned(g[8]); end end begin if (b ~^  g) begin r1 <=  $signed(h >  (b <=  a)); end end end endcase r1[24:16] <=  (f ^  f) !=  PU &&  f; end end q1 <= r1 + 1; end
  reg signed [7:0] m2 [0:7]; always @(posedge clk) begin m2[c[2:0]] <= f0(k, ~| h) ==  e; q2 <= m2[s3] + e; end
  wire [3:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf131_c3 #(.K(1'b0)) u3 (clk, s3, $unsigned(d), z3, v3);
  reg signed [2:0] r4 = 1;
  always @(posedge clk) begin casez (c[1:0]) 2'b??: begin r4 <=  ! (f[s3 +: 2] -  d) ? 8'b1011111  &&  s3 %  4 :  r1; r4 <=	 - c; end default: begin begin if (b) begin begin if (b ^  s3 ==   f[12:11]) begin r4 <=  b; r4 <=  (f >> 5 ^  ~ g[3]) >>>  9; end end end end end endcase q4 <= r4 ; end
endmodule
