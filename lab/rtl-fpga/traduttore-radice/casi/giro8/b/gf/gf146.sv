module gf146_c0 #(parameter N = 7, parameter signed [5:0] K = -11) (input clk, input [8:0] x, input signed [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= x + y; assign v = K + y;
endmodule
module gf146_c1 #(parameter N = 1, parameter signed [5:0] K = -5) (input clk, input signed [32:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = y - x;
endmodule
module gf146(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [27:0] q0, output [35:0] q1, output reg [12:0] q2, output reg signed [32:0] q3, output reg [31:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [7:0] z0; wire [19:0] v0; assign q0 = {z0, v0};
  gf146_c0 #(.N(2), .K(-7)) u0 (clk, - (9'b10100000 << 
      4)	^  33'b101011100001110100001010101010011, d >>  c, z0, v0);
  wire [15:0] z1; wire [19:0] v1; assign q1 = {z1, v1};
  gf146_c1 #(13) u1 (clk, + 20, a, z1, v1);
  logic [69:0] w2; always @(*) begin w2 = & 19; w2 =  $signed(w2 -  /* x */ ^ f[7:6]); casex (c) default ; 4'b1?0?: begin w2 =  a; begin if (s3 ==  (g &&  g[c])) begin begin if (w2) begin w2 -= f[5:4] ==  e /* x */ ||  e &  e - 
      d[s3]; w2 =  (h ===  g) >= 
      $unsigned(h ||  h); end else begin w2 *= b; end end end else begin begin if (h) begin w2[11:1] =  f <<<  a  ? {c} :  33'd4887207077 %  /* x */ 16; w2[62:54] = // y + z
   w2[64:44]; end else begin w2 =  b ? h  ? b >>  9 :  2'b1 :  (d |  s3) ===  e; w2[d[1:0] +: 3] =  s3; end end w2 |= (a ||  ~| s3[1:0]) ===  $signed(d > 	f); end end end endcase end
  always @(posedge clk) q2 <= w2;
  reg [31:0] m3 [0:7]; always @(posedge clk) begin m3[d[2:0]][15:0] <= (16 -  2 ? e ^  e
      :  h >=  // y + z
  w2[60:6]) /  4; q3 <= m3[c[2:0]] ; end
  always @(negedge clk) q4 <= $signed(h ==  4'd7) <  /* x */ d;
endmodule
