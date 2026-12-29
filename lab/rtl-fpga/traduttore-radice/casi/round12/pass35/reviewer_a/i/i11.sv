module t(input clk, input signed [2:0] n, input [15:0] d, output reg [3:-4][1:0] y); always @(posedge clk) y[n]<=d; endmodule
