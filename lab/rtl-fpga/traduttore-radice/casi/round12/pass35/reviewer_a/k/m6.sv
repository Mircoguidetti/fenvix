module t(input clk, input [7:0] a, output reg [7:0] y); always_comb begin y = 0; for (int i = 0; i < 8; i++) begin if (a[i]) continue; y[i] = 1; if (i == 5) break; end end endmodule
