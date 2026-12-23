// modulo in cima di chip/eredita (vedi sub.sv)
`timescale 1ns/10ps
module cs(input clk, input [7:0] d, output reg [7:0] q);
  timeunit 1ns;
  timeprecision 10ps;
  wire [7:0] e;
  ca u(.a(d), .b(e));
  initial q = 0;
  always @(posedge clk) q <= e;
endmodule
