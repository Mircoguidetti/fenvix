// sotto-modulo di chip/precisione_due/top.v, con una precisione più fine della cima
`timescale 1ns/1ps
module sub(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + 8'd1;
endmodule
