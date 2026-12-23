// Chip di prova del giro 25 (revisori, MEDIO): un `include che non si trova, anche in un ramo che non si prende:
// genera.py si deve fermare (prima controllava le macro senza i controlli sui parametri)
`ifdef FPGA_XILINX
`include "xilinx_defs.vh"
`endif
`define OPZ(nome, si, no) `ifdef nome si `else no `endif
module ma(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `OPZ(VELOCE, 8'd2, 8'd1);
endmodule
