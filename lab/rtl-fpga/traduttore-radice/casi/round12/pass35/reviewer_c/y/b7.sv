module t(input clk, input [15:0] d, output logic [15:0] y); always_comb for (int i=0;i<16;i+=4) y[i+3 -: 4] = d[15-i -: 4]; endmodule
