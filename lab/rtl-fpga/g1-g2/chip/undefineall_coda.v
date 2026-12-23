// Chip di prova del giro 24 (revisore esterno, BASSO): `undefineall in fondo toglie anche le macro dei file compilati
// prima (banco/prima_undefineall.sv): il guscio lo ripete
`define PIU 8'd1
module ub(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `PIU;
endmodule
// pulizia delle macro alla fine del file
`undefineall
