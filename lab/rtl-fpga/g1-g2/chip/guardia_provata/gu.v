// Chip di prova del giro 25 (revisore esterno, MEDIO): il chip prova la guardia del suo header con `ifdef: la guardia
// va controllata. Con banco/prima_guardia_provata.sv compilato prima il chip cambia e il guscio non si deve costruire
`ifdef GU_CFG_VH
`define GU_PASSO 8'd2
`else
`define GU_PASSO 8'd1
`endif
`include "gu_cfg.vh"
module gu(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `GU_PASSO;
endmodule
