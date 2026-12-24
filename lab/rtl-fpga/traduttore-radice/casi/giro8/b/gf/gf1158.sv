module gf1158_c0 #(parameter N = 6, parameter signed [5:0] K = -2) (input clk, input [3:0] x, input signed [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = ~y;
endmodule
module gf1158(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [10:0] q0, output reg [63:0] q1, output reg signed [0:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [7:0] x, input [2:0] y); reg [4:0] t; t = 4'she; t =  $unsigned(b) &&  f; t[3] =  x // y + z
  ? 3'b100 ? a ? a :  d :  g[8:2] // y + z
  <<  0
:  5'd19  *  h<  k; if (s3) return x <=  x ===  s3; return t; endfunction
  wire [7:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf1158_c0 u0 (clk, g, {f[2]}, z0, v0);
  always @(negedge clk) q1 <= (b ? k :  a *  16) -  (+ s3 <=  3'd7 >>  c);
  always @(posedge clk) begin : b2 automatic logic [31:0] t2_0 = {PU, 4'(e[1])}; automatic byte t2_1 = (h ===  (17 |  f[1])) %  3'sd2; automatic logic signed [3:0] t2_2 = {9'(h[26:23] <  (8'sh59 &  g))}; t2_1 =  $unsigned(t2_2); begin if (d !=  $unsigned(f) &  s3) begin case (c) 7: begin t2_1[d[1:0] +: 1] =
 {t2_0} ===  t2_1; end -3: begin case ({a, b}) 4: begin t2_2[2:0] |= s3 +  $signed($signed(c)); t2_0[19:10] =  a <<  9; end default: begin t2_0 =  {a} %  4; end endcase t2_0[10] <<<= t2_0[26:13]; end default: begin t2_0 *= |  (h *  (h <<<  e[7:7])); t2_0 =  int'(f); end endcase end end q2 <= f0(h ^  t2_0, PS) >>>  /* x */ 5 ; end
  always @(posedge clk) begin : b3 automatic logic [32:0] t3_0 = ('h69b81b9c
>  g <<  7) >> 
5; automatic logic [2:0] t3_1 = 4'(c /* x */ <<<  1 ? c %  5'd9 :  ~& k); automatic logic signed [0:0] t3_2 = g &  d; t3_1 =  t3_1 %  8; begin if (t3_0 !=  b <=  ~& b) begin t3_1[2] =  d[4:3]; t3_0 =   17; end end begin if ($unsigned(t3_2)) begin case (c[1:0]) 3'd1, 3: begin t3_1 =  (t3_1 ^  k) <<<  1; end 2'd0: begin t3_1 =  ~^ (s3[2:1] &&  t3_0) ? d :  d; end default ; endcase end else begin begin if ($signed((PI<<  7) *  a)) begin t3_2 =  k *  {4{t3_1}}; begin if (h ==  t3_1 *  g[a +: 3]
? ^ (t3_1 // y + z
  ? t3_2	:  s3) :	 c) begin t3_2 -= {f, a, PU}; end else begin t3_0[6:0] =
 (e[4:4] ~^  // y + z
  b ^  (c ? a :  c[3:3])) == 
      9'b1110111 <<  8; end end end else begin begin if ({e[7]}) begin t3_2 =  16'sh9b6a ^~  a; t3_0 =  {12'(b)}; end end begin t3_1[1] =  (b ? s3 |  t3_0[a +: 1] : // y + z
   k) >=  (13 -  a ? h[s3 +: 4] :  'hf2f5c6c); t3_1 =
 ~ (a |  a) <<  0; t3_1 =  (d &  s3) ==  d &  (f[5] // y + z
  ~^  t3_2); end end end t3_1 ^= f[12:12] >=  (3'd4 ^  g[13]) ^  g; end end q3 <= b ~^  s3 ; end
endmodule
