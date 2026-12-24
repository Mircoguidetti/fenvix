// round 29 (gstack, MEDIUM: a body line that looks like a define of a macro the chip removes)
// a multi-line macro whose body line starts with `define, and an `undef of the same name at the end
`define CFG \
`define TB_N 8
module ub(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
`undef TB_N
