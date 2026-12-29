module t(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] c; always_ff @(posedge clk) c <= c + 1; always_comb begin y = a; for (int i = 0; i < c && i < 3; i++) y = y + 1; end endmodule
