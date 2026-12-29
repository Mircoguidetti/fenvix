module t(input clk, input [7:0] d, output logic [8:1] y); always_ff @(posedge clk) for (int i=1;i<9;i++) y[i] <= d[i-1]; endmodule
