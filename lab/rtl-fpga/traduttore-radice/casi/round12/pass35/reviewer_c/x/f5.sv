module t(input clk, input [7:0] d, output logic [7:0] y); always_comb begin for (int i=0;i<8;i++) y[i] = (i < 7) ? ^d[i +: 2] : 1'b0; end endmodule
