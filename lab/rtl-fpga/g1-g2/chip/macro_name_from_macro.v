// round 26 (gstack, MEDIUM): the tested name comes from another macro, inside a define body
`define SCELTA VELOCE
`define OPZ `ifdef `SCELTA 8'd2 `else 8'd1 `endif
module ca(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `OPZ;
endmodule
