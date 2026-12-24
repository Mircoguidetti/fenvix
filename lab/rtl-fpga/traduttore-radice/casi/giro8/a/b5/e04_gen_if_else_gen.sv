module e04_gen_if_else_gen(input clk, input y, output reg [7:0] q); genvar g; generate for (g = 0; g < 8; g = g + 1) begin : k if (g == 0) always @(posedge clk) q[g] <= y; else always @(posedge clk) q[g] <= q[g - 1]; end endgenerate
endmodule
