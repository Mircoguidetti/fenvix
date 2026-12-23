// Chip di prova della revisione da capo (revisore esterno): la cima a 1ns/1ns, il sotto-modulo a 1ns/1ps. In Verilator
// la precisione più fine del progetto vale per tutto: il banco con `#2.4` fa 21 fronti in 100ns con il chip, 25 con un
// guscio che ripete solo 1ns/1ns
`timescale 1ns/1ns
module prec(input clk, input [7:0] d, output [7:0] q);
  sub u(.clk(clk), .d(d), .q(q));
endmodule
`timescale 1ns/1ps
module sub(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + 8'd1;
endmodule
