module gf1097(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [0:0] q1, output reg signed [12:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(negedge clk) q0 <= {2{g}};
  always @(negedge clk) q1 <= c[3:2] <  (d &&  k &  e);
  logic signed [0:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 1; else r2 <=  a;
  always @(posedge clk) q2 <= r2;
  always @(posedge clk) begin : b3 automatic shortint t3_0 = unsigned'(a /   1); t3_0 ^= ~| k >>>  f[a +: 2]; case (e[1:0] + 1) 4: begin t3_0[10:7] =  ({4{PS}}
      ^  a) ==  r2; begin if (b) begin begin t3_0 <<<= f; end end else begin t3_0 =  (f ? s3 +  a:  ~| s3) *  (c[c[1:0]] %  3'sd2); end end end 0: begin begin if ({8'(d), d[5:4], k}) begin begin t3_0 += g[d[3:0]] * 	(d ? g :  s3) -  {10'(9 <=  d)}; t3_0[d[1:0] +: 1] =  s3 ^  g -  s3 *  f; end t3_0[d[1:0] +: 1] =  $signed(c) ? $unsigned(e[7:1]) &&  + k :
       d; end end end 1: begin begin t3_0 =  ~& (t3_0 ===  d) +  (4  -  -	6); t3_0 =  r2<<  4; t3_0 =  & PS ===  (k&  c) %  5'd9; end t3_0[10:5] ^= e[c +: 3]; end 0: begin t3_0[5] =  ((e[7:5] ? h[24:22] :  'h2b) ? g :  a -  h) <=   (r2  >=  s3); end default: begin t3_0[6:0] =  a; t3_0 >>>= f[6:6]; end endcase q3 <= f ; end
endmodule
