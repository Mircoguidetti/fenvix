`define KK 8'd3
package h4_pkg;
`include "fn1.svh"
`include "fn2.svh"
endpackage
module h4(input logic clk, input logic [3:0] d, output logic [7:0] q); initial q = 0; always @(posedge clk) q <= h4_pkg::f1(4'd8) + d; endmodule
