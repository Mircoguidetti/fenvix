module t(input clk, input [2:0] a, input [16:1] v, output logic [7:0] y); always_comb for (int g=0; g<8; g++) y[g] = v[a + g + 1]; endmodule
