`timescale 1ns/1ps
module g23_time_param(input clk, input [7:0] a, output reg [15:0] q); localparam time T = 10ns; localparam realtime R = 2.5ns; always @(posedge clk) q <= a + T + int'(R * 4); endmodule
