// round 34 (HIGH, external reviewer): a file before the chip includes the chip's header and gives one of its macros
// another value (a shorter timeout for the simulation): the chip skips the header and uses it
`define HMC_BASE 8'd2
`include "timer_defs.vh"
`include "width_defs.vh"
module hmc(input clk, input rst_n, output reg [`HMC_W-1:0] cnt, output reg expired);
  initial begin cnt = 0; expired = 0; end
  always @(posedge clk)
    if (!rst_n) begin cnt <= 0; expired <= 1'b0; end
    else if (cnt >= `HMC_TIMEOUT) expired <= 1'b1;
    else cnt <= `HMC_ADD(cnt) + `HMC_LAST - 8'd3;
endmodule
