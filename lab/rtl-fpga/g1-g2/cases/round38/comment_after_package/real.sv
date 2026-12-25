// a number with a point, half from a macro, in a package
`define MAJ 1
package rl_pkg;
  localparam real V = `MAJ.5;
  localparam int N = int'(V * 2.0);
endpackage
module rl(input logic clk, input logic [7:0] d, output logic [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + 8'd3;
endmodule
