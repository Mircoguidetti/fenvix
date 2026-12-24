// Silent error 8. Two conditions on the same edge of a clock that has two names. The second
// name must work with its own condition, but Verilator drops one of the two.
module iff_two_names(input logic clk, input logic e, f, output logic [7:0] q);
  wire clk_core = clk;
  always_ff @(posedge clk iff e or posedge clk_core iff f) q <= q + 1;
endmodule
