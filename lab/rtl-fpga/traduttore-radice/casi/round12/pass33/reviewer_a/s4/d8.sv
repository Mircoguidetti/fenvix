module t(input clk, input [3:0] n, input [1:0] k, input [7:0] d, output logic [3:0][7:0] y); always_ff @(posedge clk) if (n < 8) y[k][n] <= d[0]; endmodule
