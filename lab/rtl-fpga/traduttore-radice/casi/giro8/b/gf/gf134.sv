module gf134_c0 #(parameter N = 3, parameter signed [5:0] K = 0) (input clk, input signed [7:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = x % 5;
endmodule
module gf134_c1 #(parameter N = 7, parameter signed [5:0] K = -17) (input clk, input signed [3:0] x, input [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = ~y;
endmodule
module gf134_c2 #(parameter N = 5, parameter signed [5:0] K = 19) (input clk, input signed [32:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x * y - N; assign v = ~y;
endmodule
module gf134(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [15:0] q0, output [6:0] q1, output [35:0] q2, output reg [32:0] q3, output signed [32:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [10:0] x, input signed [7:0] y); reg [15:0] t; t = k &&  e[7:6] ^~  s3[2:2]; t >>>= {4'(& c), x, PU} >=  ((k ? h[s3 +: 4] :	 b) ==  h); t =  y %  8 &&  f ~^  h; begin if ({4{y}}) begin begin case (e[1:0] + 1) 1: begin t >>>= b ? g ? k  :  g[11:6] *  k :  t ? a : // y + z
   f[11:7] <<  d[5:1]; t =  b | 
& b; end 0: begin t[12:10] =  e ^  y; end default: begin t =  {4{c}}; end endcase end t =  e[s3]	>=  (c -  32'b10100000100110011001001100101010 ? x[10:9] :  2'sh3 *  1'sh1); end else begin t =  c; t[8:7] &= t[c]; end end if (h[26]) return g[14:3] &  g +  t; return t; endfunction
  wire [7:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf134_c0 #(23) u0 (clk, ~^  3 ? (h |  a) %  3 :  ^  c, 20'(g), z0, v0);
  wire [3:0] z1; wire [2:0] v1; assign q1 = {z1, v1};
  gf134_c1 #(.N(9), .K(-3)) u1 (.clk(clk), .x(16'shf3ab), .y(f[11:11] ===  f0(9'd113 >=  16'd56915, g)), .v(v1), .z(z1));
  wire [15:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf134_c2 u2 (clk, '0, {12'(c), s3, k[d[2:0] +: 1]}
? d %  1 && 
      $unsigned(s3) : // y + z
   {10'(c)}, z2, v2);
  always @(negedge clk) q3 <= e >=  d[s3] ==  // y + z
  g +  (c[3:3] &  e[7:7]);
  wire [35:0] w4 = a;
  assign q4 = (c ~^  g) >>>  8
^  k <<<  7;
endmodule
