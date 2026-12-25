module d1_512(input clk, input [511:0] a, output logic [15:0] y); always_comb begin y=0; for (int i=0;i<512;i++) y = y + 16'(a[i]); end endmodule
