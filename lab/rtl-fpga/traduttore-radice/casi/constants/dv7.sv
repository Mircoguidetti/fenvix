module dv7(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
always @(posedge clk) q <= (d == 0) / (d == 0) + (|d) / (d != 0) + (d - d) / d + (d ^ d) / (d ^ d);
endmodule
