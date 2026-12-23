// Chip di prova di G1 (revisori del giro 21, MEDIO): la macro GRANDE è provata solo dentro il corpo di un `define`.
// Senza define chip e guscio danno le stesse righe; con +define+GRANDE il chip cambia e il guscio non si deve costruire.
`define MC_SOMMA(a) \
`ifdef GRANDE \
  (a + 8'h02) \
`else \
  (a + 8'h01) \
`endif
module mc(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= `MC_SOMMA(d);
endmodule
