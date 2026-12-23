// Chip di prova del giro 23 (revisore esterno, MEDIO): l'header passo.vh è tutto dentro `ifndef PASSO, ma PASSO ha un
// valore: è un valore di serie, non una guardia. Con +define+PASSO=8'h05 il chip cambia e il guscio non si deve
// costruire
`include "passo.vh"
module vs(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + `PASSO;
endmodule
