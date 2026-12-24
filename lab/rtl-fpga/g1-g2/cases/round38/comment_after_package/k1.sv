// verilator lint_off UNUSEDPARAM
package k1_pkg;
  typedef enum logic [1:0] {A, B, C} st_e;
  localparam int W = 8;
endpackage
// verilator lint_on UNUSEDPARAM
module k1(input logic clk, input logic [7:0] d, output logic [7:0] q);
  import k1_pkg::*;
  initial q = 0;
  always @(posedge clk) q <= d;
endmodule
