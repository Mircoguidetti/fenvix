// Chip di prova di G1 (revisore esterno del giro 18, MEDIO): il file del chip sceglie il `timescale e una macro del
// banco con un `ifdef. Un banco con +define+LUNGO cambia il chip; il guscio, fatto senza LUNGO, non compila e dice quale
// macro. Senza +define+ chip e guscio danno la stessa riga.
`ifdef LUNGO
`timescale 1ns/1ps
`define MB_CICLI 20
`else
`timescale 1us/1ns
`define MB_CICLI 5
`endif
module mb(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'h01;
endmodule
