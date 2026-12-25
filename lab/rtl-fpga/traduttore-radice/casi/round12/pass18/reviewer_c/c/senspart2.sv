module t(input clk, input [3:0] a, b, output reg [3:0] y); reg [3:0] q; always @(posedge clk) q <= b; always @(a or q) if (a[0]) y = q; else y = b; endmodule
