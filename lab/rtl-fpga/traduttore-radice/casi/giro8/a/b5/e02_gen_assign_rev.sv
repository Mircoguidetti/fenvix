module e02_gen_assign_rev(input clk, input [7:0] d, output reg [7:0] q); wire [7:0] w; genvar i; generate for (i = 0; i < 8; i = i + 1) begin : g assign w[i] = d[7 - i]; end endgenerate always @(posedge clk) q <= w;
endmodule
