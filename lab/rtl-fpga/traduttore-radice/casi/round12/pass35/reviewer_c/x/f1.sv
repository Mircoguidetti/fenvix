module t(input clk, input [7:0] d, input [1:0] k, output logic [7:0] y); always_ff @(posedge clk) for (int i=0;i<4;i++) if (k == i) y[i*2 +: 2] <= d[1:0]; endmodule
