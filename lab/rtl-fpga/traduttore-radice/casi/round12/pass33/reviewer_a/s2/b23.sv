module t(input clk, input [3:0] a, input [1:0] i, output logic [2:-1] y, output z); always_ff @(posedge clk) begin y[-1 +: 2] <= a[1:0]; y[2 -: 2] <= y[0:-1]; end assign z = y[i - 1]; endmodule
