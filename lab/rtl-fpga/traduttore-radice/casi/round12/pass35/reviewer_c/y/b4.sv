module t(input clk, input [0:31] d, output logic [31:0] y); always_comb for (int i=0;i<4;i++) y[i*8 +: 8] = d[i*8 +: 8]; endmodule
