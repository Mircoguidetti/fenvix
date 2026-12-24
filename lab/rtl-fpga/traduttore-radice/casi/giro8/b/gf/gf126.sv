module gf126_c2 #(parameter N = 6, parameter signed [5:0] K = -4) (input clk, input signed [8:0] x, input [2:0] y, output reg [15:0] z, output [2:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = y - x;
endmodule
module gf126(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg signed [32:0] q1, output [18:0] q2, output reg signed [7:0] q3, output reg [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input signed [3:0] x, input signed [2:0] y); reg [8:0] t; t = s3 <<  0; begin if (h +  d !=  h[16] &  (s3[1:0] ? 14 :  a)) begin t[d[1:0] +: 4] <<= (d ~^   y ? k <= 
      y	:  ~& b) ||  ~ k; end else begin t <<<= $unsigned(k); begin begin t[5:5] ^= g[12:12]; t =  (16'sh3a26 >=  d[3:2] |  {a, x}) >  (b ^~  x[3:3]) *  (g[11] &  f[d[2:0] +: 2]); end begin t[4:3] ^= g[c] ===   k &  // y + z
  ~& (f ~^  e); t =  h[2]; end end end end t >>>= c; f0 = e[s3 +: 3] ? d <<  5 :  g[10:1]; endfunction
  function automatic signed [3:0] f1(input [7:0] x, input signed [2:0] y); reg signed [4:0] t; t = f; begin if ((x >  y) /  4 ==  s3 %  5'd9) begin case ({a, b}) 2'd2: begin t[4:4] &= s3[2:2] +  16 >= 
32'sh71876ef9; t =  c
<=  f; end 4: begin begin if (h >>  2) begin t =  (a |  x[2]) -  {1'(g +  x[1]), a}; t[4:4] =  19>>> 
4 !=   {PU, PU, PS} ===  10<<<  (g >>  1); end end begin if (e[s3]) begin t[2] =  | ((t >  e) *  {PS, 11'(d)}); t[4:2] =  - e !=   - (c ^  b); end end end endcase end else begin t =  (c[3:3] >  t) /  1%  3'sd2; end end f1 = c |  h *  d	/  16; endfunction
  always @(negedge clk) q0 <= (7 ? 2 :  c) <=  k;
  logic signed [69:0] r1 = 0;
  always @(posedge clk) begin r1 <=  f1(~| e, f[c +: 4] ^  {d, 9'(14)}); q1 <= r1 ^ d; end
  wire [15:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf126_c2 u2 (clk, h	-  ((f
      > d) >>  9), t5'(f) <<<  // y + z
  8, z2, v2);
  logic signed [6:0] r3;
  always @(posedge clk) begin r3 <=  ^ ((r1 ? s3 :  k[31:20]) ==  (c ^ 
      b)); q3 <= r3 + 1; end
  logic [7:0] r4;
  always @(posedge clk) begin begin r4 <=  ^ c ^  $signed(r1) !=  r3; case (s3) 4'd14, 3: begin begin if ($unsigned(32'b1010111110000000101010001011011 &&  $signed(r3))) begin r4 <=  (c	>>>  g
      ^  g[14] +  f) >>>  /* x */ 2; r4 <=  unsigned'(e[7:4]); end end begin r4[1] <=  (f +  'h6fc8e1e9) *  a; r4[d[1:0] +: 1] <=  (~ // y + z
  k | 	a %  16) -  ~ f; end end 5: begin r4[7:6] <=  ~| f; end 3: begin r4[5:5] <=  (r3[5:4] %  2 |  9'(r1)) ~^  (r1 ^  'h364cdf75 &   d); end endcase end q4 <= r4 ; end
endmodule
