module t(input clk, input [3:0] a, b, output reg [3:0] y, output reg [3:0] q); always @(posedge clk) q <= a; always @* y <= q ^ b; endmodule
