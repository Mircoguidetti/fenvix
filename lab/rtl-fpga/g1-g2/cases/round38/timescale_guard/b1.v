`include "timescale.v"
module b1(input wire clk, input wire rst, input wire [3:0] d, output reg [3:0] q);
always @(posedge clk) if (rst) q <= 0; else q <= q + d;
endmodule
