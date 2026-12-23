// round 27 (gstack, MEDIUM): three names that count only together, through macros inside a define body
`define XA NA
`define XB NB
`define XC NC
`define CFG `ifdef `XA `ifdef `XB `ifndef `XC `define STEP 8'd2 \
`endif `endif `endif
`CFG
`ifndef STEP
`define STEP 8'd1
`endif
module ca(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `STEP;
endmodule
