module gf17_c1 #(parameter N = 6, parameter signed [5:0] K = -16) (input clk, input [32:0] x, input signed [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x + y; assign v = ~y;
endmodule
module gf17(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output [15:0] q1, output reg [12:0] q2, output reg [12:0] q3, output reg [63:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(negedge clk) q0 <= | int'(d)>>  7;
  gf17_c1 #(.N(7), .K(-8)) u1 (.clk(clk), .x(e[a +: 3] &&  ! (2'b1  ^~  k &  c)), .y(~& $unsigned(| e ^~  h)), .v(q1[7:0]), .z(q1[15:8]));
  int unsigned r2;
  always @(posedge clk) begin r2[30:25] <=  3'd4; q2 <= r2 ; end
  bit [5:0] r3 = 1;
  always @(posedge clk) begin r3 <=  & (d[1] inside {5, [3:57]}) >=  (1 ? a :  e)
>>>  9; q3 <= r3 ^ d; end
  always @(negedge clk) q4 <= s3[2:1];
endmodule
