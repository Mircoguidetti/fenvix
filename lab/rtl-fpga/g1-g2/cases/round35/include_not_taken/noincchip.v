`ifdef XILINX
`include "xilinx_defs_absent.vh"
`endif
module core_top(input wire clk, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= q + 1;
endmodule
