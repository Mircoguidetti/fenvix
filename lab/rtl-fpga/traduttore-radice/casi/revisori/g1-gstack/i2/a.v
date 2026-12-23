`resetall
`timescale 1ns / 1ps
`default_nettype none
module s #(parameter W = 4)(input wire clk, input wire [W-1:0] x, output wire [W-1:0] y); reg [W-1:0] k = {W{1'b0}}; always @(posedge clk) k <= x; assign y = k; endmodule
`resetall
