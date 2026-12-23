module dv3(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
genvar g; generate for (g = 0; g < 3; g = g + 1) begin : b always @(posedge clk) q[g*4 +: 4] <= (d[g*2 +: 2] * (g + 1)) / d[g*2 +: 2]; end endgenerate
endmodule
