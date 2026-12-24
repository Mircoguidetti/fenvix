module gf1119_c0 #(parameter N = 4, parameter signed [5:0] K = 14) (input clk, input [7:0] x, input signed [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y - x;
endmodule
module gf1119_c2 #(parameter N = 4, parameter signed [5:0] K = 10) (input clk, input signed [3:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = ~y;
endmodule
module gf1119(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [10:0] q0, output [31:0] q1, output [35:0] q2, output reg [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input [7:0] x, input [7:0] y); reg signed [4:0] t; t = s3; t[0] <<= {g}; if ({PS, t}) return g[8:6] &  (2'd1 ^~  (a // y + z
  ~^  f)); return t; endfunction
  function automatic [3:0] f1(input signed [3:0] x, input signed [2:0] y); reg [4:0] t; t = {d[7:7], x}; begin t[1] *= ~ ({d, t, c} ? 12 :  d); end f1 = 2'd2; endfunction
  wire [7:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf1119_c0 #(.K(1'sh0)) u0 (clk, c, $signed(h ==  /* x */ g[14:13])+  s3, z0, v0);
  wire [2:0] w1 = (e ||   g[a +: 2] |  PU) &&  h &  {a, 9'(19)};
  assign q1 = e;
  wire [15:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf1119_c2 u2 (clk, {w1} ^~  s3 <=  (h ? s3 /* x */ :  b), ((33'sh15527487b &&  18) ^~  s3) -  a, z2, v2);
  logic [69:0] r3;
  always @(posedge clk) begin begin r3[52:22] <=  ((d ? d :  c) ? a /* x */ :  e ^~  k[31:30]) <<<  6; begin if (f[3] <  // y + z
  k[30:22]) begin begin if ((g <=  d) <<  (h ? c :
       e) ? {3{7'(k <<<  6)}} :  b) begin r3 <=  {8'(d[6:5] *  (c %  1))}; r3[67:27] <=	 h <=  + f[12:11]; end else begin r3 <=  -
      (~^ b ===  s3 <  b); r3[66:4] <=  ^ e[7:3] <  a ? h >> 5 :  f[11:10] <<<  1 <<<  /* x */ (c ===  a); end end end end begin case (c[1:0]) 5: begin r3 <=  b >  (b ? a :  2'b10); r3 <=
       unsigned'(b); end default: begin r3 <=  s3 <<<  3; r3[63:21] <=  t5'(s3 >>  0); end endcase r3[c[1:0] +: 1] <=  + /* x */ (k[c +: 4]<< 	5); r3[54] <=  byte'(16'b11010100011011 ^~  c[2:1]); end end q3 <= r3 ; end
endmodule
