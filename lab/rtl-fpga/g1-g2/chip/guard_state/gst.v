// round 33 (found by fuzz_env.py): a header that removes its own guard (GST_A_VH), and one whose macro (GST_LONG) the chip
// neither uses nor tests. A bench that defines one of the guards by itself changes the macros left after the chip
`include "removes.vh"
`include "leaves.vh"
module gst(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
