package pk; typedef logic signed [15:0] sample_t; endpackage
module m8 import pk::*; (input clk, input rst_n, input sample_t x, input [3:0] thr, output reg [3:0] peak, output reg hit);
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin peak <= 0; hit <= 0; end
    else begin hit <= x[3:0] > thr; if (x[15:12] > x[11:8]) peak <= x[15:12]; end
endmodule
