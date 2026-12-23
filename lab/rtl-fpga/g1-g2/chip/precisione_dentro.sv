// Chip di prova della revisione da capo: il sotto-modulo dichiara dentro di sé una precisione più fine della cima
// (`timeprecision 1ps`), che in Verilator vale per tutta la simulazione. Dal giro 23 genera.py la misura con le sonde
// (genera.py, SONDE) e il guscio la porta: con banco/tb_precisione_dentro.sv chip e guscio "21 fronti, q 3d". Il tempo
// anche dentro pd: con il solo `timescale il convertitore (circt-verilog) si ferma ("design element does not have a
// time scale defined but others in the design do")
module pd(input clk, input [7:0] d, output [7:0] q);
  timeunit 1ns; timeprecision 1ns;
  pd_sub u(.clk(clk), .d(d), .q(q));
endmodule
module pd_sub(input clk, input [7:0] d, output reg [7:0] q);
  timeunit 1ns; timeprecision 1ps;
  initial q = 0;
  always @(posedge clk) q <= d + 8'd1;
endmodule
