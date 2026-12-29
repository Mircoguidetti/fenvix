module t(input clk, input [0:15] d, output logic [0:15] y); always_ff @(posedge clk) for (int i=0;i<16;i++) y[i] <= d[15-i]; endmodule
