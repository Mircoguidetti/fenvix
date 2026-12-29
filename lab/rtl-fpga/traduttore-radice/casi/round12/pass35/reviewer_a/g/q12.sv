module t(input clk, input signed [3:0] n, input [3:0] d, output reg [31:0] q); always @(posedge clk) q[n+:4]<=d; endmodule
