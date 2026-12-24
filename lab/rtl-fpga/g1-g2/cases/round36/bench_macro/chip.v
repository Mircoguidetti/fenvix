`ifndef DATA_W
`define DATA_W 8
`endif
module chip(input wire clk, output reg [15:0] q, output reg [15:0] r);
  initial begin q = 0; r = 0; end
  always @(posedge clk) q <= q + `DATA_W;
`undef WIDTH
`define WIDTH 16
  always @(posedge clk) r <= r + `DATA_W + `WIDTH;
endmodule
