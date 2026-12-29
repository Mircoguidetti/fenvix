module t(input clk, input [3:0] n, input [7:0] b, output reg [7:0] y); reg [7:0] m [1:16]; always @(posedge clk) begin m[n]<=b; y<=m[n+1]; end endmodule
