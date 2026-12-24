`ifndef INIT
`define INIT "A\000"
`endif
module t3(input wire clk, input wire [7:0] d, output reg [23:0] q);
  initial q = 0;
  always @(posedge clk) q <= {8'h0,`INIT} + d;
endmodule
