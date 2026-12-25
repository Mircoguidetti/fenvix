module d1_2048(input clk, input [2047:0] a, output logic [15:0] y); always_comb begin y=0; for (int i=0;i<2048;i++) y = y + 16'(a[i]); end endmodule
