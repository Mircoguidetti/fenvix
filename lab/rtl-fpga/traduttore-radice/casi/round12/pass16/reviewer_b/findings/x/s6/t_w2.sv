module t_w2(input [3:0] g, output logic [3:0] y); always_comb for (int i = 0; i < 4; i++) y[i] = ^(g >> i); endmodule
