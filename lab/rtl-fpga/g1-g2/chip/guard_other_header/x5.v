// round 27 (gstack, HIGH): the chip tests the guard of a.vh around the include of b.vh; a bench that includes a.vh first changes the chip
`ifndef A_VH
`include "b.vh"
`endif
`include "a.vh"
`ifndef STEP
`define STEP 8'd2
`endif
module ca(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `STEP + `A_UNO;
endmodule
