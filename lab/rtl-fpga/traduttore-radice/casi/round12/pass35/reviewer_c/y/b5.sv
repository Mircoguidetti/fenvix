module t(input clk, input [32:1] d, output logic [32:1] y); always_comb for (int i=0;i<4;i++) y[i*8+1 +: 8] = d[32-i*8 -: 8]; endmodule
