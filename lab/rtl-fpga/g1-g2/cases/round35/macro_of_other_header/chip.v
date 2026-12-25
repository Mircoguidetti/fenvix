`include "check.vh"
`include "proj.vh"
module chip(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) begin q <= q + d + `INC; end
endmodule
