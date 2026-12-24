// round 28 (external, MEDIUM: a multi-line macro whose body has a define line)
// a chip that leaves BUS_N to the bench, and a macro that defines the macro named by its argument
// (its body is a `define on a continuation line)
`define BUS_N 5
`define ENABLE(CFG) \
`define CFG 1
module ld(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= q + d;
endmodule
