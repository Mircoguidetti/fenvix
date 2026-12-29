module t(input clk, input [2:0] n, input [2:0] k, input [7:0] b, output reg [7:0] y); reg [-1:6][7:0] m; always @(posedge clk) begin m[n-1]<=b; y<=m[k-1]; end endmodule
