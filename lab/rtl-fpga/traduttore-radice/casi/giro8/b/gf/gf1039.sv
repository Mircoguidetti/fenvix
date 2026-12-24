module gf1039_c2 #(parameter N = 5, parameter signed [5:0] K = 19) (input clk, input signed [8:0] x, input signed [2:0] y, output reg [3:0] z, output [2:0] v);
  always @(posedge clk) z <= x > y ? x : N; assign v = K + y;
endmodule
module gf1039(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg signed [63:0] q1, output [6:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [31:0] w0; always @(*) begin w0 = PU ? ~ b +  f // y + z
  :  1'd1; w0 =  w0 // y + z
  * 	g <=  s3 /* x */ ~^  c[3:3] /  5; w0 =  a /  2 +  5'd10 ===  g[c]; end
  always @(posedge clk) q0 <= w0;
  logic signed [15:0] r1;
  always @(posedge clk) begin r1[1] <=  g <<  ~| 3 ||  (d[1:0] & 	g) ==  // y + z
  '0; q1 <= r1 ; end
  wire [3:0] z2; wire [2:0] v2; assign q2 = {z2, v2};
  gf1039_c2 #(7) u2 (clk, ~^ w0 ^  c <=  (1'd0	~^  c[0:0]), f[a +: 1] ? a <=  s3 |  g <<  1 :  b >>>  (g >=  // y + z
  16), z2, v2);
  logic signed [0:0] w3; always_comb begin w3 = g
      <=  h[a +: 1] &&  {PU}; w3 = // y + z
   ((k &&  e[7:7]) ^~  h) >  ($unsigned(s3) ^~  b); w3 =  $signed(a); end
  always @(posedge clk) q3 <= w3;
endmodule
