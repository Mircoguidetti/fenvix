module t(input clk, input [1:0] a, input [1:0] d, output [3:0] y); logic [3:0] m[4]; task k(input int n); m[a][n +: 2] <= d; endtask always @(posedge clk) k(3); assign y = m[a]; endmodule
