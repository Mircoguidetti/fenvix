// an `include that is not found, in a branch that is not taken (round 25: genera.py stopped)
`ifdef FPGA_XILINX
`include "xilinx_defs.vh"
`endif
`define OPZ(nome, si, no) `ifdef nome si `else no `endif
module mi(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `OPZ(VELOCE, 8'd2, 8'd1);
endmodule
