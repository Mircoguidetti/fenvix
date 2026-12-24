// round 27 (found while writing the measured check): HH_B is tested only in a header that Verilator reads when HH_A
// is defined, and HH_A alone changes nothing; the reader that follows every `include (also in a branch not taken)
// still sees HH_B
`ifdef HH_A
`include "hh_opt.vh"
`endif
`ifndef HH_STEP
`define HH_STEP 8'd1
`endif
module hh(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `HH_STEP;
endmodule
