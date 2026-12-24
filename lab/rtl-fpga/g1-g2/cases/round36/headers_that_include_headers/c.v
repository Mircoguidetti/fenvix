`include "h23.vh"
module c(input wire clk, input wire [7:0] d, output reg [7:0] q);
  always @(posedge clk) q <= d + `K23 + `K0;
endmodule
