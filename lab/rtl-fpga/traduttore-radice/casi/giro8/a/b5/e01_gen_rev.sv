module e01_gen_rev(input clk, input [7:0] d, output reg [7:0] q); genvar i; generate for (i = 0; i < 8; i = i + 1) begin : g always @(posedge clk) q[i] <= d[7 - i]; end endgenerate
endmodule
