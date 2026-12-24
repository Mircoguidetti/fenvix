module gf2035_c0 #(parameter N = 9, parameter signed [5:0] K = 16) (input clk, input [8:0] x, input [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= x - K; assign v = ~y;
endmodule
module gf2035_c2 #(parameter N = 9, parameter signed [5:0] K = -16) (input clk, input signed [8:0] x, input signed [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= x + y; assign v = y >>> 1;
endmodule
module gf2035(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [10:0] q0, output reg signed [0:0] q1, output [27:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [7:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf2035_c0 #(13) u0 (clk, (b -  b) /  4, s3[2:2], z0, v0);
  int r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else r1[22:22] <=
       b %  16? g &&  b :  k[24:21];
  always @(posedge clk) q1 <= r1;
  wire [7:0] z2; wire [19:0] v2; assign q2 = {z2, v2};
  gf2035_c2 #(.N(5), .K(-8)) u2 (.clk(clk), .x(b), .y((s3[2:0] +  b) *  $signed(f) -  (r1 ==  d)), .v(v2), .z(z2));
  always @(posedge clk) begin : b3 automatic logic [7:0] t3_0 = (g <=  PN || 	d[7:6]
      <=  k) <<  r1[1]; automatic shortint t3_1 = $unsigned(byte'(e[4:0] *  b)); t3_1[3] -= t3_1 != 
c; t3_0 =  ~| ($unsigned(c) |  t3_0[7:6]); q3 <= (~| b &&  b) !=  (s3 >>  9 |  r1[16:9] <<< 
      t3_1[a +: 4]) ; end
endmodule
