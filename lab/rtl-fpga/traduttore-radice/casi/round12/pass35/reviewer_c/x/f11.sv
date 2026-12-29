module t(input clk, input [31:0] d, output logic [31:0] y); always_comb for (int i=0;i<32;i+=8) y[i +: 8] = d[31-i -: 8]; endmodule
