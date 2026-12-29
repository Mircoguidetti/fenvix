module t(input clk, input [2:0] n, input [2:0] k, input [15:0] d, output reg y); wire [2:9][1:0] v=d; always @(posedge clk) y<=v[n+k][n[0]]; endmodule
