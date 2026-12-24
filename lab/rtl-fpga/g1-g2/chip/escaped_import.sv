// An escaped name with `//` in it before an import on the same line: the import counts (it was taken for a comment, and
// a bench bind on K read 0).
package esi_pkg;
  localparam logic [7:0] K = 8'd9;
endpackage
module esi(input logic clk, input logic [7:0] d, output logic [7:0] q);
  wire [7:0] \a//b ; import esi_pkg::*;
  initial q = 8'd0;
  always @(posedge clk) q <= q + \a//b + K;
  assign \a//b = d;
endmodule
