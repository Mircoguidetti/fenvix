//C clk=2
`timescale 1ns/1ps
module b_delays(input clk, input rst_n, input [3:0] d, output reg [3:0] q, output [3:0] w); always @(posedge clk or negedge rst_n) if (!rst_n) q <= #1 0; else q <= #1 d; assign #2 w = q ^ d; endmodule
