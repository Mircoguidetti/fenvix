module t(input clk, input [1:0] a, output logic [3:0] n); logic [1:0] w = 3, r; always_ff @(posedge clk) r <= a; always_comb w = r; always @(w) n = n + 1; endmodule
