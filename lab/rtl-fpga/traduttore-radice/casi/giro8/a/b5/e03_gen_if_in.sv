module e03_gen_if_in(input clk, input [7:0] y, output reg [7:0] q); genvar g; for (g = 0; g < 8; g = g + 1) begin : k always @(posedge clk) if (g == 0) q[g] <= y[g]; else q[g] <= q[g - 1]; end
endmodule
