`timescale 1ns/1ns
module t_d1(input clk, input [7:0] d, output reg [7:0] a, b); //CLK clk=2
wire late; assign #1 late = clk; always @(posedge clk) a <= d; always @(posedge late) b <= a; endmodule
