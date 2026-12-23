// round 26 (gstack, MEDIUM): the tested name is on the line after a backslash, inside a define body
`define OPZ `ifdef \
  VELOCE 8'd2 `else 8'd1 `endif
module ca(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `OPZ;
endmodule
