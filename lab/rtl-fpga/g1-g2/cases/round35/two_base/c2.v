`define BASE 8'd6
`include "t.vh"
module c2(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= q + d + `LAST;
endmodule
