module t(input clk, input [7:0] d, output logic [7:0] y); always_comb begin y = 0; for (int i=0;i<8;i++) if (i < 7) y[i +: 2] = d[i +: 2]; end endmodule
