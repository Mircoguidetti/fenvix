`timescale 1ns/1ps
module d9(input wire clk, input wire [7:0] d, output reg [7:0] q);
wire [7:0] #1 d_i;
assign d_i = d;
initial q = 0;
always @(posedge clk) q <= d_i;
endmodule
