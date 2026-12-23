// Chip di prova della revisione da capo (revisore esterno): la cima a 1ns/100ps in un file, il sotto-modulo a 1ns/1ps
// in un altro (chip/precisione_due/sub.v)
`timescale 1ns/100ps
module prec(input clk, input [7:0] d, output [7:0] q);
  sub u(.clk(clk), .d(d), .q(q));
endmodule
