// Chip di prova di G1 (revisore esterno del giro 20, MEDIO): una macro dentro un'altra. Con +define+FPGA
// +define+USA_DSP il chip cambia e il guscio non si deve costruire; senza, le stesse righe.
module md(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
`ifdef FPGA
 `ifdef USA_DSP
  always @(posedge clk) q <= d + 8'h02;
 `else
  always @(posedge clk) q <= d + 8'h01;
 `endif
`else
  always @(posedge clk) q <= d + 8'h01;
`endif
endmodule
