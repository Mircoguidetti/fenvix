// round 27 (gstack, LOW): the word protect (a Verilator directive) in a comment, and an `undef inside a macro of a header
// protect this path
`include "drop.vh"
module pa(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
`DROP
