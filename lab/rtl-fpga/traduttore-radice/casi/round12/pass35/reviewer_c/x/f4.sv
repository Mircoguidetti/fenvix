module t(input clk, input [7:0] d, output logic [6:0] y); always_comb for (int i=0;i<7;i++) y[i] = ^d[i +: 2]; endmodule
