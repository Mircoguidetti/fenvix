`define INC_VAL 8'd3
`include "pkg.svh"
module c1 import cfg_pkg::*; (input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= q + d + INC;
endmodule
