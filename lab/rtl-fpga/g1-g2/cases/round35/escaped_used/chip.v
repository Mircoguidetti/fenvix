`include "names.vh"
module chip(input clk, input [7:0] d, output reg [7:0] q);
  wire [7:0] `CNT_REG ;
  assign `CNT_REG = q + d;
  initial q = 0;
  always @(posedge clk) q <= `CNT_REG + 8'd3;
endmodule
