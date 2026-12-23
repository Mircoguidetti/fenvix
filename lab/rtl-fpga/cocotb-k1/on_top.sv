// K1: PicoRV32 (the chip or its generated shell) inside a module of ours, so that a cocotb test can write one of its
// outputs through the hierarchy. With picorv32 itself on top such a write has no effect, neither on chip nor on shell.
`timescale 1ns/1ps
module on_top(
  input clk, input resetn, input mem_ready, input [31:0] mem_rdata, output mem_valid
);
  picorv32 u(.clk(clk), .resetn(resetn), .mem_ready(mem_ready), .mem_rdata(mem_rdata), .mem_valid(mem_valid),
             .pcpi_wr(1'b0), .pcpi_rd(32'b0), .pcpi_wait(1'b0), .pcpi_ready(1'b0), .irq(32'b0));
endmodule
