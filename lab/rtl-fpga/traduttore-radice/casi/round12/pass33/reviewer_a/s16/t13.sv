module t(input clk, input [7:0] a, output reg [7:0] y); reg [7:0] k; initial k = 8'h5A; always @(posedge clk) y <= a ^ k; endmodule
