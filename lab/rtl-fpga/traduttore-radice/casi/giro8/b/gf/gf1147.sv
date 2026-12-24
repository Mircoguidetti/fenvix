module gf1147_c0 #(parameter N = 2, parameter signed [5:0] K = -17) (input clk, input [32:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y >>> 1;
endmodule
module gf1147(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [15:0] q0, output reg [31:0] q1, output reg signed [3:0] q2, output reg signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [7:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf1147_c0 u0 (clk, d[5] ===   b, b, z0, v0);
  reg signed [69:0] r1;
  always @(posedge clk) begin begin if ((b ~^  d[s3 +: 3])
!=  +  (| b)) begin begin if (+ d) begin begin r1 <=  !
(PU ||  g[5:1]); r1 <=  f // y + z
  <  20'(h); r1[61] <=  g <<<  f[12:5]; end r1 <=  {PU}; end else begin r1 <=  - (e[s3] || c) ? e >  (f[11:8] ? a :
       b) :  5'sh3; begin if ((g ? h[d[4:0]] :  PU ? e :  s3[0]) +  {c}) begin r1 <=  {b, PU, c}; end end end end end end q1 <= r1 ; end
  logic [32:0] r2 = 0;
  always @(posedge clk) begin r2[18:16] <=  (e <<<  2) +  a &  b; q2 <= r2 ; end
  logic signed [7:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PS; else r3 <=  k[30];
  always @(posedge clk) q3 <= r3;
endmodule
