module t_fork(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) fork y[3:0] <= a[3:0]; y[7:4] <= a[7:4] + 1; join endmodule
