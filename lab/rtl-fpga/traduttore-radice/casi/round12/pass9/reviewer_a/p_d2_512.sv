module d2_512(input clk, input [511:0] a, output logic [15:0] y); always_comb begin y=0; for (int i=0;i<512;i++) if (a[i]) y = i; end endmodule
