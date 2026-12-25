module t_wbit(input clk, input [2:0] i, input d, output logic [5:0] y); always_ff @(posedge clk) y[i] <= d; endmodule
