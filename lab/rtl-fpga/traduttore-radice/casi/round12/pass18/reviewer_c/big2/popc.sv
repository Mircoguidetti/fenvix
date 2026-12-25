module t(input clk, input [1023:0] x, output logic [10:0] n); always_comb begin n = 0; for (int i=0;i<1024;i++) n = n + x[i]; end endmodule
