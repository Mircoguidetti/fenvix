// Chip di prova del giro 23 (revisore gstack, ALTO): `resetall prima del `timescale del modulo in cima. In Verilator
// `resetall azzera la precisione già unita: ripetuto dopo il modulo del guscio azzerava anche quella del guscio
`resetall
`timescale 1ns/100ps
module prec(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + 8'd1;
endmodule
