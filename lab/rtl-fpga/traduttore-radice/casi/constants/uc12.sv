module uc12(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
always @(posedge clk) q <= e >>> (2'd3 + 2'd2);
endmodule
