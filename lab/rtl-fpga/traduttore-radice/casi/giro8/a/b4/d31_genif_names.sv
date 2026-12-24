module d31_genif_names #(parameter M = 2)(input clk, input [7:0] a, output reg [7:0] q); wire [7:0] y; generate if (M == 1) begin assign y = a; end else if (M == 2) begin wire [7:0] z = a + 1; assign y = z; end else assign y = 0; endgenerate
genvar g; for (g = 0; g < 8; g = g + 1) begin always @(posedge clk) if (g % 3 == 0) q[g] <= y[7 - g]; else q[g] <= q[(g + 5) % 8]; end
endmodule
