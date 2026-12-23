`timescale 1ns/1ps
// Chip di prova di G1 (revisore esterno del giro 14): un `timescale e un `define nel file del chip valgono anche per i
// file compilati dopo (IEEE 1800 §22.5.1, §22.7). Il banco banco/tb_scala.sv non ha un `timescale suo e usa
// `ifdef SC_PIU: con il guscio deve vedere lo stesso tempo e la stessa macro del chip.
`define SC_PIU 8'd1
module sc(clk, d, q);
  input clk;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  always @(posedge clk) q <= d + `SC_PIU;
endmodule
