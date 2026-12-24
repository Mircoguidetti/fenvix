`include "pkg.svh"
module c2 import cfg_pkg::*; (input clk, input byte_t d, output byte_t q);
  initial q = 0;
  always @(posedge clk) q <= q + d + INC;
endmodule
