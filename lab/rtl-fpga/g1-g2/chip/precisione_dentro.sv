// Chip di prova della revisione da capo: il sotto-modulo dichiara dentro di sé una precisione più fine della cima
// (`timeprecision 1ps`). È una forma non provata: genera.py si deve fermare
`timescale 1ns/1ns
module pd(input clk, input [7:0] d, output [7:0] q);
  pd_sub u(.clk(clk), .d(d), .q(q));
endmodule
module pd_sub(input clk, input [7:0] d, output reg [7:0] q);
  timeunit 1ns; timeprecision 1ps;
  initial q = 0;
  always @(posedge clk) q <= d + 8'd1;
endmodule
