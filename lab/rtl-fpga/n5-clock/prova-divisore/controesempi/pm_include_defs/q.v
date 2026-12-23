`include "defs.vh"
module q(input clk, input rst_n, input [3:0] d, output [3:0] o0, output [3:0] o1);
  reg [3:0] r;
  always @(posedge clk or negedge rst_n) if (!rst_n) r <= `RV; else r <= d;
  assign o0 = r;
  assign o1 = d;
endmodule
