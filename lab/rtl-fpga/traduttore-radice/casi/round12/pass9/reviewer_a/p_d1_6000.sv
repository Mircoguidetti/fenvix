module d1_6000(input clk, input [5999:0] a, output logic [15:0] y); always_comb begin y=0; for (int i=0;i<6000;i++) y = y + 16'(a[i]); end endmodule
