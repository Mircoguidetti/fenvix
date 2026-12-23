// Chip di prova di G1 (revisore gstack del giro 16): `timeunit` dentro il modulo; in Verilator 5.054 vale anche per
// i moduli compilati dopo senza un tempo loro (banco/tb_unita.sv). Il guscio lo ripete dentro il suo modulo.
module tu(clk, d, q);
  timeunit 1ns;
  timeprecision 1ps;
  input clk;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
