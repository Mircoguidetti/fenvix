// Chip di prova del giro 23 (revisore gstack, ALTO): un `timescale più fine in fondo al file, senza moduli dopo. Nel
// chip non conta (Verilator unisce la precisione solo dove apre un modulo); il guscio non deve renderla più fine
`timescale 1ns/1ns
module prec(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + 8'd1;
endmodule
`timescale 1ns/1ps
