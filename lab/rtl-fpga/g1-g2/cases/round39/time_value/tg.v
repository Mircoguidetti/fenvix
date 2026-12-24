`include "timescale.v"
module tg(input wire clk, input wire rst, input wire [15:0] d, output reg [15:0] q);
localparam [15:0] STEP = 10ns;   // in time units
initial q = 0;
always @(posedge clk) q <= q + STEP;
endmodule
