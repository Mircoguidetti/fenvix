// round 26 (gstack, LOW): the includer writes the guard of the header around the `include
`ifndef CFG_X_VH
`include "cfg_x.vh"
`endif
module xg(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `X_PASSO;
endmodule
