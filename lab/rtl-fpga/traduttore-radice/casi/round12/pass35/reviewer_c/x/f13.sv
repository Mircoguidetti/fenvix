module t(input clk, input [31:0] d, output logic [35:0] y); always_comb begin y = 0; for (int i=0; i<8; i++) y[i*4+i/2 +: 4] = d[i*4 +: 4]; end endmodule
