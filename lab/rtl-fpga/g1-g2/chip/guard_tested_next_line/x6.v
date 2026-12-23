// round 27 (gstack, MEDIUM): the guard of cfg.vh is tested outside the header, with the name on the line after a backslash
`define OPZ `ifdef \
  CFG_VH 8'd2 `else 8'd1 `endif
module ca(input clk, input [7:0] d, output reg [7:0] q);
  localparam [7:0] P = `OPZ;
`include "cfg.vh"
  initial q = 8'h00;
  always @(posedge clk) q <= d + P + `CFG_UNO;
endmodule
