`ifndef KEY
`define KEY "\001\000"
`endif
module t11(input wire clk, input wire [7:0] d, output reg [23:0] q);
  initial q = 0;
  always @(posedge clk) q <= `KEY + d;
endmodule
