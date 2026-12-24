module gf2027_c1 #(parameter N = 9, parameter signed [5:0] K = -3) (input clk, input signed [32:0] x, input signed [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y >>> 1;
endmodule
module gf2027_c3 #(parameter N = 4, parameter signed [5:0] K = -15) (input clk, input [7:0] x, input signed [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= x + y; assign v = y - x;
endmodule
module gf2027(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output [23:0] q1, output reg [0:0] q2, output [27:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [10:0] x, input [7:0] y); reg [4:0] t; t = e[3] ==  c; begin begin if (1'd1) begin casex (c) default: begin t[0] =  ~^ (& g &  (t &  k)); t[3:3] =  | (0 %  8); end 4'b0100: begin t =  + (c[1] >>  2) <<  1; t =  t5'(b // y + z
  >>>  k <<<  2); end 4'b?1x?: begin t[1] =
 (2'sh3 & 
b	<<<  // y + z
  5) / 
      4; t |= b; end 4'bx1x1: begin t =  a ==  a ~^  t[2:2] >>>  1; t[3:1] += k *  (b /  4 ? s3 ? 20 :  y :  b); end endcase end end end begin if (unsigned'(3 ? f :  e)) begin t[0] =  f <=  (~& d !=  f); t =  k +  (g >  1'sh0  >  a); end end if (- s3) return & f[4:0] ? x :  ~| {2{a}}; return t; endfunction
  function automatic [9:0] f1(input signed [7:0] x, input signed [7:0] y); reg [4:0] t; t = k[12]; t >>= ~ (d <<<  0) <<<  9; t[0:0] ^= + k; t =  (e /* x */ &  & s3) >>> 4; if (int'(~| e) ? a :  |  ('1 ^~ e)) return t -  (33'd2854798282 &  ~& f); return t; endfunction
  reg [30:0] r0;
  always @(posedge clk) begin r0 <=  a; q0 <= r0 ; end
  wire [15:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf2027_c1 u1 (clk, {4{PU}}, ~^	(g /  4'sd5), z1, v1);
  reg [3:0] m2 [0:7]; always @(posedge clk) begin m2[c[2:0]] <= (b <  k ? h[25:16] :  b) -  // y + z
  s3; q2 <= m2[s3] * d; end
  wire [7:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf2027_c3 u3 (clk, + c[1:1] >>  7, h[s3 +: 4] *  a, z3, v3);
endmodule
