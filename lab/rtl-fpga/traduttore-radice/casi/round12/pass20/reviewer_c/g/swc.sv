module t_swc(input clk, input [7:0] a, output logic [7:0] o); wire [3:0] k = 4'hc; always_comb begin o = 0; for (int i=0;i<5;i++) if (k[i]) o[i] = a[i]; end endmodule
