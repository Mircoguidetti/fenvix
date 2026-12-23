// Chip di prova della revisione da capo (revisore gstack): l'header è in un'altra cartella (chip/separati/include) e
// si trova solo con -I, a genera.py come al banco
`include "ic_cfg.vh"
module ic(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `IC_PASSO;
endmodule
