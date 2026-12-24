`define NEXP 3
`define E3 3
package s1_pkg;
  localparam real A = 1.0e-`NEXP;
endpackage
module s1(input logic clk, input logic [7:0] d, output logic [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d;
endmodule
