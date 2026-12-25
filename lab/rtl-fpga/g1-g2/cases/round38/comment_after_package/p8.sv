`ifndef P8_CFG
`define P8_CFG
// synopsys translate_off
`timescale 1ns/1ps
// synopsys translate_on
`endif
package p8p;
`ifdef VERILATOR
  /* verilator lint_off UNUSEDPARAM */
`endif
  localparam int A = 3;
`ifdef DBG
  // verilator lint_off WIDTH
`endif
  // verilator lint_on WIDTH
endpackage
module p8(input wire clk, input wire rst, input wire [3:0] d, output reg [3:0] q);
always @(posedge clk) if (rst) q <= 0; else q <= q+ d;
endmodule
