module t(input clk, input [7:0] d, input [2:0] k, output logic [7:0] y); always_comb begin y = 0; for (int i=0;i<8;i++) if (d[i]) y = y ^ d[i +: 2]; end endmodule
