module tin(input clk, output reg [7:0] q);
`timescale 1us/1ns
`define ONE 8'd1
  initial q = 0; always @(posedge clk) q <= q + `ONE;
endmodule
