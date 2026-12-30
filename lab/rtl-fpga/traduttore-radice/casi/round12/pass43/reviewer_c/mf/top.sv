`include "inc/defs.svh"
`ifndef DEPTH
 `define DEPTH 2
`endif
module top import pp::*; (input logic clk, rst_n, input pkt_t i, output pkt_t o);
 pkt_t p [`DEPTH:0]; assign p[0] = i; for (genvar g = 0; g < `DEPTH; g++) begin : s `FFARN(p[g+1], p[g], '1) end assign o = p[`DEPTH];
endmodule
