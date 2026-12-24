module gf1140_c0 #(parameter N = 6, parameter signed [5:0] K = 6) (input clk, input [32:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x - K; assign v = y - x;
endmodule
module gf1140(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [15:0] q0, output signed [63:0] q1, output reg signed [12:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [7:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf1140_c0 u0 (.clk(clk), .x(g[c] ~^  ^ 5), .y(3'b101), .v(v0), .z(z0));
  wire signed [2:0] w1 = (t5'(g) ? {e, k} :  6 ? g[8]
:  5'shf) &&  (~^ g ? e :  k);
  assign q1 = e >>>  8 ||  ~& (k %  4'sd5);
  logic [3:0] r2;
  always @(posedge clk) begin r2 <=  signed'(a &&  (c[3:3] ||  b)); q2 <= r2 ^ d; end
  always @(posedge clk) begin : b3 automatic logic [47:0] t3_0 = e[c +: 4] -  (w1 <  // y + z
  f); automatic logic [3:0] t3_1 = e[1:0]; begin if ((b ^~  (g /* x */ &&  a)) -  (k -   32'sh5e7d8817 === w1)) begin case (c) 4'd7: begin t3_1[0] >>= k &  t3_0 /  7 >  '1; case ({a, b}) 5: begin t3_1[2:1] >>= t3_0/  4; end -2: begin t3_0[15] &= t3_0 * (d == 
f[11]) ~^  w1; end 2: begin t3_0 =  r2 >>  4; end 3'd5, 0: begin t3_1[3] =  t3_1; t3_1 += r2 >  {5'(t3_1), r2, 2'(a)}; end default: begin t3_1[1:1] =
       ~| (h ~^  s3[0:0]) !=  f; end endcase end -3: begin t3_0 =  g /  5; end 5'd19, 2: begin case (e[1:0] + 1) 0: begin t3_0[d[1:0] +: 4] ^= unsigned'(s3 >=  0) <<< 3; end 0: begin t3_0[12:10] += {e, r2, s3}; t3_1 =  (s3 ~^  h) >>   h[28:3]; end 3: begin t3_1 |= f; end 2: begin t3_0[44:38] =
 e[7:4]; t3_0 -= t3_0; end default: begin t3_0 >>= signed'(| h); t3_1 += h ^~ e; end endcase end endcase end end begin if (w1[2:1] >>> 	1 ===  (t3_0[26:3] ||  k)) begin t3_1 <<= (b ? c? '0 :  18 :  g <<  6)	=== 
(2 ===  g[15:7]); case (c) 4'd15: begin case ({a, b}) -3: begin t3_0[38:16] -= byte'(c); t3_0[c[1:0] +: 1] =  t5'(b); end 3: begin t3_0 <<<= t3_0 <  w1; t3_1[1] =  - (~| a); end 2'd2: begin t3_0 =  (r2 |  5) <<<  signed'('h86) ? g :  g; t3_0[24:4] =  a ===  (8'd73 ? d :  a) ===  3'sh2; end 5: begin t3_1[2:2] =  (h[1] &&  PN &  8'sh3) <=  unsigned'(t3_0[31:1]); t3_0[40:37] =  $signed(5 +  b) &&  c[1:0]; end default: begin t3_0[47:39] =  (w1[1] &  d[5:1]	^  t3_1) === 	(c[1:0] ||  d) <  d; t3_0[41:41] -= d; end endcase t3_1 =  ^ e; end 5'd29, 0: begin t3_0 =  a %  16 ? g :  f[9:9] >>  (w1 <<<  5); end 0: begin begin if (~^ (d
^~  b)) begin t3_0 *= (e +  d  >=  (b !=  r2)) % 
5; t3_0 =  e[6:1]; end else begin t3_0[45] =  c[3] >>  (t3_1 ==  b) <=  h
<<  4; end end end 4: begin case (d[7:5]) default: begin t3_0[23:2] =
       (b &&  ~^ 32'sh2f2eec0e) <  ('hc5 >=  (h ==  c[2:0])); end 4'd5, 2: begin t3_0 =  $signed(r2 /* x */ +  f <=  c); end 3'd1: begin t3_0[47:47] =  (g[10:4] ~^ 	t3_0) >=  e ? (a ||  t3_0[44:36]) /* x */ !=  | e // y + z
  :  9'(h)
<<  b; end 3'd1: begin t3_1 =  c; end endcase end endcase end end t3_1[3:1] ^= c ~^  // y + z
  (r2 ? 2'd3 :  d[d[2:0] +: 3]) *  h; begin begin t3_0 =  t5'(32'b1111100101101101101100111111101); end end q3 <= g <=  $signed(w1) ; end
endmodule
