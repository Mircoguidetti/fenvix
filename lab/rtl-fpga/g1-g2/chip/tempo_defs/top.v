// modulo in cima di chip/tempo_defs (vedi defs.v)
`timescale 1ns/1ns
module prec(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + `PASSO;
endmodule
