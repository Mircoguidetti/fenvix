module t_disable(input clk, input [7:0] a, output logic [7:0] y); always_comb begin : b y = 0; for (int i = 0; i < 8; i++) begin : l if (a[i]) disable b; y = y + 1; end end endmodule
