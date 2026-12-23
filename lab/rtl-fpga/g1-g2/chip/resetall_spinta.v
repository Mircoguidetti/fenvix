// Chip di prova del giro 24 (revisore esterno, BASSO): `resetall prima del modulo toglie un `unconnected_drive pull1
// lasciato da un file compilato prima (banco/prima_spinta.sv); l'ingresso en scollegato vale 0
`resetall
`timescale 1ns / 1ps
`default_nettype none
module nd(input wire clk, input wire [7:0] d, input wire en, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= en ? d + 8'd1 : d;
endmodule
`resetall
