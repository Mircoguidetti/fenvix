// Chip di prova del giro 24 (revisore gstack, ALTO): un sotto-modulo con timeunit e timeprecision solo dentro, senza
// `timescale, prima del file del modulo in cima: prende il `timescale lasciato dal file prima e Verilator ne unisce la
// precisione. Il guscio ha in testa un modulo vuoto che si apre allo stesso punto (fnx_eredita_TOP)
module ca(input [7:0] a, output [7:0] b);
  timeunit 1ns;
  timeprecision 10ps;
  assign b = a + 8'd1;
endmodule
