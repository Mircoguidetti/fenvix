// round 27 (both reviewers, LOW): a macro with `__LINE__ in its body
`define ADD1(x) ((x) + 8'd1 + 8'd0 * `__LINE__)
module ca(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= `ADD1(d);
endmodule
