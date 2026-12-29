module t(input clk, input [7:-8] d, output logic [7:-8] y); always_ff @(posedge clk) for (int i=-8;i<8;i++) y[i] <= d[-1-i]; endmodule
