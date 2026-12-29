module t(input clk, input [2:0] n, input [2:0] k, input [9:0] d, output reg [7:0] y); reg [7:0] m [2:9]; integer i; always @(posedge clk) begin m[n+k]<=d; y<=m[k-n]; end endmodule
