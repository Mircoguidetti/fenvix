// Chip di prova di G1 (revisore esterno del giro 15): `timeunit` e `timeprecision` fuori dal modulo valgono anche per i
// file compilati dopo (IEEE 1800 §3.14.2.3), come un `timescale: banco/tb_unita.sv non ha un tempo suo.
timeunit 1ns;
timeprecision 1ps;
module tu(clk, d, q);
  input clk;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
