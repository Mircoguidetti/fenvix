// round 29 (found by fuzz_env.py): the chip includes a header with a guard; a bench file before that defines the
// guard with another value keeps it with the chip, and the wrapper must keep it too or stop
`include "gb.vh"
module gb(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
