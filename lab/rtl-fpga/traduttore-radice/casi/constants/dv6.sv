module dv6(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
always @(posedge clk) q <= ((d % 16) / (d & 15)) + ((d << 1) / (d * 2)) + ((d + d) / (d * 2)) + (a / a) + (!a / !a);
endmodule
