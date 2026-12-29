module t(input clk, input [31:0] d, output logic [31:0] y); always_comb for (int i=3;i>=0;i--) y[i*8 +: 8] = d[31 - i*8 -: 8]; endmodule
