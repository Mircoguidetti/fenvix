// Chip di prova di G1 (revisore esterno del giro 22, BASSO): una macro locale tolta alla fine del file con `undef.
// Con banco/prima_macro_tolta.sv (che definisce anche lui MT_PIU) compilato prima, il banco dopo il chip vede MT_PIU
// non definita: deve vederla così anche dopo il guscio.
`define MT_PIU(a) ((a) + 8'h01)
module mt(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= `MT_PIU(d);
endmodule
`undef MT_PIU
