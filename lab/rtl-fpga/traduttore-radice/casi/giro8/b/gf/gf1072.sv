module gf1072_c0 #(parameter N = 2, parameter signed [5:0] K = -1) (input clk, input [7:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = x % 5;
endmodule
module gf1072(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [35:0] q0, output signed [31:0] q1, output reg [32:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [7:0] x, input [2:0] y); reg [15:0] t; t = PU ? ~^ 1'sh1 :  t  ? 32'sh96bf4aeb :  s3[2:0] ? 4'sha :  k[d[2:0] +: 3]; t[d[1:0] +: 4] = /* x */  c ^  c[0] ~^  e[3] ^  b; t =  c; if (e ==  a) return + /* x */ (~ (b	<<<  0)); return t; endfunction
  function automatic [3:0] f1(input signed [3:0] x, input signed [2:0] y); reg signed [15:0] t; t = (y |  9'd199) ^  ('h51 ^  c); t =  (k[30:10] ? e[1:0] ==  t // y + z
  :  c) ? s3[2] ? c :  'h74396af6 ~^  4 :  a; if ((a ? g[15]	:  s3 === 
s3) ||  $signed(g[10:10])) return PU
/  1 ==  $signed(t[11:10]) >>>  8; return t; endfunction
  wire [15:0] z0; wire [19:0] v0; assign q0 = {z0, v0};
  gf1072_c0 #(.K(8'b1011101)) u0 (.clk(clk), .x(s3), .y(a ===  a), .v(v0), .z(z0));
  wire [35:0] w1 = {PU, a, 12'(h !=  3'sh5)} *  // y + z
  (9'd269 ===  16'b1100000010001111 ~^  5'b11001 &   c);
  assign q1 = 1'd1 <<<  ((k !=  g[13]) >>  c);
  always @(negedge clk) q2 <= {h[13:7], d} !=  (d | d);
  logic signed [69:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= PS; else r3[41:32] <=  int'(! g ===  k[30:6]);
  always @(posedge clk) q3 <= r3;
endmodule
